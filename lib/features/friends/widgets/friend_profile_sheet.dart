import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:provider/provider.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../core/widgets/expandable_section.dart';
import '../../../domain/models/chat/conversation_ref.dart';
import '../../../domain/models/friend/friend_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/chat_inbox_provider.dart';
import '../../../providers/friend_provider.dart';
import '../../chat/screens/chat_screen.dart';
import '../../profile/widgets/user_profile_details.dart';
import '../../profile/widgets/user_profile_header.dart';
import '../../profile/widgets/profile_stats_row.dart';
import 'friend_presence_caption.dart';
import 'remove_friend_button.dart';

/// Строка под ником: точка + полный текст статуса (время последнего визита и т.д.)
class _FriendPresenceStrip extends StatelessWidget {
  final Friend friend;
  final bool isDark;

  const _FriendPresenceStrip({
    required this.friend,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final presence = friend.presence;
    final statusColor = switch (presence) {
      FriendPresence.online => AppStyles.success(isDark),
      FriendPresence.away => AppStyles.warning(isDark),
      FriendPresence.offline => AppStyles.textSecondary(isDark),
    };
    final statusText = friendPresenceCaption(friend);

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 4,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: statusColor,
            shape: BoxShape.circle,
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: Text(
            statusText,
            style: textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: statusColor,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            softWrap: true,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

/// Модальный лист профиля друга (оформление как карточка профиля)
class FriendProfileSheet extends StatefulWidget {
  final Friend friend;
  final bool isDark;

  const FriendProfileSheet({
    super.key,
    required this.friend,
    required this.isDark,
  });

  @override
  State<FriendProfileSheet> createState() => _FriendProfileSheetState();
}

class _FriendProfileSheetState extends State<FriendProfileSheet> {
  bool _detailsExpanded = false;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isDark = widget.isDark;
    final borderColor = isDark ? Colors.grey.shade700 : Colors.grey.shade300;
    final auth = context.watch<AuthProvider>();
    final friendProvider = context.watch<FriendProvider>();
    Friend? latestFriend;
    for (final item in friendProvider.friends) {
      if (item.id == widget.friend.id) {
        latestFriend = item;
        break;
      }
    }
    final friend = latestFriend ?? widget.friend;
    final me = auth.user;
    final resolvedUserId =
        me != null ? _extractFriendUserId(me.id, friend.id) : null;
    final inbox = context.read<ChatInboxProvider>();

    final maskGameRoles = friend.shouldMaskGameRolesForFriendUi;
    final isMaster =
        !maskGameRoles && friend.role == AppStrings.master;

    final hasExpandableContent =
        (friend.realName != null && friend.realName!.trim().isNotEmpty) ||
            friend.age != null ||
            friend.createdAt != null;

    final stats = <UserProfileStat>[
      if (friend.mutualFriendsCount != null)
        UserProfileStat(
          label: AppStrings.mutualFriends,
          value: friend.mutualFriendsCount!,
        ),
      if (friend.charactersCount != null)
        UserProfileStat(
          label: AppStrings.characters,
          value: friend.charactersCount!,
        ),
    ];

    final maxH = MediaQuery.sizeOf(context).height * 0.92;

    return Material(
      color: Colors.transparent,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxH),
          child: ClipRRect(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppRadii.large),
            ),
            child: ColoredBox(
              color: AppStyles.background(isDark),
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  padding: AppSpacing.screen,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          margin: AppSpacing.sheetHandleMarginTop,
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: borderColor,
                            borderRadius:
                                const BorderRadius.all(Radius.circular(2)),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sheetHandleToContentGap),
                      AppSurface(
                        isDark: isDark,
                        variant: AppSurfaceVariant.card,
                        padding: AppSpacing.large,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            UserProfileHeader(
                              isDark: isDark,
                              username: friend.username,
                              userId: resolvedUserId,
                              isMaster: isMaster,
                              avatarUrl: friend.avatarUrl,
                              isUploadingAvatar: false,
                              allowAvatarEdit: false,
                              onAvatarTap: () {},
                              allowEdit: false,
                              onEditTap: () {},
                              roles: maskGameRoles ? const <String>[] : friend.roles,
                              role: maskGameRoles ? null : friend.role,
                              experience: friend.experience,
                              showPendingRolePlaceholder: maskGameRoles,
                              stats: stats,
                              betweenUsernameAndRoles: _FriendPresenceStrip(
                                friend: friend,
                                isDark: isDark,
                              ),
                            ),
                            if (hasExpandableContent) ...[
                              AppSpacing.gap18,
                              ExpandableSection(
                                isExpanded: _detailsExpanded,
                                onToggle: () => setState(
                                  () => _detailsExpanded = !_detailsExpanded,
                                ),
                                title: Text(
                                  AppStrings.details,
                                  style: textTheme.titleSmall?.copyWith(
                                    color: AppStyles.text(isDark),
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                child: UserProfileDetails(
                                  isDark: isDark,
                                  realName: friend.realName,
                                  age: friend.age,
                                  createdAt: friend.createdAt,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      AppSpacing.gap16,
                      if (me != null && resolvedUserId != null)
                        StreamBuilder<void>(
                          stream: inbox.updates,
                          builder: (_, __) {
                            final unread =
                                inbox.unreadForFriend(resolvedUserId);
                            final unreadSuffix = unread > 0 ? ' ($unread)' : '';
                            return AppButton(
                              label:
                                  '${AppStrings.friendProfileSendMessage}$unreadSuffix',
                              icon: Icons.chat_bubble_outline,
                              isFullWidth: true,
                              type: AppButtonType.positive,
                              onPressed: () {
                                final myUid = FirebaseAuth.instance.currentUser?.uid;
                                final peerUid = friend.firebaseUid?.trim();
                                if (myUid == null ||
                                    myUid.isEmpty ||
                                    peerUid == null ||
                                    peerUid.isEmpty) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Чат временно недоступен. Обновите список друзей.',
                                        ),
                                      ),
                                    );
                                  }
                                  return;
                                }
                                final conversation = ConversationRef.dmByFirebaseUids(
                                  uidA: myUid,
                                  uidB: peerUid,
                                );
                                Navigator.pop(context);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ChatScreen(
                                      conversation: conversation,
                                      memberUserIds: [me.id, resolvedUserId],
                                      title: friend.username,
                                      dmPeerUserId: resolvedUserId,
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      AppSpacing.gap8,
                      RemoveFriendButton(
                        friendId: widget.friend.id,
                        isDark: isDark,
                      ),
                      AppSpacing.gap12,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

int? _extractFriendUserId(int myId, String friendId) {
  final raw = friendId.trim();
  final direct = int.tryParse(raw);
  if (direct != null) return direct;

  final parts =
      raw.split('_').map((p) => int.tryParse(p)).whereType<int>().toList();
  if (parts.isEmpty) return null;
  if (parts.length == 1) return parts.first;
  if (parts[0] == myId && parts.length >= 2) return parts[1];
  if (parts.length >= 2 && parts[1] == myId) return parts[0];
  return parts.last;
}
