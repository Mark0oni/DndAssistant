import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'secure_storage.dart';

class ApiService {
  static String get baseUrl =>
      dotenv.env['API_BASE_URL'] ?? 'http://localhost:3000/api';

  static Future<void> saveTokens(
          {required String access, required String refresh}) =>
      SecureStorage.saveTokens(accessToken: access, refreshToken: refresh);

  static Future<String?> getAccessToken() => SecureStorage.getAccessToken();
  static Future<String?> getRefreshToken() => SecureStorage.getRefreshToken();

  static Future<void> logout() async {
    final refresh = await getRefreshToken();
    if (refresh != null) {
      try {
        await http.post(Uri.parse('$baseUrl/logout'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({'refreshToken': refresh}));
      } catch (_) {}
    }
    await SecureStorage.removeTokens();
  }

  static Future<String> _getValidAccessToken() async {
    var access = await getAccessToken();
    if (access == null) throw Exception('Нет access-токена');

    try {
      final response = await http.get(Uri.parse('$baseUrl/user'),
          headers: {'Authorization': 'Bearer $access'});
      if (response.statusCode == 200) return access;
    } catch (_) {}

    final refresh = await getRefreshToken();
    if (refresh == null) throw Exception('Нет refresh-токена');

    final refreshResponse = await http.post(Uri.parse('$baseUrl/refresh'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'refreshToken': refresh}));
    if (refreshResponse.statusCode != 200)
      throw Exception('Не удалось обновить токен');

    final newAccess = json.decode(refreshResponse.body)['accessToken'];
    await saveTokens(access: newAccess, refresh: refresh);
    return newAccess;
  }

  static Future<Map<String, dynamic>> authenticatedRequest(
      {required String url,
      required String method,
      Map<String, dynamic>? body}) async {
    final token = await _getValidAccessToken();
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token'
    };
    final uri = Uri.parse(url);
    http.Response response;

    switch (method) {
      case 'GET':
        response = await http.get(uri, headers: headers);
        break;
      case 'POST':
        response =
            await http.post(uri, headers: headers, body: json.encode(body));
        break;
      case 'PUT':
        response =
            await http.put(uri, headers: headers, body: json.encode(body));
        break;
      case 'DELETE':
        response = await http.delete(uri, headers: headers);
        break;
      default:
        throw Exception('Метод не поддерживается');
    }

    if (response.statusCode >= 200 && response.statusCode < 300)
      return json.decode(response.body);
    throw Exception('Ошибка: ${response.body}');
  }

  static Future<Map<String, dynamic>> getUser() =>
      authenticatedRequest(url: '$baseUrl/user', method: 'GET');

  static Future<Map<String, dynamic>> login(
      {required String login, required String password}) async {
    final response = await http.post(Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'login': login, 'password': password}));
    if (response.statusCode != 200)
      throw Exception('Ошибка входа: ${response.body}');
    return json.decode(response.body);
  }

  static Future<Map<String, dynamic>> register(
      {required String login,
      required String password,
      required String realName,
      required int age,
      required String experience,
      required String preferredRole}) async {
    final response = await http.post(Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'login': login,
          'password': password,
          'real_name': realName,
          'age': age,
          'experience': experience,
          'preferred_role': preferredRole,
        }));
    if (response.statusCode != 200 && response.statusCode != 201)
      throw Exception('Ошибка регистрации: ${response.body}');
    return json.decode(response.body);
  }
}
