import '../api/api_service.dart';
import '../api/secure_storage.dart';
import '../../domain/models/user/user_model.dart';

/// Репозиторий для работы с авторизацией и регистрацией.
class AuthRepository {
  /// Логинит пользователя.
  Future<Map<String, dynamic>> login({
    required String login,
    required String password,
  }) async {
    final response = await ApiService.login(login: login, password: password);
    final accessToken = response['accessToken'];
    final refreshToken = response['refreshToken'];

    if (accessToken is! String || accessToken.isEmpty) {
      throw Exception('Не получен accessToken');
    }
    if (refreshToken is! String || refreshToken.isEmpty) {
      throw Exception('Не получен refreshToken');
    }

    await ApiService.saveTokens(access: accessToken, refresh: refreshToken);
    return response;
  }

  /// Регистрирует пользователя.
  Future<void> register({
    required String login,
    required String email,
    required String password,
    String realName = '',
    int age = 0,
    String experience = 'Новичок',
    String preferredRole = 'Игрок',
  }) async {
    await ApiService.register(
      login: login,
      email: email,
      password: password,
      realName: realName,
      age: age,
      experience: experience,
      preferredRole: preferredRole,
    );
  }

  /// Запрашивает сброс пароля.
  Future<Map<String, dynamic>> requestPasswordReset({
    required String email,
  }) {
    return ApiService.requestPasswordReset(email: email);
  }

  /// Сбрасывает пароль с токеном.
  Future<void> resetPasswordWithToken({
    required String token,
    required String newPassword,
  }) {
    return ApiService.resetPasswordWithToken(
      token: token,
      newPassword: newPassword,
    );
  }

  /// Проверяет, свободен ли логин.
  Future<Map<String, dynamic>> checkUsernameAvailable({
    required String login,
  }) {
    return ApiService.checkUsernameAvailable(login: login);
  }

  /// Получает текущего пользователя.
  Future<User?> getCurrentUser() async {
    try {
      final data = await ApiService.getUser();
      return User.fromMap(data);
    } catch (e) {
      final errorStr = e.toString();
      if (errorStr.contains('401') ||
          errorStr.contains('Unauthorized') ||
          errorStr.contains('Сессия истекла')) {
        try {
          await ApiService.refreshTokenIfNeeded();
          final data = await ApiService.getUser();
          return User.fromMap(data);
        } catch (_) {
          return null;
        }
      }
      return null;
    }
  }

  /// Удаляет сохранённые токены без запросов к API.
  Future<void> clearStoredTokens() => SecureStorage.removeTokens();

  /// Выходит из аккаунта.
  Future<void> logout() => ApiService.logout();

  /// Выходит из аккаунта на всех устройствах.
  Future<void> logoutAllDevices() => ApiService.logoutAllDevices();

  /// Получает список авторизованных сессий.
  Future<List<dynamic>> getAuthSessions() => ApiService.getAuthSessions();

  /// Отозывает авторизацию сессии.
  Future<void> revokeAuthSession(String id) => ApiService.revokeAuthSession(id);

  /// Обновляет аватар пользователя.
  Future<User?> updateAvatar(String avatarUrl) async {
    final data = await ApiService.updateAvatar(avatarUrl);
    return User.fromMap(data);
  }

  /// Обновляет роль пользователя.
  Future<User?> updateRole({required String role, bool add = true}) async {
    final data = await ApiService.updateRole(role: role, add: add);
    return User.fromMap(data);
  }

  /// Обновляет профиль пользователя.
  Future<User?> updateProfile({
    required String username,
    required String email,
    String? realName,
    int? age,
    String? experience,
  }) async {
    final data = await ApiService.updateProfile(
      username: username,
      email: email,
      realName: realName,
      age: age,
      experience: experience,
    );
    return User.fromMap(data);
  }

  /// Меняет пароль пользователя.
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    await ApiService.changePassword(
      oldPassword: oldPassword,
      newPassword: newPassword,
    );
  }

  /// Очищает токены, если они истекли.
  Future<void> clearTokensIfExpired() async {
    try {
      await ApiService.refreshTokenIfNeeded();
    } catch (_) {
      await ApiService.logout();
    }
  }
}
