import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../data/api/api_service.dart';
import '../providers/auth_provider.dart';

/// Лёгкий heartbeat присутствия.
/// Обновляет last_seen даже без действий пользователя.
class PresenceService with WidgetsBindingObserver {
  PresenceService._();
  static final PresenceService instance = PresenceService._();

  Timer? _timer;
  bool _started = false;
  AuthProvider? _auth;

  void start(BuildContext context) {
    if (_started) return;
    _started = true;
    _auth = context.read<AuthProvider>();
    WidgetsBinding.instance.addObserver(this);
    _schedule();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _started = false;
    _auth = null;
    WidgetsBinding.instance.removeObserver(this);
  }

  void _schedule() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 60), (_) => _ping());
    // Сразу один ping при старте
    _ping();
  }

  Future<void> _ping() async {
    final auth = _auth;
    if (auth == null) return;
    if (!auth.isAuthed) return;
    try {
      await ApiService.presencePing();
    } catch (_) {
      // по возможности, ошибки игнорируем
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // При возврате в приложение — снова расписание; в фоне таймер останавливаем.
    if (state == AppLifecycleState.resumed) {
      _schedule();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      _timer?.cancel();
      _timer = null;
    }
  }
}

