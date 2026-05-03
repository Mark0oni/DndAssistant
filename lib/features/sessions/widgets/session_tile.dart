import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../providers/session_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/friend_provider.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/utils/error_handler.dart';
import '../../../core/widgets/fantasy_decorations.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_surface.dart';
import 'session_tile_header_count_badge.dart';
import '../../../core/widgets/app_tile.dart';
import '../../profile/widgets/avatar_widget.dart';
import '../../profile/widgets/presence_dot_badge.dart';
import '../../../domain/models/session/session_model.dart';
import '../../../domain/models/session/session_participant_model.dart';
import '../../../domain/models/friend/friend_model.dart';
import '../../friends/widgets/friend_profile_sheet.dart';
import '../../friends/widgets/peer_profile_sheet.dart';
import '../screens/lobby_screen.dart';

/// Виджет для отображения одной сессии в списке
class SessionTile extends StatelessWidget {
  final Session session;
  final bool isDark;
  final bool isAvailable;

  const SessionTile({
    super.key,
    required this.session,
    required this.isDark,
    this.isAvailable = false,
  });

  bool _isMasterOfSession(BuildContext context) {
    final userId = context.read<AuthProvider>().userId;
    return userId != null && session.masterId == userId;
  }

  Future<void> _handleDelete(BuildContext context) async {
    final confirmed = await AppConfirmDialog.show(
      context,
      title: AppStrings.deleteSessionConfirmTitle
          .replaceAll('{name}', session.name),
      isDark: isDark,
    );

    if (confirmed == true && context.mounted) {
      final provider = context.read<SessionProvider>();
      final ok = await provider.deleteSession(session.id);
      if (!context.mounted) return;
      if (ok) {
        context.showAppToast(
          AppStrings.sessionDeleted,
          kind: AppToastKind.success,
        );
        return;
      }
      context.showAppToast(
        provider.error ?? AppStrings.errorOccurred,
        kind: AppToastKind.error,
      );
    }
  }

  Future<void> _handleLeave(BuildContext context) async {
    if (!context.mounted) return;
    await context.read<SessionProvider>().leaveSession(session.id);
    if (context.mounted) {
      context.showAppToast(
        AppStrings.sessionLeft,
        kind: AppToastKind.success,
      );
    }
  }

  Future<void> _handleJoin(BuildContext context) async {
    if (!context.mounted) return;
    if (session.isActive) {
      context.showAppToast(
        AppStrings.sessionJoinBlockedActive,
        kind: AppToastKind.error,
      );
      return;
    }
    final provider = context.read<SessionProvider>();
    final isInvitePending = session.inviteStatus == 'pending';
    final ok = isInvitePending
        ? await provider.acceptInvite(session.id)
        : await provider.joinSessionById(session.id);
    if (!context.mounted) return;
    if (ok) {
      context.showAppToast(
        AppStrings.sessionJoinedSuccess,
        kind: AppToastKind.success,
      );
      await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (ctx) => LobbyScreen(session: session),
        ),
      );
    } else {
      context.showAppToast(
        provider.error ?? AppStrings.sessionJoinFailed,
        kind: AppToastKind.error,
      );
    }
  }

  Future<void> _handleDeclineInvite(BuildContext context) async {
    if (!context.mounted) return;
    final ok = await context.read<SessionProvider>().declineInvite(session.id);
    if (!context.mounted) return;
    if (ok) {
      context.showAppToast(
        AppStrings.inviteDeclinedSuccess,
        kind: AppToastKind.success,
      );
      return;
    }
    context.showAppToast(
      context.read<SessionProvider>().error ?? AppStrings.error,
      kind: AppToastKind.error,
    );
  }

  Future<void> _copyInviteCode(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: session.inviteCode ?? ''));
    if (context.mounted) {
      context.showAppToast(
        AppStrings.invitationCodeCopied,
        kind: AppToastKind.success,
      );
    }
  }

  Future<void> _openLobby(BuildContext context) async {
    if (!context.mounted) return;
    final userId = context.read<AuthProvider>().userId;
    if (userId == null) return;

    if (userId == session.masterId) {
      await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (ctx) => LobbyScreen(session: session),
        ),
      );
      return;
    }

    final provider = context.read<SessionProvider>();
    List<SessionParticipant> participants;
    try {
      participants = await provider.getSessionParticipants(session.id);
    } catch (e) {
      if (context.mounted) {
        context.showAppToast(
          ErrorHandler.message(e),
          kind: AppToastKind.error,
        );
      }
      return;
    }

    if (!context.mounted) return;

    final inside = participants.any((p) => p.userId == userId);
    if (inside) {
      await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (ctx) => LobbyScreen(session: session),
        ),
      );
      return;
    }

    if (session.isActive) {
      context.showAppToast(
        AppStrings.sessionJoinBlockedActive,
        kind: AppToastKind.error,
      );
      return;
    }

    final isInvitePending = session.inviteStatus == 'pending';
    final ok = isInvitePending
        ? await provider.acceptInvite(session.id)
        : await provider.joinSessionById(session.id);
    if (!context.mounted) return;
    if (ok) {
      context.showAppToast(
        AppStrings.sessionJoinedSuccess,
        kind: AppToastKind.success,
      );
      await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (ctx) => LobbyScreen(session: session),
        ),
      );
      return;
    }
    context.showAppToast(
      provider.error ?? AppStrings.sessionJoinFailed,
      kind: AppToastKind.error,
    );
  }

  int? _extractPeerUserId(int myId, String rawId) {
    final direct = int.tryParse(rawId.trim());
    if (direct != null) return direct;
    final parts = rawId
        .split('_')
        .map((p) => int.tryParse(p))
        .whereType<int>()
        .toList(growable: false);
    if (parts.isEmpty) return null;
    if (parts.length == 1) return parts.first;
    if (parts[0] == myId && parts.length >= 2) return parts[1];
    if (parts.length >= 2 && parts[1] == myId) return parts[0];
    return parts.last;
  }

  void _showMasterProfileSheet(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final myId = auth.userId;
    final provider = context.read<FriendProvider>();
    final masterId = session.masterId;
    final isDarkNow = isDark;

    // Ищем мастера в друзьях по userId, извлечённому из friend.id
    Friend? friend;
    if (myId != null) {
      for (final f in provider.friends) {
        final peerId = _extractPeerUserId(myId, f.id);
        if (peerId != null && peerId == masterId) {
          friend = f;
          break;
        }
      }
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppStyles.transparent,
      showDragHandle: false,
      builder: (_) {
        if (friend != null) {
          return FriendProfileSheet(friend: friend, isDark: isDarkNow);
        }
        return PeerProfileSheet(
          isDark: isDarkNow,
          userId: masterId,
          username: (session.masterName?.trim().isNotEmpty == true)
              ? session.masterName!.trim()
              : AppStrings.masterBadge,
          avatarUrl: session.masterAvatarUrl,
          firebaseUid: session.masterFirebaseUid,
          isMaster: true,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final playerSlotCount = session.playerCount ?? session.participantsCount ?? 0;
    final playersCompact = AppStrings.sessionTilePlayersCountCompact
        .replaceAll('{current}', '$playerSlotCount')
        .replaceAll('{max}', '${session.maxPlayers}');
    final isMaster = _isMasterOfSession(context);
    final isInvitePending = session.inviteStatus == 'pending';
    final statusIconColor =
        session.isActive ? AppStyles.success(isDark) : AppStyles.textSecondary(isDark);
    final visibilityIconColor = session.allowJoinByCode
        ? AppStyles.sessionListingPublicAccent(isDark)
        : AppStyles.textSecondary(isDark);
    final statusText =
        session.isActive ? AppStrings.sessionStatusRunning : AppStrings.sessionStatusScheduled;
    final authorName = session.masterName?.trim().isNotEmpty == true
        ? session.masterName!.trim()
        : AppStrings.masterBadge;
    final campaignAccent = AppStyles.campaignAccent(isDark);
    final descTrimmed = session.description?.trim() ?? '';
    final hasDescription = descTrimmed.isNotEmpty;

    return AppSurface(
      isDark: isDark,
      variant: AppSurfaceVariant.card,
      padding: AppSpacing.large,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Tooltip(
                    message: session.allowJoinByCode
                        ? AppStrings.public
                        : AppStrings.private,
                    child: _SessionTileHeaderIcon(
                      isDark: isDark,
                      icon: session.allowJoinByCode
                          ? Icons.public_rounded
                          : Icons.lock_outline_rounded,
                      color: visibilityIconColor,
                    ),
                  ),
                  AppSpacing.w8,
                  Tooltip(
                    message: statusText,
                    child: _SessionTileHeaderIcon(
                      isDark: isDark,
                      icon: session.isActive
                          ? Icons.play_circle_filled_rounded
                          : Icons.schedule_rounded,
                      color: statusIconColor,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Flexible(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: SessionTileHeaderCountBadge(
                    isDark: isDark,
                    text: playersCompact,
                  ),
                ),
              ),
            ],
          ),
          AppSpacing.gap12,
          FantasyHeader(
            title: session.name,
            isDark: isDark,
            compactTile: true,
            trailing: isMaster && session.inviteCode != null
                ? FantasyIconButton(
                    icon: Icons.vpn_key_rounded,
                    onPressed: () => _copyInviteCode(context),
                    tooltip: AppStrings.inviteCodeTooltip,
                    isDark: isDark,
                    iconSize: 20,
                    width: 42,
                    height: 42,
                  )
                : null,
          ),
          if (hasDescription) ...[
            AppSpacing.gap12,
            SizedBox(
              width: double.infinity,
              child: ClipRRect(
                borderRadius: AppRadii.mediumRadius,
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        width: 4,
                        color:
                            campaignAccent.withValues(alpha: isDark ? 0.85 : 0.75),
                      ),
                      Expanded(
                        child: ColoredBox(
                          color: AppStyles.nestedTileFill(
                            isDark,
                            accent: campaignAccent,
                          ),
                          child: Padding(
                            padding: AppSpacing.symmetricH14V12,
                            child: Text(
                              descTrimmed,
                              style: AppStyles.bodySmall(isDark).copyWith(
                                height: 1.45,
                                color: AppStyles.textSecondary(isDark),
                              ),
                              maxLines: 8,
                              overflow: TextOverflow.ellipsis,
                              softWrap: true,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            AppSpacing.gap8,
          ],
          if (!isMaster) ...[
            AppSpacing.gap16,
            Row(
              children: [
                Icon(
                  Icons.workspace_premium_rounded,
                  size: 18,
                  color: campaignAccent.withValues(alpha: 0.9),
                ),
                AppSpacing.w8,
                Expanded(
                  child: Text(
                    AppStrings.sessionTileCampaignAuthorLabel,
                    style: AppStyles.captionBold(isDark).copyWith(
                      color: AppStyles.textSecondary(isDark),
                      letterSpacing: 0.35,
                    ),
                  ),
                ),
              ],
            ),
            AppSpacing.gap8,
            AppTile(
              isDark: isDark,
              padding: AppSpacing.dropdownFieldContent,
              onTap: () => _showMasterProfileSheet(context),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      AvatarWidget(
                        avatarUrl: session.masterAvatarUrl,
                        username: authorName,
                        radius: 20,
                        isMaster: true,
                        isDark: isDark,
                      ),
                      Positioned(
                        right: -1,
                        bottom: -1,
                        child: PresenceDotBadge(
                          presenceColor: AppStyles.textSecondary(isDark),
                          tooltip: AppStrings.masterBadge,
                          outerDiameter: PresenceDotBadge.small,
                        ),
                      ),
                    ],
                  ),
                  AppSpacing.w12,
                  Expanded(
                    child: Text(
                      authorName,
                      style:
                          Theme.of(context).textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: AppStyles.text(isDark),
                              ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: AppStyles.textSecondary(isDark),
                    size: 20,
                  ),
                ],
              ),
            ),
          ],
          AppSpacing.gap10,
          SizedBox(
            width: double.infinity,
            child: isInvitePending
                ? Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: AppStrings.decline,
                          icon: Icons.close,
                          onPressed: () => _handleDeclineInvite(context),
                          isFullWidth: true,
                          type: AppButtonType.destructiveOutlined,
                          size: AppButtonSize.compact,
                        ),
                      ),
                      AppSpacing.w10,
                      Expanded(
                        child: AppButton(
                          label: AppStrings.accept,
                          icon: Icons.check,
                          onPressed: () => _handleJoin(context),
                          isFullWidth: true,
                          type: AppButtonType.positiveOutlined,
                          size: AppButtonSize.compact,
                        ),
                      ),
                    ],
                  )
                : isAvailable
                    ? AppButton(
                        label: session.isActive
                            ? AppStrings.sessionJoinButtonRunning
                            : AppStrings.join,
                        icon: Icons.login,
                        onPressed:
                            session.isActive ? null : () => _handleJoin(context),
                        isFullWidth: true,
                        type: AppButtonType.positiveOutlined,
                        size: AppButtonSize.compact,
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              label:
                                  isMaster ? AppStrings.delete : AppStrings.leaveSession,
                              icon: isMaster
                                  ? Icons.delete_outline
                                  : Icons.exit_to_app_outlined,
                              onPressed: isMaster
                                  ? () => _handleDelete(context)
                                  : () => _handleLeave(context),
                              isFullWidth: true,
                              type: isMaster
                                  ? AppButtonType.destructiveOutlined
                                  : AppButtonType.destructiveOutlined,
                              size: AppButtonSize.compact,
                            ),
                          ),
                          AppSpacing.w10,
                          Expanded(
                            child: AppButton(
                              label: AppStrings.openLobbyButton,
                              icon: Icons.groups_2_outlined,
                              onPressed: () => _openLobby(context),
                              isFullWidth: true,
                              type: AppButtonType.positiveOutlined,
                              size: AppButtonSize.compact,
                            ),
                          ),
                        ],
                      ),
          ),
        ],
      ),
    );
  }
}

/// Компактная иконка в шапке карточки кампании (только символ + подсказка)
class _SessionTileHeaderIcon extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final Color color;

  const _SessionTileHeaderIcon({
    required this.isDark,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 40,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color.withValues(alpha: isDark ? 0.2 : 0.12),
          borderRadius: AppRadii.smallRadius,
          border: Border.all(
            color: color.withValues(alpha: 0.42),
            width: 1,
          ),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
    );
  }
}
