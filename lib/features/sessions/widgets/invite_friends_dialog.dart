import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/utils/error_handler.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../providers/friend_provider.dart';
import '../../../providers/session_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../profile/widgets/avatar_widget.dart';

/// Диалог приглашения друзей в кампанию
/// 
/// Важно: приглашения доступны мастеру и после создания кампании
class InviteFriendsDialog extends StatefulWidget {
  final int sessionId;

  const InviteFriendsDialog({
    super.key,
    required this.sessionId,
  });

  @override
  State<InviteFriendsDialog> createState() => _InviteFriendsDialogState();
}

class _InviteFriendsDialogState extends State<InviteFriendsDialog> {
  final Set<int> _selected = {};
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await context.read<FriendProvider>().ensureFresh();
    });
  }

  Future<void> _sendInvites() async {
    if (_loading || _selected.isEmpty) return;
    setState(() => _loading = true);
    try {
      final provider = context.read<SessionProvider>();
      for (final friendId in _selected) {
        final ok = await provider.inviteFriend(
          sessionId: widget.sessionId,
          friendId: friendId,
        );
        if (!ok) {
          throw Exception(provider.error ?? AppStrings.errorOccurred);
        }
      }
      if (!mounted) return;
      AppMessenger.popRouteAndShow(
        context,
        message: AppStrings.requestSent,
        kind: AppToastKind.success,
      );
    } catch (e) {
      if (!mounted) return;
      context.showAppToast(
        ErrorHandler.message(e),
        kind: AppToastKind.error,
      );
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    final textTheme = Theme.of(context).textTheme;
    final friendProvider = context.watch<FriendProvider>();
    final friends = friendProvider.friends;

    return AppDialog(
      title: AppStrings.inviteFriends,
      subtitle: friends.isEmpty
          ? AppStrings.noFriendsToInvite
          : AppStrings.selectFriendsToInvite,
      icon: Icons.person_add,
      isDark: isDark,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (friends.isEmpty)
            AppSurface(
              isDark: isDark,
              variant: AppSurfaceVariant.card,
              padding: AppSpacing.large,
              child: Column(
                children: [
                  Icon(
                    Icons.people_outline,
                    size: 40,
                    color: AppStyles.textSecondary(isDark),
                  ),
                  AppSpacing.gap12,
                  Text(
                    AppStrings.noFriendsToInvite,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppStyles.text(isDark),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  AppSpacing.gap8,
                  Text(
                    AppStrings.addFriendsToInvite,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppStyles.textSecondary(isDark),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 360),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: friends.length,
                itemBuilder: (context, index) {
                  final friend = friends[index];
                  final friendId = int.tryParse(friend.id) ?? 0;
                  final selected = _selected.contains(friendId);
                  return Padding(
                    padding:
                        index == friends.length - 1 ? EdgeInsets.zero : AppSpacing.padBottom10,
                    child: InkWell(
                      onTap: _loading
                          ? null
                          : () {
                              setState(() {
                                if (selected) {
                                  _selected.remove(friendId);
                                } else {
                                  _selected.add(friendId);
                                }
                              });
                            },
                      borderRadius: AppRadii.mediumRadius,
                      child: Container(
                        padding: AppSpacing.dropdownFieldContent,
                        decoration: BoxDecoration(
                          color: selected
                              ? AppStyles.primaryAccent(isDark)
                                  .withOpacity(isDark ? 0.14 : 0.08)
                              : AppStyles.card(isDark),
                          borderRadius: AppRadii.mediumRadius,
                          border: Border.all(
                            color: selected
                                ? AppStyles.primaryAccent(isDark).withOpacity(0.35)
                                : AppStyles.textSecondary(isDark).withOpacity(0.18),
                            width: selected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            AvatarWidget(
                              avatarUrl: friend.avatarUrl,
                              username: friend.username,
                              radius: 18,
                              isMaster: friend.showsMasterRingOnFriendList,
                              isDark: isDark,
                            ),
                            AppSpacing.w12,
                            Expanded(
                              child: Text(
                                friend.username,
                                style: textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppStyles.text(isDark),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            AppSpacing.w12,
                            Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: selected
                                    ? AppStyles.primaryAccent(isDark)
                                    : Colors.transparent,
                                border: Border.all(
                                  color: selected
                                      ? AppStyles.primaryAccent(isDark)
                                      : AppStyles.textSecondary(isDark),
                                  width: 2,
                                ),
                              ),
                              child: selected
                                  ? const Icon(
                                      Icons.check,
                                      size: 14,
                                      color: AppStyles.white,
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
      actions: [
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: AppStrings.cancel,
                onPressed: _loading ? null : () => Navigator.pop(context),
                type: AppButtonType.secondaryOutlined,
                size: AppButtonSize.compact,
              ),
            ),
            AppSpacing.w12,
            Expanded(
              child: AppButton(
                label: AppStrings.send,
                onPressed: _loading || _selected.isEmpty ? null : _sendInvites,
                isLoading: _loading,
                size: AppButtonSize.compact,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

