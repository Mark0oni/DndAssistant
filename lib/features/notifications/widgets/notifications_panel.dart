import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../domain/models/chat/conversation_ref.dart';
import '../../../domain/models/notification/app_notification_model.dart';
import '../../../features/chat/screens/chat_screen.dart';
import '../../../features/main/home_navigation_bus.dart';
import '../../../features/sessions/screens/session_game_screen.dart';
import '../../../features/sessions/screens/sessions_tool_screen.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/notifications_provider.dart';
import '../../../providers/session_provider.dart';
import '../../../services/in_app_notifications/in_app_notifications_scheduler.dart';

class NotificationsPanel extends StatefulWidget {
  final VoidCallback onClose;

  const NotificationsPanel({super.key, required this.onClose});

  @override
  State<NotificationsPanel> createState() => _NotificationsPanelState();
}

class _NotificationsPanelState extends State<NotificationsPanel> {
  @override
  void initState() {
    super.initState();
    InAppNotificationsScheduler.instance.schedule();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = context.watch<NotificationsProvider>();
    final items = provider.items;

    return Material(
      color: Colors.transparent,
      child: SafeArea(
        child: Align(
          alignment: Alignment.centerRight,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Container(
              width: MediaQuery.of(context).size.width * 0.86,
              decoration: BoxDecoration(
                color: AppStyles.card(isDark),
                borderRadius: BorderRadius.horizontal(
                  left: Radius.circular(AppRadii.large),
                ),
                border: Border.all(
                  color: AppStyles.primaryAccent(isDark).withOpacity(0.18),
                  width: 1,
                ),
              ),
              child: Column(
                children: [
                  _Header(onClose: widget.onClose),
                  AppSpacing.gap8,
                  Expanded(
                    child: (provider.isLoading && !provider.isHydrated)
                        ? const Center(child: CircularProgressIndicator())
                        : items.isEmpty
                        ? _Empty(isDark: isDark)
                        : ListView.separated(
                            padding: AppSpacing.notificationsPanelListPadding,
                            itemCount: items.length,
                            separatorBuilder: (_, __) => AppSpacing.gap12,
                            itemBuilder: (context, i) {
                              final n = items[i];
                              return _NotificationTile(
                                notification: n,
                                onTap: () async {
                                  await context
                                      .read<NotificationsProvider>()
                                      .markRead(n.id);
                                  await _handleTap(context, n);
                                  widget.onClose();
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _handleTap(BuildContext context, AppNotification n) async {
  switch (n.type) {
    case AppNotificationType.friendRequest:
      HomeNavigationBus.instance.goToTab(0);
      return;
    case AppNotificationType.sessionInvite:
      HomeNavigationBus.instance.goToTab(1);
      final sessions = context.read<SessionProvider>();
      try {
        await sessions.loadSessions(force: true);
      } catch (_) {}
      try {
        await sessions.loadAvailableSessions(force: true);
      } catch (_) {}
      if (!context.mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => const SessionsToolScreen(),
        ),
      );
      return;
    case AppNotificationType.chatMessage:
      await _openChatFromNotification(context, n);
      return;
    default:
      return;
  }
}

Future<void> _openChatFromNotification(
  BuildContext context,
  AppNotification n,
) async {
  final conversationId = n.data['conversation_id'];
  if (conversationId == null || conversationId.trim().isEmpty) return;

  final auth = context.read<AuthProvider>();
  final me = auth.user;
  if (me == null) return;

  if (conversationId.startsWith('dm_')) {
    final parts = conversationId.split('_');
    if (parts.length < 3) return;
    final a = int.tryParse(parts[1]);
    final b = int.tryParse(parts[2]);
    if (a == null || b == null) return;
    final otherId = (a == me.id) ? b : (b == me.id ? a : null);
    if (otherId == null) return;
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ChatScreen(
          conversation: ConversationRef.dm(userIdA: a, userIdB: b),
          memberUserIds: [a, b],
          title: AppStrings.notificationDmChatTitle,
          dmPeerUserId: otherId,
        ),
      ),
    );
    return;
  }

  if (conversationId.startsWith('campaign_')) {
    final raw = conversationId.substring('campaign_'.length);
    final sessionId = int.tryParse(raw);
    if (sessionId == null) return;

    final sessions = context.read<SessionProvider>();
    if (sessions.sessions.isEmpty) {
      try {
        await sessions.loadSessions();
      } catch (_) {}
    }
    final idx = sessions.sessions.indexWhere((s) => s.id == sessionId);
    if (idx == -1) return;
    final session = sessions.sessions[idx];
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => SessionGameScreen(
          session: session,
          initialTabIndex: 1,
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final VoidCallback onClose;

  const _Header({required this.onClose});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final unread = context.watch<NotificationsProvider>().unreadCount;

    return Container(
      padding: AppSpacing.notificationsPanelHeaderPadding,
      decoration: BoxDecoration(
        color: AppStyles.primaryAccent(isDark),
        borderRadius: BorderRadius.horizontal(
          left: Radius.circular(AppRadii.large),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.notifications, color: Colors.white),
          AppSpacing.w10,
          Expanded(
            child: Text(
              AppStrings.notificationsPanelTitle,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
          if (unread > 0)
            Container(
              padding: AppSpacing.symmetricH10V6,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(isDark ? 0.18 : 0.22),
                borderRadius: AppRadii.pillRadius,
                border: Border.all(
                  color: Colors.white.withOpacity(0.32),
                  width: 1,
                ),
              ),
              child: Text(
                '$unread',
                style: textTheme.labelLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          AppSpacing.w6,
          IconButton(
            onPressed: () =>
                context.read<NotificationsProvider>().markAllRead(),
            tooltip: AppStrings.notificationsMarkAllReadTooltip,
            icon: const Icon(Icons.done_all, color: Colors.white),
          ),
          IconButton(
            onPressed: onClose,
            tooltip: AppStrings.notificationsCloseTooltip,
            icon: const Icon(Icons.close, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  final bool isDark;
  const _Empty({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: AppSpacing.screen,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.notifications_none,
              size: 56,
              color: AppStyles.textSecondary(isDark),
            ),
            AppSpacing.gap10,
            Text(
              AppStrings.notificationsEmptyTitle,
              style: textTheme.titleMedium?.copyWith(
                color: AppStyles.text(isDark),
              ),
              textAlign: TextAlign.center,
            ),
            AppSpacing.gap6,
            Text(
              AppStrings.notificationsEmptySubtitle,
              style: textTheme.bodyMedium?.copyWith(
                color: AppStyles.textSecondary(isDark),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onTap;

  const _NotificationTile({
    required this.notification,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final dt = DateFormat('dd.MM.yyyy HH:mm').format(notification.createdAt);

    final isUnread = notification.isUnread;
    final accent = isUnread
        ? AppStyles.primaryAccent(isDark)
        : AppStyles.textSecondary(isDark);

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.mediumRadius,
      child: Container(
        padding: AppSpacing.all14,
        decoration: BoxDecoration(
          color: isUnread
              ? AppStyles.primaryAccent(isDark).withOpacity(isDark ? 0.12 : 0.08)
              : AppStyles.background(isDark).withOpacity(isDark ? 0.18 : 0.35),
          borderRadius: AppRadii.mediumRadius,
          border: Border.all(
            color: accent.withOpacity(isUnread ? 0.35 : 0.18),
            width: 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 10,
              height: 10,
              margin: AppSpacing.padTop4,
              decoration: BoxDecoration(
                color: isUnread
                    ? AppStyles.primaryAccent(isDark)
                    : Colors.transparent,
                borderRadius: AppRadii.pillRadius,
                border: Border.all(
                  color: AppStyles.primaryAccent(isDark)
                      .withOpacity(isUnread ? 0.0 : 0.3),
                  width: 1,
                ),
              ),
            ),
            AppSpacing.w12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppStyles.text(isDark),
                          ),
                        ),
                      ),
                      AppSpacing.w8,
                      Container(
                        padding: AppSpacing.symmetricH10V6,
                        decoration: BoxDecoration(
                          color: accent.withOpacity(0.12),
                          borderRadius: AppRadii.pillRadius,
                          border: Border.all(
                            color: accent.withOpacity(0.22),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          isUnread
                              ? AppStrings.notificationsStatusNew
                              : AppStrings.notificationsStatusRead,
                          style: textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                  AppSpacing.gap6,
                  Text(
                    notification.body,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppStyles.textSecondary(isDark),
                      height: 1.25,
                    ),
                  ),
                  AppSpacing.gap10,
                  Text(
                    dt,
                    style: textTheme.labelSmall?.copyWith(
                      color: AppStyles.textSecondary(isDark),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
