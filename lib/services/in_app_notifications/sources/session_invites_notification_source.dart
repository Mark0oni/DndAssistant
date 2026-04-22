import '../../../core/constants/app_strings.dart';
import '../../../domain/models/notification/app_notification_model.dart';
import '../../../domain/models/session/session_invite_model.dart';
import '../notification_sync_keys.dart';

class SessionInvitesNotificationSource {
  SessionInvitesNotificationSource._();

  static List<AppNotification> build(List<SessionInvite> invites) {
    return invites.map((inv) {
      final marker = inv.createdAt.toUtc().toIso8601String();
      return AppNotification(
        id: 'session_invite:${inv.sessionId}',
        type: AppNotificationType.sessionInvite,
        title: AppStrings.notificationSessionInviteTitle,
        body: AppStrings.notificationSessionInviteBody
            .replaceAll('{session}', inv.sessionName)
            .replaceAll('{from}', inv.fromLogin),
        data: {
          'session_id': '${inv.sessionId}',
          'session_name': inv.sessionName,
          'from': inv.fromLogin,
          NotificationSyncKeys.syncMarker: marker,
        },
        createdAt: inv.createdAt,
        status: AppNotificationStatus.unread,
      );
    }).toList();
  }
}
