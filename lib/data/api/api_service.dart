import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:jwt_decode/jwt_decode.dart';

import 'api_exceptions.dart';
import 'secure_storage.dart';
import '../../core/constants/app_strings.dart';

class ApiService {
  static String get baseUrl {
    final url = dotenv.env['API_BASE_URL']?.trim() ??
        dotenv.env['API_BASE_URI']?.trim();
    if (url != null && url.isNotEmpty) {
      return url;
    }
    return 'http://localhost:3000/api';
  }

  static const Duration _timeout = Duration(seconds: 15);

  static Future<void> saveTokens({
    required String access,
    required String refresh,
  }) async {
    await SecureStorage.saveTokens(
      accessToken: access,
      refreshToken: refresh,
    );
  }

  static Future<String?> getAccessToken() => SecureStorage.getAccessToken();
  static Future<String?> getRefreshToken() => SecureStorage.getRefreshToken();

  static dynamic _decode(String body) {
    if (body.isEmpty) return null;
    try {
      return json.decode(body);
    } catch (_) {
      return body;
    }
  }

  static String _errorMessage(dynamic decoded, int status) {
    if (decoded is Map) {
      final msg = decoded['error'] ?? decoded['message'];
      if (msg is String && msg.isNotEmpty) return msg;
    }
    if (decoded is String && decoded.isNotEmpty) return decoded;
    return '${AppStrings.serverError} ($status)';
  }

  static ApiException _mapError(int status, dynamic decoded) {
    final msg = _errorMessage(decoded, status);
    switch (status) {
      case 400:
        return ValidationException(msg, statusCode: status);
      case 401:
        return UnauthorizedException(msg, statusCode: status);
      case 403:
        return ForbiddenException(msg, statusCode: status);
      case 404:
        return NotFoundException(msg, statusCode: status);
      default:
        if (status >= 500) {
          return ServerException(msg, statusCode: status);
        }
        return ApiException(msg, statusCode: status);
    }
  }

  static bool _isTokenExpired(String token) {
    try {
      final payload = Jwt.parseJwt(token);
      final exp = payload['exp'];
      if (exp is int) {
        final expirationDate = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
        final now = DateTime.now();
        return now.isAfter(expirationDate.subtract(const Duration(minutes: 1)));
      }
      return false;
    } catch (_) {
      return true;
    }
  }

  static Future<String> _requireAccessToken({bool allowRefresh = true}) async {
    var token = await getAccessToken();

    if (token == null || token.isEmpty) {
      if (allowRefresh) {
        try {
          await refreshTokenIfNeeded();
          token = await getAccessToken();
          if (token == null || token.isEmpty) {
            throw UnauthorizedException(AppStrings.unauthorized);
          }
        } catch (_) {
          await SecureStorage.removeTokens();
          throw UnauthorizedException(AppStrings.unauthorized);
        }
      } else {
        throw UnauthorizedException(AppStrings.unauthorized);
      }
    }

    if (_isTokenExpired(token) && allowRefresh) {
      try {
        await refreshTokenIfNeeded();
        token = await getAccessToken();
        if (token == null || token.isEmpty) {
          await SecureStorage.removeTokens();
          throw UnauthorizedException(AppStrings.sessionExpired);
        }
      } catch (_) {
        await SecureStorage.removeTokens();
        throw UnauthorizedException(AppStrings.sessionExpired);
      }
    }

    return token;
  }

  static Future<String> _refreshAccessToken() async {
    final refresh = await getRefreshToken();
    if (refresh == null || refresh.isEmpty) {
      await SecureStorage.removeTokens();
      throw UnauthorizedException(AppStrings.sessionExpired);
    }

    final res = await http
        .post(
          Uri.parse('$baseUrl/refresh'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode({'refreshToken': refresh}),
        )
        .timeout(_timeout);

    final decoded = _decode(res.body);

    if (res.statusCode != 200) {
      await SecureStorage.removeTokens();
      throw UnauthorizedException(
        _errorMessage(decoded, res.statusCode),
        statusCode: res.statusCode,
      );
    }

    final access = decoded['accessToken'];
    if (access is! String || access.isEmpty) {
      await SecureStorage.removeTokens();
      throw ServerException(AppStrings.invalidToken);
    }

    final newRefresh = decoded['refreshToken'];
    await saveTokens(
      access: access,
      refresh:
          newRefresh is String && newRefresh.isNotEmpty ? newRefresh : refresh,
    );
    return access;
  }

  static Future<void> refreshTokenIfNeeded() async {
    final refresh = await getRefreshToken();
    if (refresh == null || refresh.isEmpty) {
      return;
    }
    try {
      await _refreshAccessToken();
    } catch (_) {
      await SecureStorage.removeTokens();
    }
  }

  static Future<dynamic> _request(
    String url, {
    required String method,
    bool auth = false,
    Map<String, dynamic>? body,
    bool retried = false,
  }) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
    };

    if (auth) {
      headers['Authorization'] = 'Bearer ${await _requireAccessToken()}';
    }

    http.Response response;

    try {
      switch (method) {
        case 'GET':
          response = await http
              .get(Uri.parse(url), headers: headers)
              .timeout(_timeout);
          break;
        case 'POST':
          response = await http
              .post(Uri.parse(url),
                  headers: headers, body: json.encode(body ?? {}))
              .timeout(_timeout);
          break;
        case 'PUT':
          response = await http
              .put(Uri.parse(url),
                  headers: headers, body: json.encode(body ?? {}))
              .timeout(_timeout);
          break;
        case 'DELETE':
          response = await http
              .delete(Uri.parse(url), headers: headers)
              .timeout(_timeout);
          break;
        default:
          throw ApiException(AppStrings.methodNotSupported);
      }
    } on SocketException {
      throw NetworkException(AppStrings.noInternetConnection);
    } on TimeoutException {
      throw NetworkException(AppStrings.serverNotResponding);
    }

    if (auth && response.statusCode == 401 && !retried) {
      try {
        await _refreshAccessToken();
        return _request(
          url,
          method: method,
          auth: auth,
          body: body,
          retried: true,
        );
      } catch (e) {
        await SecureStorage.removeTokens();
        throw _mapError(response.statusCode, _decode(response.body));
      }
    }

    final decoded = _decode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    throw _mapError(response.statusCode, decoded);
  }

  static Future<Map<String, dynamic>> _auth({
    required String path,
    required String method,
    Map<String, dynamic>? body,
  }) async {
    final res =
        await _request('$baseUrl$path', method: method, auth: true, body: body);
    if (res is Map<String, dynamic>) return res;
    throw ServerException(AppStrings.invalidServerResponse);
  }

  static Future<Map<String, dynamic>> login({
    required String login,
    required String password,
  }) async {
    final res = await _request(
      '$baseUrl/login',
      method: 'POST',
      body: {'login': login, 'password': password},
    );
    if (res is Map<String, dynamic>) return res;
    throw ServerException(AppStrings.invalidServerResponse);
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
    throw ServerException(AppStrings.invalidServerResponse);
  }

  static Future<Map<String, dynamic>> getUser() async {
    return _auth(path: '/user', method: 'GET');
  }

  static Future<Map<String, dynamic>> updateAvatar(String avatarUrl) async {
    return _auth(
      path: '/user/avatar',
      method: 'PUT',
      body: {'avatarUrl': avatarUrl},
    );
  }

  static Future<Map<String, dynamic>> updateRole({
    required String role,
    bool add = true,
  }) async {
    return _auth(
      path: '/user/role',
      method: 'PUT',
      body: {'role': role, 'add': add},
    );
  }

  static Future<Map<String, dynamic>> updateProfile({
    required String username,
    String? realName,
    int? age,
    String? experience,
  }) async {
    return _auth(
      path: '/user/profile',
      method: 'PUT',
      body: {
        'username': username,
        'realName': realName, // Всегда отправляем, даже если null (для очистки поля)
        'age': age, // Всегда отправляем, даже если null (для очистки поля)
        if (experience != null) 'experience': experience,
      },
    );
  }

  static Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    await _auth(
      path: '/user/password',
      method: 'PUT',
      body: {'oldPassword': oldPassword, 'newPassword': newPassword},
    );
  }

  static Future<void> logout() async {
    final refresh = await getRefreshToken();
    if (refresh != null) {
      await _request(
        '$baseUrl/logout',
        method: 'POST',
        body: {'refreshToken': refresh},
      );
    }
    await SecureStorage.removeTokens();
  }

  static Future<List<dynamic>> getSessions() async {
    final res = await _auth(path: '/sessions', method: 'GET');
    if (res['data'] is List) return res['data'];
    return [];
  }

  static Future<List<dynamic>> getAvailableSessions() async {
    final res = await _auth(path: '/sessions/available', method: 'GET');
    if (res['data'] is List) return res['data'];
    return [];
  }

  static Future<List<dynamic>> getSessionInvites() async {
    final res = await _auth(path: '/sessions/invites', method: 'GET');
    if (res['data'] is List) return res['data'];
    return [];
  }

  static Future<Map<String, dynamic>> createSession(
      Map<String, dynamic> data) async {
    return _auth(path: '/sessions', method: 'POST', body: data);
  }

  static Future<Map<String, dynamic>> updateSession(
      int id, Map<String, dynamic> data) async {
    return _auth(path: '/sessions/$id', method: 'PUT', body: data);
  }

  static Future<void> deleteSession(int id) async {
    await _auth(path: '/sessions/$id', method: 'DELETE');
  }

  static Future<void> joinSession(String inviteCode) async {
    await _auth(
        path: '/sessions/join',
        method: 'POST',
        body: {'inviteCode': inviteCode});
  }

  static Future<void> joinSessionById(int sessionId) async {
    await _auth(path: '/sessions/$sessionId/join', method: 'POST');
  }

  static Future<void> leaveSession(int sessionId) async {
    await _auth(path: '/sessions/$sessionId/leave', method: 'DELETE');
  }

  static Future<void> removeParticipant({
    required int sessionId,
    required int participantId,
  }) async {
    await _auth(
      path: '/sessions/$sessionId/participants/$participantId',
      method: 'DELETE',
    );
  }

  static Future<void> acceptInvite(int sessionId) async {
    await _auth(path: '/sessions/$sessionId/invites/accept', method: 'POST');
  }

  static Future<void> declineInvite(int sessionId) async {
    await _auth(path: '/sessions/$sessionId/invites/decline', method: 'POST');
  }

  static Future<List<dynamic>> getFriends() async {
    final res = await _auth(path: '/friends', method: 'GET');
    if (res['data'] is List) return res['data'];
    return [];
  }

  static Future<List<dynamic>> getFriendRequestsIncoming() async {
    final res = await _auth(path: '/friends/requests/incoming', method: 'GET');
    if (res['data'] is List) return res['data'];
    return [];
  }

  static Future<List<dynamic>> getFriendRequestsOutgoing() async {
    final res = await _auth(path: '/friends/requests/outgoing', method: 'GET');
    if (res['data'] is List) return res['data'];
    return [];
  }

  static Future<void> sendFriendRequest(String username) async {
    await _auth(
      path: '/friends/requests',
      method: 'POST',
      body: {'username': username},
    );
  }

  static Future<void> acceptFriendRequest(String requestId) async {
    await _auth(
      path: '/friends/requests/$requestId/accept',
      method: 'POST',
    );
  }

  static Future<void> declineFriendRequest(String requestId) async {
    await _auth(
      path: '/friends/requests/$requestId/decline',
      method: 'POST',
    );
  }

  static Future<void> cancelFriendRequest(String requestId) async {
    await _auth(
      path: '/friends/requests/$requestId',
      method: 'DELETE',
    );
  }

  static Future<void> inviteFriend(int sessionId, int friendId) async {
    await _auth(
      path: '/sessions/$sessionId/invite',
      method: 'POST',
      body: {'friendId': friendId},
    );
  }

  static Future<void> removeFriend(int friendId) async {
    await _auth(path: '/friends/$friendId', method: 'DELETE');
  }

  static Future<List<dynamic>> getSessionParticipants(int sessionId) async {
    final res =
        await _auth(path: '/sessions/$sessionId/participants', method: 'GET');
    if (res['data'] is List) return res['data'];
    return [];
  }

  static Future<Map<String, dynamic>?> getCurrentTurn(int sessionId) async {
    final res =
        await _auth(path: '/sessions/$sessionId/current-turn', method: 'GET');
    if (res['data'] != null) return res['data'] as Map<String, dynamic>;
    return null;
  }

  static Future<Map<String, dynamic>> getCurrentRound(int sessionId) async {
    final res = await _auth(path: '/sessions/$sessionId/round', method: 'GET');
    return res;
  }

  static Future<void> addParticipant({
    required int sessionId,
    required String role,
    required String name,
    required int hp,
    required int ac,
    required int initiative,
  }) async {
    await _auth(
      path: '/sessions/$sessionId/participants',
      method: 'POST',
      body: {
        'role': role,
        'name': name,
        'hp': hp,
        'ac': ac,
        'initiative': initiative,
      },
    );
  }

  static Future<void> takeTurn({
    required int sessionId,
    required int participantId,
    required String action,
  }) async {
    await _auth(
      path: '/sessions/$sessionId/turns',
      method: 'POST',
      body: {
        'participant_id': participantId,
        'action': action,
      },
    );
  }

  static Future<void> nextTurn(int sessionId) async {
    await _auth(path: '/sessions/$sessionId/next-turn', method: 'POST');
  }

  static Future<void> updateParticipantHp({
    required int sessionId,
    required int participantId,
    required int newHp,
  }) async {
    await _auth(
      path: '/sessions/$sessionId/participants/$participantId/hp',
      method: 'PUT',
      body: {'hp': newHp},
    );
  }

  /// Синхронизирует персонажа с сервером (создает или обновляет в MySQL)
  static Future<int> syncCharacter(Map<String, dynamic> characterData) async {
    final response = await _auth(
      path: '/characters/sync',
      method: 'POST',
      body: characterData,
    );
    return response['id'] as int;
  }

  static Future<Map<String, dynamic>> getCharacter(int characterId) async {
    return await _auth(
      path: '/characters/$characterId',
      method: 'GET',
    );
  }

  static Future<void> selectCharacter({
    required int sessionId,
    required int participantId,
    required int characterId,
  }) async {
    await _auth(
      path: '/sessions/$sessionId/participants/$participantId/character',
      method: 'PUT',
      body: {'character_id': characterId},
    );
  }

  static Future<void> deselectCharacter({
    required int sessionId,
    required int participantId,
  }) async {
    await _auth(
      path: '/sessions/$sessionId/participants/$participantId/character',
      method: 'PUT',
      body: {'character_id': null},
    );
  }

  // === ЧАТ ===
  static Future<List<dynamic>> getSessionMessages(int sessionId) async {
    final res = await _auth(
      path: '/sessions/$sessionId/messages',
      method: 'GET',
    );
    if (res['data'] is List) return res['data'];
    return [];
  }

  static Future<Map<String, dynamic>> sendMessage({
    required int sessionId,
    required String message,
  }) async {
    return _auth(
      path: '/sessions/$sessionId/messages',
      method: 'POST',
      body: {'message': message},
    );
  }

  static Future<Map<String, dynamic>> sendDiceRoll({
    required int sessionId,
    required int diceValue,
    required String diceType,
    int? modifier,
  }) async {
    return _auth(
      path: '/sessions/$sessionId/messages/dice',
      method: 'POST',
      body: {
        'dice_value': diceValue,
        'dice_type': diceType,
        if (modifier != null) 'modifier': modifier,
      },
    );
  }

  // === ГОТОВНОСТЬ ===
  static Future<void> setParticipantReady({
    required int sessionId,
    required bool isReady,
  }) async {
    await _auth(
      path: '/sessions/$sessionId/ready',
      method: 'PUT',
      body: {'is_ready': isReady},
    );
  }

  // === НАЧАЛО ИГРЫ ===
  static Future<void> startGame(int sessionId) async {
    await _auth(
      path: '/sessions/$sessionId/start',
      method: 'POST',
    );
  }

  static Future<void> endCombat(int sessionId) async {
    await _auth(
      path: '/sessions/$sessionId/combat/end',
      method: 'POST',
    );
  }

  // === ЖУРНАЛ ===
  static Future<List<dynamic>> getSessionJournal(int sessionId) async {
    final res = await _auth(
      path: '/sessions/$sessionId/journal',
      method: 'GET',
    );
    if (res['data'] is List) return res['data'];
    return [];
  }

  static Future<Map<String, dynamic>> createJournalEntry({
    required int sessionId,
    required String title,
    required String description,
    String? loot,
  }) async {
    return _auth(
      path: '/sessions/$sessionId/journal',
      method: 'POST',
      body: {
        'title': title,
        'description': description,
        if (loot != null && loot.isNotEmpty) 'loot': loot,
      },
    );
  }
}
