import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:jwt_decode/jwt_decode.dart';

import 'api_exceptions.dart';
import 'secure_storage.dart';
import '../../core/config/app_config.dart';
import '../../core/constants/app_strings.dart';

/// Сервис для работы с API.
class ApiService {
  /// Базовый URL API.
  static String get baseUrl {
    final url = AppConfig.apiBaseUrl.trim();
    if (url.isNotEmpty) {
      return url;
    }
    throw const NetworkException(
      'API_BASE_URL не настроен. Запусти приложение с --dart-define=API_BASE_URL=...',
    );
  }

  /// Таймаут запроса.
  static const Duration _timeout = Duration(seconds: 15);

  /// Сохраняет токены доступа и обновления.
  static Future<void> saveTokens({
    required String access,
    required String refresh,
  }) async {
    await SecureStorage.saveTokens(
      accessToken: access,
      refreshToken: refresh,
    );
  }

  /// Получает токен доступа.
  static Future<String?> getAccessToken() => SecureStorage.getAccessToken();

  /// Получает токен обновления.
  static Future<String?> getRefreshToken() => SecureStorage.getRefreshToken();

  /// Декодирует JSON строку.
  static dynamic _decode(String body) {
    if (body.isEmpty) return null;
    try {
      return json.decode(body);
    } catch (_) {
      return body;
    }
  }

  /// Получает сообщение об ошибке.
  static String _errorMessage(dynamic decoded, int status) {
    if (decoded is Map) {
      final msg = decoded['error'] ?? decoded['message'];
      if (msg is String && msg.isNotEmpty) return msg;
    }
    if (decoded is String && decoded.isNotEmpty) return decoded;
    return '${AppStrings.serverError} ($status)';
  }

  /// Преобразует ошибку в ApiException.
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

  /// Проверяет, истек ли токен доступа.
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

  /// Требует токен доступа.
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

  /// Обновляет токен доступа.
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

  /// Обновляет токен доступа, если он истек.
  static Future<void> refreshTokenIfNeeded() async {
    final refresh = await getRefreshToken();
    if (refresh == null || refresh.isEmpty) {
      return;
    }
    try {
      await _refreshAccessToken();
    } on UnauthorizedException {
      await SecureStorage.removeTokens();
    } on ForbiddenException {
      await SecureStorage.removeTokens();
    }
  }

  /// Выполняет запрос к API.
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
        // Сбрасываем токены только если refresh точно невалиден / истёк.
        if (e is UnauthorizedException || e is ForbiddenException) {
          await SecureStorage.removeTokens();
        }
        throw _mapError(response.statusCode, _decode(response.body));
      }
    }

    final decoded = _decode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    throw _mapError(response.statusCode, decoded);
  }

  /// Выполняет аутентифицированный запрос к API.
  static Future<Map<String, dynamic>> _auth({
    required String path,
    required String method,
    Map<String, dynamic>? body,
  }) async {
    final res =
        await _request('$baseUrl$path', method: method, auth: true, body: body);
    if (res is Map) {
      return Map<String, dynamic>.from(res);
    }
    throw ServerException(AppStrings.invalidServerResponse);
  }

  /// Выполняет запрос на вход в систему.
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

  /// Выполняет запрос на регистрацию.
  static Future<Map<String, dynamic>> register({
    required String login,
    required String email,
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
        'email': email,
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

  /// Выполняет запрос на сброс пароля.
  static Future<Map<String, dynamic>> requestPasswordReset({
    required String email,
  }) async {
    final res = await _request(
      '$baseUrl/auth/forgot-password',
      method: 'POST',
      body: {'email': email},
    );
    if (res is Map<String, dynamic>) return res;
    if (res is Map) return Map<String, dynamic>.from(res);
    throw ServerException(AppStrings.invalidServerResponse);
  }

  /// Проверяет, доступен ли логин для регистрации/изменения профиля.
  static Future<Map<String, dynamic>> checkUsernameAvailable({
    required String login,
  }) async {
    final encoded = Uri.encodeQueryComponent(login);
    final res = await _request(
      '$baseUrl/auth/username-available?login=$encoded',
      method: 'GET',
    );
    if (res is Map<String, dynamic>) return res;
    if (res is Map) return Map<String, dynamic>.from(res);
    throw ServerException(AppStrings.invalidServerResponse);
  }

  /// Выполняет запрос на сброс пароля с токеном.
  static Future<Map<String, dynamic>> resetPasswordWithToken({
    required String token,
    required String newPassword,
  }) async {
    final res = await _request(
      '$baseUrl/auth/reset-password',
      method: 'POST',
      body: {'token': token, 'newPassword': newPassword},
    );
    if (res is Map<String, dynamic>) return res;
    if (res is Map) return Map<String, dynamic>.from(res);
    throw ServerException(AppStrings.invalidServerResponse);
  }

  /// Выполняет запрос на получение пользователя.
  static Future<Map<String, dynamic>> getUser() async {
    return _auth(path: '/user', method: 'GET');
  }

  /// Выполняет запрос на получение здоровья.
  static Future<Map<String, dynamic>> getHealth() async {
    final res = await _request('$baseUrl/health', method: 'GET', auth: false);
    if (res is Map<String, dynamic>) return res;
    throw ServerException(AppStrings.invalidServerResponse);
  }

  /// Выполняет запрос на перевод текста.
  static Future<Map<String, dynamic>> translateText({
    required String text,
    String target = 'ru',
  }) async {
    return _auth(
      path: '/translate',
      method: 'POST',
      body: {'text': text, 'target': target},
    );
  }

  /// Выполняет запрос на обновление аватара.
  static Future<Map<String, dynamic>> updateAvatar(String avatarUrl) async {
    return _auth(
      path: '/user/avatar',
      method: 'PUT',
      body: {'avatarUrl': avatarUrl},
    );
  }

  /// Выполняет запрос на обновление роли.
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

  /// Выполняет запрос на обновление профиля.
  static Future<Map<String, dynamic>> updateProfile({
    required String username,
    required String email,
    String? realName,
    int? age,
    String? experience,
  }) async {
    return _auth(
      path: '/user/profile',
      method: 'PUT',
      body: {
        'username': username,
        'email': email,
        'realName':
            realName, // Всегда отправляем, даже если null (для очистки поля)
        'age': age, // Всегда отправляем, даже если null (для очистки поля)
        if (experience != null) 'experience': experience,
      },
    );
  }

  /// Выполняет запрос на изменение пароля.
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

  /// Выполняет запрос на выход из системы.
  /// Локальные токены всегда очищаются; сбой запроса к серверу игнорируется
  /// (сеть, сессия уже отозвана и т.п.).
  static Future<void> logout() async {
    final refresh = await getRefreshToken();
    if (refresh != null && refresh.isNotEmpty) {
      try {
        await _request(
          '$baseUrl/logout',
          method: 'POST',
          body: {'refreshToken': refresh},
        );
      } catch (_) {
        // Не блокируем локальный выход.
      }
    }
    await SecureStorage.removeTokens();
  }

  /// Выполняет запрос на выход из всех устройств.
  static Future<void> logoutAllDevices() async {
    await _request(
      '$baseUrl/logout-all',
      method: 'POST',
      auth: true,
      body: const {},
    );
    await SecureStorage.removeTokens();
  }

  /// Выполняет запрос на получение сессий аутентификации.
  static Future<List<dynamic>> getAuthSessions() async {
    final res = await _auth(path: '/auth-sessions', method: 'GET');
    final data = res['data'];
    if (data is List) return data;
    return const [];
  }

  /// Выполняет запрос на отзыв сессии аутентификации.
  static Future<void> revokeAuthSession(String id) async {
    await _auth(path: '/auth-sessions/$id', method: 'DELETE');
  }

  /// Выполняет запрос на получение сессий.
  static Future<List<dynamic>> getSessions() async {
    final res = await _auth(path: '/sessions', method: 'GET');
    if (res['data'] is List) return res['data'];
    return [];
  }

  /// Выполняет запрос на получение доступных сессий.
  static Future<List<dynamic>> getAvailableSessions() async {
    final res = await _auth(path: '/sessions/available', method: 'GET');
    if (res['data'] is List) return res['data'];
    return [];
  }

  /// Выполняет запрос на получение приглашений к сессии.
  static Future<List<dynamic>> getSessionInvites() async {
    final res = await _auth(path: '/sessions/invites', method: 'GET');
    if (res['data'] is List) return res['data'];
    return [];
  }

  /// Выполняет запрос на создание сессии.
  static Future<Map<String, dynamic>> createSession(
      Map<String, dynamic> data) async {
    return _auth(path: '/sessions', method: 'POST', body: data);
  }

  /// Выполняет запрос на обновление сессии.
  static Future<Map<String, dynamic>> updateSession(
      int id, Map<String, dynamic> data) async {
    return _auth(path: '/sessions/$id', method: 'PUT', body: data);
  }

  /// Выполняет запрос на удаление сессии.
  static Future<void> deleteSession(int id) async {
    await _auth(path: '/sessions/$id', method: 'DELETE');
  }

  /// Выполняет запрос на присоединение к сессии по инвайт-коду.
  static Future<void> joinSession(String inviteCode) async {
    await _auth(
        path: '/sessions/join',
        method: 'POST',
        body: {'inviteCode': inviteCode});
  }

  /// Выполняет запрос на присоединение к сессии по ID.
  static Future<void> joinSessionById(int sessionId) async {
    await _auth(path: '/sessions/$sessionId/join', method: 'POST');
  }

  /// Выполняет запрос на покидание сессии.
  static Future<void> leaveSession(int sessionId) async {
    await _auth(path: '/sessions/$sessionId/leave', method: 'DELETE');
  }

  /// Выполняет запрос на удаление участника из сессии.
  static Future<void> removeParticipant({
    required int sessionId,
    required int participantId,
  }) async {
    await _auth(
      path: '/sessions/$sessionId/participants/$participantId',
      method: 'DELETE',
    );
  }

  /// Выполняет запрос на принятие приглашения к сессии.
  static Future<void> acceptInvite(int sessionId) async {
    await _auth(path: '/sessions/$sessionId/invites/accept', method: 'POST');
  }

  /// Выполняет запрос на отклонение приглашения к сессии.
  static Future<void> declineInvite(int sessionId) async {
    await _auth(path: '/sessions/$sessionId/invites/decline', method: 'POST');
  }

  /// Выполняет запрос на получение друзей.
  static Future<List<dynamic>> getFriends() async {
    final res = await _auth(path: '/friends', method: 'GET');
    if (res['data'] is List) return res['data'];
    return [];
  }

  /// Выполняет запрос на получение входящих заявок в друзья.
  static Future<List<dynamic>> getFriendRequestsIncoming() async {
    final res = await _auth(path: '/friends/requests/incoming', method: 'GET');
    if (res['data'] is List) return res['data'];
    return [];
  }

  /// Выполняет запрос на получение исходящих заявок в друзья.
  static Future<List<dynamic>> getFriendRequestsOutgoing() async {
    final res = await _auth(path: '/friends/requests/outgoing', method: 'GET');
    if (res['data'] is List) return res['data'];
    return [];
  }

  /// Выполняет запрос на отправку заявки в друзья.
  static Future<void> sendFriendRequest(String username) async {
    await _auth(
      path: '/friends/requests',
      method: 'POST',
      body: {'username': username},
    );
  }

  /// Выполняет запрос на пинг присутствия.
  static Future<void> presencePing() async {
    await _auth(path: '/presence/ping', method: 'POST');
  }

  /// Выполняет запрос на принятие заявки в друзья.
  static Future<void> acceptFriendRequest(String requestId) async {
    await _auth(
      path: '/friends/requests/$requestId/accept',
      method: 'POST',
    );
  }

  /// Выполняет запрос на отклонение заявки в друзья.
  static Future<void> declineFriendRequest(String requestId) async {
    await _auth(
      path: '/friends/requests/$requestId/decline',
      method: 'POST',
    );
  }

  /// Выполняет запрос на отмену заявки в друзья.
  static Future<void> cancelFriendRequest(String requestId) async {
    await _auth(
      path: '/friends/requests/$requestId',
      method: 'DELETE',
    );
  }

  /// Выполняет запрос на приглашение друга в сессию.
  static Future<void> inviteFriend(int sessionId, int friendId) async {
    await _auth(
      path: '/sessions/$sessionId/invite',
      method: 'POST',
      body: {'friendId': friendId},
    );
  }

  /// Выполняет запрос на удаление друга.
  static Future<void> removeFriend(int friendId) async {
    await _auth(path: '/friends/$friendId', method: 'DELETE');
  }

  /// Выполняет запрос на получение участников сессии.
  static Future<List<dynamic>> getSessionParticipants(int sessionId) async {
    final res =
        await _auth(path: '/sessions/$sessionId/participants', method: 'GET');
    if (res['data'] is List) return res['data'];
    return [];
  }

  /// Выполняет запрос на получение текущего хода.
  static Future<Map<String, dynamic>?> getCurrentTurn(int sessionId) async {
    final res =
        await _auth(path: '/sessions/$sessionId/current-turn', method: 'GET');
    if (res['data'] != null) return res['data'] as Map<String, dynamic>;
    return null;
  }

  /// Выполняет запрос на получение текущего раунда.
  static Future<Map<String, dynamic>> getCurrentRound(int sessionId) async {
    final res = await _auth(path: '/sessions/$sessionId/round', method: 'GET');
    return res;
  }

  /// Выполняет запрос на добавление участника в сессию.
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

  /// Выполняет запрос на выполнение хода.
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

  /// Выполняет запрос на переключение хода.
  static Future<void> nextTurn(int sessionId) async {
    await _auth(path: '/sessions/$sessionId/next-turn', method: 'POST');
  }

  /// Выполняет запрос на обновление HP участника сессии.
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

  /// Выполняет запрос на получение персонажа.
  static Future<Map<String, dynamic>> getCharacter(int characterId) async {
    return await _auth(
      path: '/characters/$characterId',
      method: 'GET',
    );
  }

  /// Выполняет запрос на выбор персонажа.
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

  /// Выполняет запрос на отмену выбора персонажа.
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

  // --- Firebase (кастомный токен) ---
  /// Выполняет запрос на получение кастомного токена Firebase.
  static Future<String> getFirebaseCustomToken() async {
    final res = await _auth(
      path: '/firebase/custom-token',
      method: 'POST',
    );
    final token = res['token'];
    if (token is String && token.trim().isNotEmpty) return token.trim();
    throw const ServerException('Invalid firebase token');
  }

  /// Выполняет запрос на получение сообщений сессии.
  static Future<List<dynamic>> getSessionMessages(int sessionId) async {
    final res = await _auth(
      path: '/sessions/$sessionId/messages',
      method: 'GET',
    );
    if (res['data'] is List) return res['data'];
    return [];
  }

  /// Выполняет запрос на отправку сообщения в чате.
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

  /// Выполняет запрос на отправку броска кубика.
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

  /// Выполняет запрос на установку готовности участника сессии.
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

  /// Выполняет запрос на начало игры.
  static Future<void> startGame(int sessionId) async {
    await _auth(
      path: '/sessions/$sessionId/start',
      method: 'POST',
    );
  }

  /// Выполняет запрос на окончание боя.
  static Future<void> endCombat(int sessionId) async {
    await _auth(
      path: '/sessions/$sessionId/combat/end',
      method: 'POST',
    );
  }

  /// Выполняет запрос на получение журнала сессии.
  static Future<List<dynamic>> getSessionJournal(int sessionId) async {
    final res = await _auth(
      path: '/sessions/$sessionId/journal',
      method: 'GET',
    );
    if (res['data'] is List) return res['data'];
    return [];
  }

  /// Выполняет запрос на создание записи в журнале сессии.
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
