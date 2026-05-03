import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../domain/models/chat/conversation_ref.dart';
import '../../../domain/models/notification/app_notification_model.dart';
import '../../../domain/models/notification/app_notification_type_model.dart';
import '../../../features/chat/screens/chat_screen.dart';
import '../../../features/main/home_navigation_bus.dart';
import '../../../features/sessions/screens/session_game_screen.dart';
import '../../../features/sessions/screens/game_tab_gate_screen.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/friend_provider.dart';
import '../../../providers/notifications_provider.dart';
import '../../../providers/session_provider.dart';

class NotificationsPanel extends StatefulWidget {
  const NotificationsPanel({super.key});

  @override
  State<NotificationsPanel> createState() => _NotificationsPanelState();
}

class _NotificationsPanelState extends State<NotificationsPanel> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = context.watch<NotificationsProvider>();
    final items = provider.items;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: _HeaderTitle(unread: provider.unreadCount),
        actions: [
          IconButton(
            onPressed: items.isNotEmpty
                ? () => context.read<NotificationsProvider>().clear()
                : null,
            tooltip: AppStrings.notificationsClearAllTooltip,
            icon: const Icon(Icons.delete_sweep_rounded, color: Colors.white),
          ),
          IconButton(
            onPressed: provider.unreadCount > 0
                ? () => context.read<NotificationsProvider>().markAllRead()
                : null,
            tooltip: AppStrings.notificationsMarkAllReadTooltip,
            icon: const Icon(Icons.done_all_rounded, color: Colors.white),
          ),
          AppSpacing.w6,
        ],
      ),
      body: SafeArea(
        top: false,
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
                          if (!context.mounted) return;
                          await _handleTap(context, n);
                        },
                      );
                    },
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
      HomeNavigationBus.instance.goToTab(2);
      if (!context.mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => const GameTabGateScreen(),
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
    final myUid = FirebaseAuth.instance.currentUser?.uid;
    final friendProvider = context.read<FriendProvider>();
    await friendProvider.ensureFresh();
    final friends = friendProvider.friends;
    String? peerUid;
    for (final f in friends) {
      final fid = _extractFriendId(f.id, me.id);
      if (fid == otherId) {
        peerUid = f.firebaseUid?.trim();
        break;
      }
    }
    if (myUid == null || myUid.isEmpty || peerUid == null || peerUid.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppStrings.notificationOpenChatFailed),
          ),
        );
      }
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ChatScreen(
          conversation: ConversationRef.dmByFirebaseUids(
            uidA: myUid,
            uidB: peerUid!,
          ),
          memberUserIds: [a, b],
          title: AppStrings.notificationDmChatTitle,
          dmPeerUserId: otherId,
        ),
      ),
    );
    return;
  }

  if (conversationId.startsWith('dm2_')) {
    final otherId = int.tryParse(n.data['related_user_id'] ?? '');
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ChatScreen(
          conversation: ConversationRef(
            id: conversationId,
            type: ConversationType.dm,
          ),
          memberUserIds: [
            me.id,
            if (otherId != null) otherId,
          ],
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

int? _extractFriendId(String raw, int myId) {
  final direct = int.tryParse(raw.trim());
  if (direct != null) return direct;
  final parts = raw
      .split('_')
      .map((p) => int.tryParse(p))
      .whereType<int>()
      .toList(growable: false);
  if (parts.isEmpty) return null;
  if (parts.length == 1) return parts.first;
  if (parts[0] == myId) return parts[1];
  if (parts[1] == myId) return parts[0];
  return parts.last;
}

class _HeaderTitle extends StatelessWidget {
  const _HeaderTitle({required this.unread});

  final int unread;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        const Icon(Icons.notifications_rounded, color: Colors.white),
        AppSpacing.w10,
        Expanded(
          child: Text(
            AppStrings.notificationsPanelTitle,
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            softWrap: false,
          ),
        ),
        if (unread > 0) AppSpacing.w4,
      ],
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
              Icons.notifications_none_rounded,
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
    final sessions = context.watch<SessionProvider>().sessions;

    final isUnread = notification.isUnread;
    final accent = isUnread
        ? AppStyles.primaryAccent(isDark)
        : AppStyles.textSecondary(isDark);
    final statusAccent =
        isUnread ? AppStyles.success(isDark) : AppStyles.textSecondary(isDark);
    final isChatMessage = notification.type == AppNotificationType.chatMessage;
    final unreadMessagesCount =
        int.tryParse(notification.data['message_count'] ?? '0') ?? 0;
    final statusLabel = isChatMessage && isUnread && unreadMessagesCount > 0
        ? '$unreadMessagesCount'
        : (isUnread
            ? AppStrings.notificationsStatusNew
            : AppStrings.notificationsStatusRead);
    final leadingIcon = _iconForType(notification.type);
    final inviter = _extractInviter(notification) ??
        _parseInviteInviterFromBody(notification.body);
    final isSessionInvite =
        notification.type == AppNotificationType.sessionInvite;
    final inviteDetails = _resolveInviteDetails(sessions, notification);
    final cardBackground = AppStyles.nestedTileFill(isDark);

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.mediumRadius,
      child: Container(
        padding: AppSpacing.medium,
        decoration: BoxDecoration(
          color: cardBackground,
          borderRadius: AppRadii.mediumRadius,
          border: Border.all(
            color: isUnread
                ? accent.withOpacity(isDark ? 0.36 : 0.44)
                : AppStyles.nestedTileBorderColor(isDark),
            width: 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: accent.withOpacity(isDark ? 0.18 : 0.12),
                borderRadius: AppRadii.smallRadius,
                border: Border.all(
                  color: accent.withOpacity(isUnread ? 0.38 : 0.24),
                  width: 1,
                ),
              ),
              child: Icon(
                leadingIcon,
                size: 18,
                color: accent,
              ),
            ),
            AppSpacing.w12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          isSessionInvite
                              ? AppStrings.notificationSessionInviteTitle
                              : notification.title,
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppStyles.text(isDark),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      AppSpacing.w8,
                      Container(
                        padding: AppSpacing.symmetricH10V6,
                        decoration: BoxDecoration(
                          color:
                              statusAccent.withOpacity(isUnread ? 0.16 : 0.1),
                          borderRadius: AppRadii.pillRadius,
                          border: Border.all(
                            color: statusAccent
                                .withOpacity(isUnread ? 0.42 : 0.24),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          statusLabel,
                          style: textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: statusAccent,
                            height: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                  AppSpacing.gap6,
                  if (isSessionInvite) ...[
                    RichText(
                      text: TextSpan(
                        style: textTheme.bodySmall?.copyWith(
                          color: AppStyles.textSecondary(isDark),
                          height: 1.25,
                        ),
                        children: [
                          TextSpan(
                            text:
                                '${inviter ?? AppStrings.notificationGenericPlayerName} ',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppStyles.text(isDark),
                              fontWeight: FontWeight.w800,
                              height: 1.25,
                            ),
                          ),
                          TextSpan(
                            text: AppStrings.notificationInviteActionText,
                          ),
                          TextSpan(
                            text: ' - ${inviteDetails.sessionName}',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppStyles.text(isDark),
                              fontWeight: FontWeight.w700,
                              height: 1.25,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    if (isChatMessage)
                      RichText(
                        text: _buildChatMessageBody(
                          textTheme,
                          isDark,
                          notification,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      )
                    else
                      RichText(
                        text: _buildBodyWithEmphasizedSender(
                          textTheme,
                          isDark,
                          notification.body,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    AppSpacing.gap6,
                  ],
                  AppSpacing.gap10,
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      dt,
                      textAlign: TextAlign.right,
                      style: textTheme.labelSmall?.copyWith(
                        color: AppStyles.textSecondary(isDark),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            AppSpacing.w8,
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppStyles.textSecondary(isDark).withOpacity(0.85),
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconForType(String type) {
    switch (type) {
      case AppNotificationType.friendRequest:
        return Icons.person_add_alt_1_rounded;
      case AppNotificationType.sessionInvite:
        return Icons.sports_esports_rounded;
      case AppNotificationType.chatMessage:
        return Icons.chat_bubble_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  String? _extractInviter(AppNotification n) {
    final inviter = n.data['inviter_name'] ??
        n.data['requester_name'] ??
        n.data['sender_name'] ??
        n.data['from'];
    if (inviter != null && inviter.trim().isNotEmpty) {
      return inviter.trim();
    }
    return null;
  }

  String? _extractDestination(AppNotification n) {
    final sessionName = n.data['session_name'] ?? n.data['session'];
    if (sessionName != null && sessionName.trim().isNotEmpty) {
      return sessionName.trim();
    }
    return null;
  }

  _InviteDetails _resolveInviteDetails(
      List<dynamic> sessions, AppNotification n) {
    final rawRel = (n.data['related_session_id'] ?? '').trim();
    final parsedSessionId = int.tryParse(rawRel);
    dynamic matched;
    if (parsedSessionId != null) {
      for (final s in sessions) {
        if (s.id == parsedSessionId) {
          matched = s;
          break;
        }
      }
    }

    final sessionName = (matched?.name as String?)?.trim();
    final bodyName = _extractDestination(n);
    final fromInviteBody = _parseInviteSessionNameFromBody(n.body);
    final resolvedName = (sessionName != null && sessionName.isNotEmpty)
        ? sessionName
        : (bodyName != null && bodyName.isNotEmpty)
            ? bodyName
            : (fromInviteBody != null && fromInviteBody.isNotEmpty)
                ? fromInviteBody
                : AppStrings.notificationUnknownSession;

    return _InviteDetails(
      sessionName: resolvedName,
    );
  }

  TextSpan _buildBodyWithEmphasizedSender(
    TextTheme textTheme,
    bool isDark,
    String body,
  ) {
    final baseStyle = textTheme.bodySmall?.copyWith(
      color: AppStyles.textSecondary(isDark),
      height: 1.25,
    );
    final sender = _extractInviter(notification);
    if (sender == null) {
      return TextSpan(text: body, style: baseStyle);
    }

    final start = body.toLowerCase().indexOf(sender.toLowerCase());
    if (start < 0) {
      return TextSpan(text: body, style: baseStyle);
    }

    final end = start + sender.length;
    return TextSpan(
      style: baseStyle,
      children: [
        if (start > 0) TextSpan(text: body.substring(0, start)),
        TextSpan(
          text: body.substring(start, end),
          style: baseStyle?.copyWith(
            color: AppStyles.text(isDark),
            fontWeight: FontWeight.w800,
          ),
        ),
        if (end < body.length) TextSpan(text: body.substring(end)),
      ],
    );
  }

  TextSpan _buildChatMessageBody(
    TextTheme textTheme,
    bool isDark,
    AppNotification n,
  ) {
    final baseStyle = textTheme.bodySmall?.copyWith(
      color: AppStyles.textSecondary(isDark),
      height: 1.25,
    );
    final sourceType = n.data['source_type'];
    if (sourceType != 'campaign') {
      final senderName = (n.data['sender_name'] ?? '').trim();
      if (senderName.isEmpty) return TextSpan(text: n.body, style: baseStyle);
      final body = AppStrings.notificationChatDmBody(senderName);
      return _buildBodyWithEmphasizedSender(textTheme, isDark, body);
    }

    final adventure = (n.data['session_name'] ?? '').trim();
    if (adventure.isEmpty ||
        adventure == AppStrings.notificationAdventureFallback) {
      return TextSpan(text: n.body, style: baseStyle);
    }
    return TextSpan(
      style: baseStyle,
      children: [
        TextSpan(text: '${AppStrings.notificationChatCampaignPrefix} '),
        TextSpan(
          text: adventure,
          style: baseStyle?.copyWith(
            color: AppStyles.text(isDark),
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _InviteDetails {
  const _InviteDetails({
    required this.sessionName,
  });

  final String sessionName;
}

/// Текст уведомления с бэкенда: `… пригласил вас в "Название"`
String? _parseInviteSessionNameFromBody(String body) {
  final m =
      RegExp(r'пригласил вас в\s*"([^"]+)"').firstMatch(body.trim());
  return m?.group(1)?.trim();
}

String? _parseInviteInviterFromBody(String body) {
  final m = RegExp(r'^(.+?)\s+пригласил вас в\s*"').firstMatch(body.trim());
  return m?.group(1)?.trim();
}
