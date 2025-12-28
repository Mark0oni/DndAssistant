import '../api/api_service.dart';
import '../../domain/models/user/user_model.dart';

class AuthRepository {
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

  Future<void> register({
    required String login,
    required String password,
    String realName = '',
    int age = 0,
    String experience = 'Новичок',
    String preferredRole = 'Игрок',
  }) async {
    await ApiService.register(
      login: login,
      password: password,
      realName: realName,
      age: age,
      experience: experience,
      preferredRole: preferredRole,
    );
  }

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

  Future<void> logout() => ApiService.logout();

  Future<User?> updateAvatar(String avatarUrl) async {
    final data = await ApiService.updateAvatar(avatarUrl);
    return User.fromMap(data);
  }

  Future<User?> updateRole({required String role, bool add = true}) async {
    final data = await ApiService.updateRole(role: role, add: add);
    return User.fromMap(data);
  }

  Future<User?> updateProfile({
    required String username,
    String? realName,
    int? age,
    String? experience,
  }) async {
    final data = await ApiService.updateProfile(
      username: username,
      realName: realName,
      age: age,
      experience: experience,
    );
    return User.fromMap(data);
  }

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    await ApiService.changePassword(
      oldPassword: oldPassword,
      newPassword: newPassword,
    );
  }

  Future<void> clearTokensIfExpired() async {
    try {
      await ApiService.refreshTokenIfNeeded();
    } catch (_) {
      await ApiService.logout();
    }
  }
}
