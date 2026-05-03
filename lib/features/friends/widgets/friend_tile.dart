import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../domain/models/friend/friend_model.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/app_tile.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/chat_inbox_provider.dart';
import '../../profile/widgets/avatar_widget.dart';
import '../../profile/widgets/presence_dot_badge.dart';
import 'friend_presence_caption.dart' show friendPresenceShortCaption;
import 'friend_profile_sheet.dart';

/// Виджет элемента списка друзей
class FriendTile extends StatelessWidget {
  final Friend friend;
  final bool isDark;

  /// Замена действия при тапе (например выбор получателя без открытия профиля)
  final VoidCallback? onTapOverride;

  /// Правый блок вместо шеврона (чек для приглашения в кампанию и т.п.)
  final Widget? trailingAccessory;

  /// Скрывает бейдж непрочитанных DM в специальных режимах (приглашения и т.д.)
  final bool hideInboxUnreadBadge;

  const FriendTile({
    super.key,
    required this.friend,
    required this.isDark,
    this.onTapOverride,
    this.trailingAccessory,
    this.hideInboxUnreadBadge = false,
  });

  void _showFriendProfile(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final currentIsDark = themeProvider.isDark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppStyles.transparent,
      // Иначе дублируется с полоской-«ручкой» внутри [FriendProfileSheet]
      // (в теме задано BottomSheetThemeData.showDragHandle: true)
      showDragHandle: false,
      builder: (context) => FriendProfileSheet(
        friend: friend,
        isDark: currentIsDark,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final presence = friend.presence;
    final statusColor = switch (presence) {
      FriendPresence.online => AppStyles.success(isDark),
      FriendPresence.away => AppStyles.warning(isDark),
      FriendPresence.offline => AppStyles.textSecondary(isDark),
    };
    final listTooltip = friendPresenceShortCaption(friend);
    final auth = context.watch<AuthProvider>();
    final myId = auth.userId;
    final peerId = myId != null ? _extractFriendUserId(myId, friend.id) : null;
    final inbox = context.read<ChatInboxProvider>();

    return Padding(
      padding: AppSpacing.padBottom12,
      child: AppTile(
        isDark: isDark,
        onTap: onTapOverride ?? () => _showFriendProfile(context),
        padding: AppSpacing.dropdownFieldContent,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AvatarWidget(
                  avatarUrl: friend.avatarUrl,
                  username: friend.username,
                  radius: 20,
                  isMaster: friend.showsMasterRingOnFriendList,
                  isDark: isDark,
                ),
                Positioned(
                  right: -1,
                  bottom: -1,
                  child: PresenceDotBadge(
                    presenceColor: statusColor,
                    tooltip: listTooltip,
                    outerDiameter: PresenceDotBadge.small,
                  ),
                ),
              ],
            ),
            AppSpacing.w12,
            Expanded(
              child: Text(
                friend.username,
                style: textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppStyles.text(isDark),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (peerId != null && !hideInboxUnreadBadge)
              StreamBuilder<void>(
                stream: inbox.updates,
                builder: (_, __) {
                  final unread = inbox.unreadForFriend(peerId);
                  if (unread <= 0) return const SizedBox.shrink();
                  return Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: AppSpacing.pillBadgeTight,
                    decoration: BoxDecoration(
                      color: AppStyles.primaryAccent(isDark),
                      borderRadius: AppRadii.pillRadius,
                    ),
                    child: Text(
                      unread > 99 ? '99+' : '$unread',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppStyles.white,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                  );
                },
              ),
            if (trailingAccessory != null)
              trailingAccessory!
            else
              Icon(
                Icons.chevron_right,
                color: AppStyles.textSecondary(isDark),
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}

int? _extractFriendUserId(int myId, String friendId) {
  final raw = friendId.trim();
  final direct = int.tryParse(raw);
  if (direct != null) return direct;
  final parts = raw
      .split('_')
      .map((p) => int.tryParse(p))
      .whereType<int>()
      .toList();
  if (parts.isEmpty) return null;
  if (parts.length == 1) return parts.first;
  if (parts[0] == myId && parts.length >= 2) return parts[1];
  if (parts.length >= 2 && parts[1] == myId) return parts[0];
  return parts.last;
}
