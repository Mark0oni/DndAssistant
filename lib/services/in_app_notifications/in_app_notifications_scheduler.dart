import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../app_navigator_key.dart';
import '../../providers/auth_provider.dart';
import 'in_app_notifications_sync.dart';

/// Откладывает синхронизацию уведомлений до кадра с валидным контекстом навигатора.
class InAppNotificationsScheduler {
  InAppNotificationsScheduler._();
  static final InAppNotificationsScheduler instance =
      InAppNotificationsScheduler._();

  void schedule() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = appNavigatorKey.currentContext;
      if (ctx == null) return;
      final authed = Provider.of<AuthProvider>(ctx, listen: false).isAuthed;
      if (!authed) return;
      unawaited(InAppNotificationsSync.run(ctx));
    });
  }
}
