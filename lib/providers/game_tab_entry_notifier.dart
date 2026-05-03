import 'dart:async' show unawaited;

import 'package:flutter/foundation.dart';

import '../data/local/game_tab_entry_prefs.dart';
import '../data/repositories/auth_repository.dart';

/// Состояние прохождения первичного экрана вкладки «Игровой стол» (`GameTabEntryPrefs`)
/// 
/// Используется, чтобы не позволять менять роли в настройках до этого шага и чтобы
/// показывать заглушку роли в профиле до завершения входа на вкладку
class GameTabEntryNotifier extends ChangeNotifier {
  final AuthRepository _authRepo = AuthRepository();
  bool? _entryCompleted;
  int? _trackedUserId;

  /// `null` — загрузка prefs для текущего пользователя ещё не завершилась
  bool? get entryCompletedForCurrentUser => _entryCompleted;

  /// Синхронизация с [AuthProvider]: сброс при выходе, загрузка prefs при смене userId
  void onAuthUserChanged(int? newUserId) {
    if (newUserId == null) {
      resetTracking();
      return;
    }
    if (newUserId == _trackedUserId && _entryCompleted != null) {
      return;
    }
    unawaited(refresh(userId: newUserId));
  }

  Future<void> refresh({required int? userId}) async {
    if (userId == null) {
      final changed =
          _trackedUserId != null || _entryCompleted != null;
      _trackedUserId = null;
      _entryCompleted = false;
      if (changed) notifyListeners();
      return;
    }

    final completed = await GameTabEntryPrefs.isEntryCompleted(userId);
    _trackedUserId = userId;
    _entryCompleted = completed;
    notifyListeners();
    if (!completed) {
      unawaited(_authRepo.syncGameTabEntryCompleted(false));
    }
  }

  Future<void> markCompleted(int userId) async {
    await GameTabEntryPrefs.setEntryCompleted(userId, true);
    if (_trackedUserId != userId) _trackedUserId = userId;
    _entryCompleted = true;
    notifyListeners();
    unawaited(_authRepo.syncGameTabEntryCompleted(true));
  }

  /// После выхода из аккаунта локальный кеш не должен блокировать следующего пользователя
  void resetTracking() {
    final changed =
        _trackedUserId != null || _entryCompleted != null;
    _trackedUserId = null;
    _entryCompleted = null;
    if (changed) notifyListeners();
  }
}
