import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/app_tile.dart';
import '../../../domain/models/friend/friend_model.dart';
import '../../../domain/models/friend/friend_request_status_model.dart';
import '../../../providers/friend_provider.dart';
import '../../friends/widgets/friend_presence_caption.dart'
    show friendPresenceShortCaption;
import '../../profile/widgets/avatar_widget.dart';
import '../../profile/widgets/presence_dot_badge.dart';

/// Заявка в друзья: как [FriendTile] — аватар со значком активности, ник, кнопки действий
class RequestTile extends StatelessWidget {
  final Friend request;
  final bool isDark;
  final bool isIncoming;

  const RequestTile({
    super.key,
    required this.request,
    required this.isDark,
    required this.isIncoming,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final presence = request.presence;
    final presenceColor = switch (presence) {
      FriendPresence.online => AppStyles.success(isDark),
      FriendPresence.away => AppStyles.warning(isDark),
      FriendPresence.offline => AppStyles.textSecondary(isDark),
    };
    final presenceTooltip = friendPresenceShortCaption(request);

    final canInteractIncoming =
        request.status == FriendRequestStatus.pending && isIncoming;
    final canCancelOutgoing =
        request.status == FriendRequestStatus.pending && !isIncoming;

    return Padding(
      padding: AppSpacing.padBottom12,
      child: AppTile(
        isDark: isDark,
        onTap: () {},
        padding: AppSpacing.dropdownFieldContent,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AvatarWidget(
                  avatarUrl: request.avatarUrl,
                  username: request.username,
                  radius: 20,
                  isMaster: request.role == AppStrings.master,
                  isDark: isDark,
                ),
                Positioned(
                  right: -1,
                  bottom: -1,
                  child: PresenceDotBadge(
                    presenceColor: presenceColor,
                    tooltip: presenceTooltip,
                    outerDiameter: PresenceDotBadge.small,
                  ),
                ),
              ],
            ),
            AppSpacing.w12,
            Expanded(
              child: Text(
                request.username,
                style: textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppStyles.text(isDark),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (canInteractIncoming) ...[
              AppSpacing.w8,
              AppIconButton(
                icon: Icons.check_rounded,
                isDark: isDark,
                size: AppIconButtonSize.s40,
                variant: AppIconButtonVariant.positive,
                tooltip: AppStrings.accept,
                onPressed: () async {
                  final provider = context.read<FriendProvider>();
                  await provider.acceptRequest(request.id);
                  if (context.mounted) {
                    context.showAppToast(
                      AppStrings.friendRequestAccepted,
                      kind: AppToastKind.success,
                    );
                  }
                },
              ),
              AppSpacing.w6,
              AppIconButton(
                icon: Icons.close_rounded,
                isDark: isDark,
                size: AppIconButtonSize.s40,
                variant: AppIconButtonVariant.destructive,
                tooltip: AppStrings.decline,
                onPressed: () async {
                  final provider = context.read<FriendProvider>();
                  await provider.declineRequest(request.id);
                  if (context.mounted) {
                    context.showAppToast(
                      AppStrings.friendRequestRejected,
                      kind: AppToastKind.warning,
                    );
                  }
                },
              ),
            ],
            if (canCancelOutgoing) ...[
              AppSpacing.w8,
              AppIconButton(
                icon: Icons.close_rounded,
                isDark: isDark,
                size: AppIconButtonSize.s40,
                variant: AppIconButtonVariant.destructive,
                tooltip: AppStrings.cancel,
                onPressed: () async {
                  final provider = context.read<FriendProvider>();
                  await provider.cancelRequest(request.id);
                  if (context.mounted) {
                    context.showAppToast(
                      AppStrings.friendRequestCancelled,
                      kind: AppToastKind.info,
                    );
                  }
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
