import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import 'api_exceptions.dart';
import 'secure_storage.dart';

class ApiService {
  static String get baseUrl =>
      dotenv.env['API_BASE_URL'] ?? 'http://localhost:3000/api';

  static const Duration _timeout = Duration(seconds: 15);

  static Future<void> saveTokens({
    required String access,
    required String refresh,
  }) =>
      SecureStorage.saveTokens(accessToken: access, refreshToken: refresh);

  static Future<String?> getAccessToken() => SecureStorage.getAccessToken();
  static Future<String?> getRefreshToken() => SecureStorage.getRefreshToken();

  static Future<void> logout() async {
    final refresh = await getRefreshToken();
    if (refresh != null) {
      try {
        await http
            .post(
              Uri.parse('$baseUrl/logout'),
              headers: {'Content-Type': 'application/json'},
              body: json.encode({'refreshToken': refresh}),
            )
            .timeout(_timeout);
      } catch (_) {
        // ignore
      }
    }
    await SecureStorage.removeTokens();
  }

  static dynamic _safeDecodeJson(String body) {
    if (body.trim().isEmpty) return null;
    try {
      return json.decode(body);
    } catch (_) {
      return body;
    }
  }

  static String? _extractErrorMessage(dynamic decoded) {
    if (decoded is Map) {
      final err = decoded['error'] ?? decoded['message'] ?? decoded['detail'];
      if (err is String && err.trim().isNotEmpty) return err;
      if (decoded['errors'] != null) return 'Ошибка валидации данных';
    }
    if (decoded is String && decoded.trim().isNotEmpty) return decoded;
    return null;
  }

  static ApiException _mapHttpError({
    required int status,
    required dynamic decodedBody,
  }) {
    final msg = _extractErrorMessage(decodedBody) ?? 'Ошибка сервера ($status)';

    switch (status) {
      case 400:
        return ValidationException(msg,
            statusCode: status, details: decodedBody);
      case 401:
        return UnauthorizedException(msg,
            statusCode: status, details: decodedBody);
      case 403:
        return ForbiddenException(msg,
            statusCode: status, details: decodedBody);
      case 404:
        return NotFoundException(msg, statusCode: status, details: decodedBody);
      default:
        if (status >= 500) {
          return ServerException(msg, statusCode: status, details: decodedBody);
        }
        return ApiException(msg, statusCode: status, details: decodedBody);
    }
  }

  static Future<String> _requireAccessToken() async {
    final access = await getAccessToken();
    if (access == null || access.isEmpty) {
      throw const UnauthorizedException('Требуется вход в аккаунт');
    }
    return access;
  }

  static Future<String> _refreshAccessToken() async {
    final refresh = await getRefreshToken();
    if (refresh == null || refresh.isEmpty) {
      throw const UnauthorizedException('Сессия истекла. Войдите снова.');
    }

    http.Response res;
    try {
      res = await http
          .post(
            Uri.parse('$baseUrl/refresh'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({'refreshToken': refresh}),
          )
          .timeout(_timeout);
    } on SocketException {
      throw const NetworkException('Нет подключения к интернету');
    } on TimeoutException {
      throw const NetworkException('Сервер не отвечает. Попробуйте позже.');
    } catch (_) {
      throw const NetworkException('Ошибка подключения');
    }

    final decoded = _safeDecodeJson(res.body);

    if (res.statusCode != 200) {
      final msg = _extractErrorMessage(decoded) ??
          'Не удалось обновить токен. Войдите снова.';
      throw UnauthorizedException(msg,
          statusCode: res.statusCode, details: decoded);
    }

    final newAccess = (decoded is Map) ? decoded['accessToken'] : null;
    if (newAccess is! String || newAccess.isEmpty) {
      throw const ServerException(
          'Некорректный ответ сервера при обновлении токена');
    }

    await saveTokens(access: newAccess, refresh: refresh);
    return newAccess;
  }

  static Future<dynamic> _request(
    String url, {
    required String method,
    bool auth = false,
    Map<String, dynamic>? body,
    bool retriedAfterRefresh = false,
  }) async {
    final uri = Uri.parse(url);

    final headers = <String, String>{
      'Content-Type': 'application/json',
    };

    if (auth) {
      final token = await _requireAccessToken();
      headers['Authorization'] = 'Bearer $token';
    }

    http.Response response;

    try {
      switch (method) {
        case 'GET':
          response = await http.get(uri, headers: headers).timeout(_timeout);
          break;
        case 'POST':
          response = await http
              .post(uri, headers: headers, body: json.encode(body ?? {}))
              .timeout(_timeout);
          break;
        case 'PUT':
          response = await http
              .put(uri, headers: headers, body: json.encode(body ?? {}))
              .timeout(_timeout);
          break;
        case 'DELETE':
          response = await http.delete(uri, headers: headers).timeout(_timeout);
          break;
        default:
          throw const ApiException('Метод запроса не поддерживается');
      }
    } on SocketException {
      throw const NetworkException('Нет подключения к интернету');
    } on TimeoutException {
      throw const NetworkException('Сервер не отвечает. Попробуйте позже.');
    } catch (_) {
      throw const NetworkException('Ошибка подключения');
    }

    if (auth && response.statusCode == 401 && !retriedAfterRefresh) {
      try {
        await _refreshAccessToken();
      } on UnauthorizedException {
        await SecureStorage.removeTokens();
        rethrow;
      }

      return _request(
        url,
        method: method,
        auth: auth,
        body: body,
        retriedAfterRefresh: true,
      );
    }

    final decoded = _safeDecodeJson(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    final ex = _mapHttpError(status: response.statusCode, decodedBody: decoded);

    if (ex is UnauthorizedException) {
      await SecureStorage.removeTokens();
    }

    throw ex;
  }

  static Future<Map<String, dynamic>> authenticatedRequest({
    required String url,
    required String method,
    Map<String, dynamic>? body,
  }) async {
    final res = await _request(url, method: method, auth: true, body: body);
    if (res is Map<String, dynamic>) return res;
    throw const ServerException('Некорректный ответ сервера');
  }

  // ===== Public API =====
  static Future<Map<String, dynamic>> getUser() =>
      authenticatedRequest(url: '$baseUrl/user', method: 'GET');

  static Future<Map<String, dynamic>> login({
    required String login,
    required String password,
  }) async {
    final res = await _request(
      '$baseUrl/login',
      method: 'POST',
      auth: false,
      body: {'login': login, 'password': password},
    );

    if (res is Map<String, dynamic>) return res;
    throw const ServerException('Некорректный ответ сервера');
  }

  static Future<Map<String, dynamic>> register({
    required String login,
    required String password,
    required String realName,
    required int age,
    required String experience,
    required String preferredRole,
  }) async {
    final res = await _request(
      '$baseUrl/register',
      method: 'POST',
      auth: false,
      body: {
        'login': login,
        'password': password,
        'real_name': realName,
        'age': age,
        'experience': experience,
        'preferred_role': preferredRole,
      },
    );

    if (res is Map<String, dynamic>) return res;
    throw const ServerException('Некорректный ответ сервера');
  }
}
