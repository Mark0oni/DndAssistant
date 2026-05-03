import 'dart:async';

import '../domain/models/user/user_model.dart';
import '../data/repositories/auth_repository.dart';
import '../data/api/api_exceptions.dart';
import '../core/base_provider.dart';
import '../core/constants/app_strings.dart';
import '../core/utils/error_handler.dart';

/// Провайдер для работы с авторизацией и регистрацией
class AuthProvider extends BaseProvider {
  /// Репозиторий для работы с авторизацией и регистрацией
  final AuthRepository _repo = AuthRepository();

  /// Пользователь
  User? _user;

  User? get user => _user;

  /// ID пользователя
  int? get userId => _user?.id;

  /// Является ли пользователь авторизованным
  bool get isLoggedIn => _user != null;

  /// Является ли пользователь мастером
  bool get isMaster => _user?.isMaster ?? false;

  /// Является ли пользователь игроком
  bool get isPlayer => _user?.isPlayer ?? false;

  /// Является ли пользователь авторизованным
  bool get isAuthed => isLoggedIn;

  /// Есть токены, но профиль не загрузился (сеть и т.п.) — можно «Повторить»
  bool get shouldRetrySessionLoad => _recoverableOfflineSession;

  bool _recoverableOfflineSession = false;

  /// Загружает пользователя
  Future<void> hydrate() async {
    const timeout = Duration(seconds: 45);
    try {
      await checkAuth().timeout(timeout);
    } on TimeoutException catch (_) {
      if (await _repo.hasStoredRefreshToken()) {
        await Future<void>.delayed(const Duration(seconds: 2));
        try {
          await checkAuth().timeout(timeout);
        } on TimeoutException {
          await _failHydrateRecoverable(AppStrings.serverNotResponding);
        }
      } else {
        _user = null;
        _finishHydrateWithoutSavedSession();
      }
    }
  }

  void _finishHydrateWithoutSavedSession() {
    _recoverableOfflineSession = false;
    setLoading(false);
  }

  Future<void> _failHydrateRecoverable(String message) async {
    _user = null;
    if (await _repo.hasStoredRefreshToken()) {
      _recoverableOfflineSession = true;
      setError(message);
    } else {
      _recoverableOfflineSession = false;
    }
    setLoading(false);
  }

  /// Проверяет авторизацию пользователя
  Future<void> checkAuth() async {
    setLoading(true);
    clearError();

    try {
      _user = await _repo.getCurrentUser();
      _recoverableOfflineSession = false;
    } on NetworkException catch (e) {
      _user = null;
      if (await _repo.hasStoredRefreshToken()) {
        _recoverableOfflineSession = true;
        setError(ErrorHandler.message(e));
      } else {
        _recoverableOfflineSession = false;
        setError(ErrorHandler.message(e));
      }
    } on TimeoutException catch (e) {
      _user = null;
      if (await _repo.hasStoredRefreshToken()) {
        _recoverableOfflineSession = true;
        setError(ErrorHandler.message(e));
      } else {
        _recoverableOfflineSession = false;
        setError(ErrorHandler.message(e));
      }
    } catch (e) {
      _user = null;
      _recoverableOfflineSession = false;
      setError(ErrorHandler.message(e));
    } finally {
      setLoading(false);
    }
  }

  /// Логинит пользователя
  Future<bool> login(String login, String password) async {
    final result = await execute(() async {
      await _repo.login(login: login, password: password);
      await checkAuth();
      return true;
    });
    return result != null;
  }

  /// Регистрирует пользователя
  Future<bool> register({
    required String login,
    required String email,
    required String password,
    String realName = '',
    int age = 0,
    String experience = AppStrings.beginner,
    String preferredRole = AppStrings.player,
  }) async {
    final result = await execute(() async {
      await _repo.register(
        login: login,
        email: email,
        password: password,
        realName: realName,
        age: age,
        experience: experience,
        preferredRole: preferredRole,
      );
      // После регистрации сервер возвращает готовую сессию, поэтому
      // выполняем обычный вход для синхронизации текущего пользователя
      await _repo.login(login: login, password: password);
      await checkAuth();
      return true;
    });
    return result != null;
  }

  /// Выходит из аккаунта (локально всегда завершается, см. [ApiService.logout])
  /// Возвращает `false` только если не удалось завершить операцию (см. [error])
  Future<bool> logout() async {
    final result = await execute(() async {
      await _repo.logout();
      return true;
    });
    if (result != true) return false;
    _user = null;
    _recoverableOfflineSession = false;
    notifyListeners();
    return true;
  }

  /// Только локально: убирает токены и кэш пользователя (если штатный [logout] не удался)
  Future<void> discardLocalSession() async {
    clearError();
    try {
      await _repo.clearStoredTokens();
    } catch (_) {}
    _user = null;
    _recoverableOfflineSession = false;
    notifyListeners();
  }

  /// Обновляет аватар пользователя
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

  /// Обновляет роль пользователя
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

  /// Обновляет профиль пользователя
  Future<bool> updateProfile({
    required String username,
    required String email,
    String? realName,
    int? age,
    String? experience,
  }) async {
    final result = await execute(() async {
      final updatedUser = await _repo.updateProfile(
        username: username,
        email: email,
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

  /// Меняет пароль пользователя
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

  /// Запрашивает сброс пароля
  Future<Map<String, dynamic>?> requestPasswordReset(String email) {
    return execute(() => _repo.requestPasswordReset(email: email));
  }

  /// Проверяет доступность логина
  Future<bool?> checkUsernameAvailable(String login) async {
    final result =
        await execute(() => _repo.checkUsernameAvailable(login: login));
    final value = result?['available'];
    if (value is bool) return value;
    return null;
  }

  /// Сбрасывает пароль с токеном
  Future<bool> resetPasswordWithToken({
    required String token,
    required String newPassword,
  }) async {
    final result = await execute(() async {
      await _repo.resetPasswordWithToken(
        token: token,
        newPassword: newPassword,
      );
      return true;
    });
    return result ?? false;
  }
}
