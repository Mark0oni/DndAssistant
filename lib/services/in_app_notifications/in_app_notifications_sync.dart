import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/friend_repository.dart';
import '../../data/repositories/session_repository.dart';
import '../../domain/models/friend/friend_model.dart';
import '../../domain/models/session/session_invite_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notifications_provider.dart';
import 'notification_merge.dart';
import 'sources/friend_requests_notification_source.dart';
import 'sources/session_invites_notification_source.dart';

/// Подтягивает с сервера заявки в друзья и приглашения в сессии, обновляет ленту.
class InAppNotificationsSync {
  InAppNotificationsSync._();

  static Future<void> run(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    if (!auth.isAuthed) return;

    final notifications = context.read<NotificationsProvider>();
    await notifications.hydrate();

    var incoming = const <Friend>[];
    var invites = const <SessionInvite>[];
    try {
      incoming = await FriendRepository().getFriendRequestsIncoming();
    } catch (_) {}
    try {
      invites = await SessionRepository().getSessionInvites();
    } catch (_) {}

    final friendNotifs = FriendRequestsNotificationSource.build(incoming);
    final sessionNotifs = SessionInvitesNotificationSource.build(invites);

    final merged = NotificationMerge.apply(
      existing: notifications.items,
      activeFriendNotifications: friendNotifs,
      activeSessionNotifications: sessionNotifs,
    );
    await notifications.applySyncedSnapshot(merged);
  }
}
