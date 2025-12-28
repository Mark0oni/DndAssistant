import 'dart:async';

import '../domain/models/user/user_model.dart';
import '../data/repositories/auth_repository.dart';
import '../core/base_provider.dart';

class AuthProvider extends BaseProvider {
  final AuthRepository _repo = AuthRepository();

  User? _user;

  User? get user => _user;
  int? get userId => _user?.id;

  bool get isLoggedIn => _user != null;
  bool get isMaster => _user?.isMaster ?? false;
  bool get isPlayer => _user?.isPlayer ?? false;
  bool get isAuthed => isLoggedIn;

  Future<void> hydrate() async {
    try {
      await checkAuth().timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          _user = null;
          setLoading(false);
        },
      );
    } catch (e) {
      final errorStr = e.toString();
      if (errorStr.contains('401') ||
          errorStr.contains('Unauthorized') ||
          errorStr.contains('Сессия истекла')) {
        try {
          await _repo.clearTokensIfExpired();
          await checkAuth();
        } catch (_) {
          _user = null;
          setLoading(false);
        }
      } else {
        _user = null;
        setLoading(false);
      }
    }
  }

  Future<void> checkAuth() async {
    setLoading(true);
    clearError();

    try {
      _user = await _repo.getCurrentUser();
    } catch (e) {
      _user = null;
      setError(e.toString());
    } finally {
      setLoading(false);
    }
  }

  Future<bool> login(String login, String password) async {
    final result = await execute(() async {
      await _repo.login(login: login, password: password);
      await checkAuth();
      return true;
    });
    return result != null;
  }

  Future<bool> register({
    required String login,
    required String password,
    String realName = '',
    int age = 0,
    String experience = 'Новичок',
    String preferredRole = 'Игрок',
  }) async {
    final result = await execute(() async {
      await _repo.register(
        login: login,
        password: password,
        realName: realName,
        age: age,
        experience: experience,
        preferredRole: preferredRole,
      );
      return true;
    });
    return result != null;
  }

  Future<void> logout() async {
    await execute(() async {
      await _repo.logout();
      _user = null;
    });
  }

  Future<bool> updateAvatar(String avatarUrl) async {
    final result = await execute(() async {
      final updatedUser = await _repo.updateAvatar(avatarUrl);
      if (updatedUser != null) {
        _user = updatedUser;
        notifyListeners();
        return true;
      }
      return false;
    });
    return result ?? false;
  }

  Future<bool> updateRole({required String role, bool add = true}) async {
    final result = await execute(() async {
      final updatedUser = await _repo.updateRole(role: role, add: add);
      if (updatedUser != null) {
        _user = updatedUser;
        notifyListeners();
        return true;
      }
      return false;
    });
    return result ?? false;
  }

  Future<bool> updateProfile({
    required String username,
    String? realName,
    int? age,
    String? experience,
  }) async {
    final result = await execute(() async {
      final updatedUser = await _repo.updateProfile(
        username: username,
        realName: realName,
        age: age,
        experience: experience,
      );
      if (updatedUser != null) {
        _user = updatedUser;
        notifyListeners();
        return true;
      }
      return false;
    });
    return result ?? false;
  }

  Future<bool> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    final result = await execute(() async {
      await _repo.changePassword(
        oldPassword: oldPassword,
        newPassword: newPassword,
      );
      return true;
    });
    return result ?? false;
  }
}
