import '../../../core/constants/app_strings.dart';
import '../../../domain/models/friend/friend_model.dart';
import '../../../domain/models/notification/app_notification_model.dart';
import '../notification_sync_keys.dart';

class FriendRequestsNotificationSource {
  FriendRequestsNotificationSource._();

  static List<AppNotification> build(List<Friend> incoming) {
    final pending = incoming.where((f) {
      final s = f.status;
      return s == null || s == FriendRequestStatus.pending;
    });

    return pending.map((f) {
      final marker = f.createdAt?.toUtc().toIso8601String() ?? '';
      return AppNotification(
        id: 'friend_request:${f.id}',
        type: AppNotificationType.friendRequest,
        title: AppStrings.notificationFriendRequestTitle,
        body: AppStrings.notificationFriendRequestBody
            .replaceAll('{name}', f.username),
        data: {
          'request_id': f.id,
          NotificationSyncKeys.syncMarker: marker,
        },
        createdAt: f.createdAt ?? DateTime.now(),
        status: AppNotificationStatus.unread,
      );
    }).toList();
  }
}
