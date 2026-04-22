import '../../domain/models/notification/app_notification_model.dart';
import 'notification_sync_keys.dart';

/// Слияние локальной ленты с актуальными заявками и приглашениями с сервера.
class NotificationMerge {
  NotificationMerge._();

  static List<AppNotification> apply({
    required List<AppNotification> existing,
    required List<AppNotification> activeFriendNotifications,
    required List<AppNotification> activeSessionNotifications,
  }) {
    final activeFriendIds =
        activeFriendNotifications.map((e) => e.id).toSet();
    final activeSessionIds =
        activeSessionNotifications.map((e) => e.id).toSet();
    final existingById = {for (final n in existing) n.id: n};

    final others = existing
        .where(
          (n) =>
              n.type != AppNotificationType.friendRequest &&
              n.type != AppNotificationType.sessionInvite,
        )
        .toList();

    final resolvedFriends = existing
        .where(
          (n) =>
              n.type == AppNotificationType.friendRequest &&
              !activeFriendIds.contains(n.id),
        )
        .map(
          (n) => n.isUnread
              ? n.copyWith(status: AppNotificationStatus.read)
              : n,
        )
        .toList();

    final resolvedSessions = existing
        .where(
          (n) =>
              n.type == AppNotificationType.sessionInvite &&
              !activeSessionIds.contains(n.id),
        )
        .map(
          (n) => n.isUnread
              ? n.copyWith(status: AppNotificationStatus.read)
              : n,
        )
        .toList();

    final mergedFriends = activeFriendNotifications
        .map((incoming) => _coalesce(existingById[incoming.id], incoming))
        .toList();

    final mergedSessions = activeSessionNotifications
        .map((incoming) => _coalesce(existingById[incoming.id], incoming))
        .toList();

    final combined = [
      ...others,
      ...resolvedFriends,
      ...resolvedSessions,
      ...mergedFriends,
      ...mergedSessions,
    ];

    final byId = <String, AppNotification>{};
    for (final n in combined) {
      byId[n.id] = n;
    }
    final deduped = byId.values.toList();
    deduped.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return deduped;
  }

  static AppNotification _coalesce(AppNotification? prev, AppNotification incoming) {
    if (prev == null) return incoming;

    final prevMarker = prev.data[NotificationSyncKeys.syncMarker] ?? '';
    final nextMarker = incoming.data[NotificationSyncKeys.syncMarker] ?? '';

    if (prev.status == AppNotificationStatus.read) {
      if (prevMarker == nextMarker) {
        return incoming.copyWith(
          status: AppNotificationStatus.read,
          createdAt: prev.createdAt,
        );
      }
      return incoming;
    }

    return incoming.copyWith(status: AppNotificationStatus.unread);
  }
}
