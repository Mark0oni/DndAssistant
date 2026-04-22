import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../providers/session_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/fantasy_decorations.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../domain/models/session/session_model.dart';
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
      await context.read<SessionProvider>().deleteSession(session.id);
      if (context.mounted) {
        AppSnackBar.showSuccess(context, AppStrings.sessionDeleted);
      }
    }
  }

  Future<void> _handleLeave(BuildContext context) async {
    final confirmed = await AppConfirmDialog.show(
      context,
      title: AppStrings.leaveSessionConfirmTitle
          .replaceAll('{name}', session.name),
      confirmText: AppStrings.leaveSession,
      isDark: isDark,
    );

    if (confirmed == true && context.mounted) {
      await context.read<SessionProvider>().leaveSession(session.id);
      if (context.mounted) {
        AppSnackBar.showSuccess(context, AppStrings.sessionLeft);
      }
    }
  }

  Future<void> _handleJoin(BuildContext context) async {
    final confirmed = await AppConfirmDialog.show(
      context,
      title: AppStrings.joinSessionConfirmTitle
          .replaceAll('{name}', session.name),
      confirmText: AppStrings.join,
      isDark: isDark,
      confirmTone: AppConfirmTone.positive,
    );

    if (confirmed == true && context.mounted) {
      final ok =
          await context.read<SessionProvider>().joinSessionById(session.id);
      if (!context.mounted) return;
      if (ok) {
        AppSnackBar.showSuccess(context, AppStrings.sessionJoinedSuccess);
        final changed = await Navigator.of(context).push<bool>(
          MaterialPageRoute(
            builder: (ctx) => LobbyScreen(session: session),
          ),
        );
        if (!context.mounted) return;
        if (changed == true) {
          await context.read<SessionProvider>().loadSessions(force: true);
          if (!context.mounted) return;
          await context.read<SessionProvider>().loadAvailableSessions(force: true);
        } else {
          await context.read<SessionProvider>().ensureFresh();
        }
      } else {
        AppSnackBar.showError(
          context,
          context.read<SessionProvider>().error ?? AppStrings.sessionJoinFailed,
        );
      }
    }
  }

  Future<void> _copyInviteCode(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: session.inviteCode ?? ''));
    if (context.mounted) {
      AppSnackBar.showSuccess(context, AppStrings.invitationCodeCopied);
    }
  }

  @override
  Widget build(BuildContext context) {
    final participantCount = session.participantsCount ?? 0;
    final isMaster = _isMasterOfSession(context);

    return AppSurface(
      isDark: isDark,
      variant: AppSurfaceVariant.card,
      padding: AppStyles.paddingLarge,
      onTap: () {
        if (isAvailable) {
          _handleJoin(context);
          return;
        }
      Navigator.of(context).push<bool>(
          MaterialPageRoute(
            builder: (ctx) => LobbyScreen(session: session),
          ),
      ).then((changed) {
        if (!context.mounted) return;
        if (changed == true) {
          context.read<SessionProvider>().loadSessions(force: true);
          context.read<SessionProvider>().loadAvailableSessions(force: true);
        } else {
          context.read<SessionProvider>().ensureFresh();
        }
      });
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
                Container(
                  margin: AppSpacing.padBottom16,
                  decoration: BoxDecoration(
                    color: AppStyles.sectionLeadIconBackground(isDark),
                    borderRadius: AppStyles.borderRadiusMediumValue,
                    border: Border.all(
                      color: AppStyles.sectionLeadIconBorder(isDark),
                      width: 1.5,
                    ),
                    
                  ),
                  child: Padding(
                    padding: AppStyles.paddingMedium,
                    child: Row(
                      children: [
                        CustomPaint(
                          size: const Size(16, 32),
                          painter: OrnamentPainter(
                            color: AppStyles.sectionLeadIconTint(isDark)
                                .withOpacity(0.55),
                          ),
                        ),
                        AppStyles.spacingWidthLarge,
                        Expanded(
                          child: Text(
                            session.name,
                            style: AppStyles.titleLargeBold(isDark).copyWith(
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        AppStyles.spacingWidthLarge,
                        if (isMaster && session.inviteCode != null)
                          FantasyIconButton(
                            icon: Icons.vpn_key,
                            onPressed: () => _copyInviteCode(context),
                            tooltip: AppStrings.inviteCodeTooltip,
                            isDark: isDark,
                            iconSize: 18,
                            width: 36,
                            height: 36,
                          ),
                        if (isMaster && session.inviteCode != null)
                          AppStyles.spacingWidthLarge,
                        CustomPaint(
                          size: const Size(16, 32),
                          painter: OrnamentPainter(
                            color: AppStyles.sectionLeadIconTint(isDark)
                                .withOpacity(0.55),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (session.description != null &&
                    session.description!.isNotEmpty) ...[
                  SizedBox(
                    width: double.infinity,
                    child: Container(
                      padding: AppStyles.paddingSmall,
                      margin: AppSpacing.padBottom16,
                      decoration: BoxDecoration(
                        color: AppStyles.textSecondary(isDark).withOpacity(0.1),
                        borderRadius: AppStyles.borderRadiusSmallValue,
                        border: Border.all(
                          color:
                              AppStyles.textSecondary(isDark).withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        session.description!,
                        style: AppStyles.bodySmall(isDark),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
                Row(
                  children: [
                    Container(
                      padding: AppStyles.paddingHorizontalSmall,
                      decoration: BoxDecoration(
                        color: (session.isActive
                                ? AppStyles.success
                                : AppStyles.greyShade(500))
                            .withOpacity(isDark ? 0.18 : 0.12),
                        borderRadius: AppStyles.borderRadiusSmallValue,
                        border: Border.all(
                          color: session.isActive
                              ? AppStyles.success.withOpacity(0.4)
                              : AppStyles.greyShade(500).withOpacity(0.4),
                          width: 1.5,
                        ),
                        
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: session.isActive
                                  ? AppStyles.success
                                  : AppStyles.greyShade(500),
                              
                            ),
                          ),
                          AppStyles.spacingWidthMedium,
                          Text(
                            session.isActive ? 'Активна' : 'Неактивна',
                            style: AppStyles.captionBold(isDark).copyWith(
                              color: session.isActive
                                  ? AppStyles.success
                                  : AppStyles.greyShade(500),
                            ),
                          ),
                        ],
                      ),
                    ),
                    AppStyles.spacingWidthMedium,
                    Container(
                      padding: AppStyles.paddingHorizontalSmall,
                      decoration: BoxDecoration(
                        color: (session.allowJoinByCode
                                ? AppStyles.info
                                : AppStyles.warning)
                            .withOpacity(isDark ? 0.18 : 0.12),
                        borderRadius: AppStyles.borderRadiusSmallValue,
                        border: Border.all(
                          color: session.allowJoinByCode
                              ? AppStyles.info.withOpacity(0.4)
                              : AppStyles.warning.withOpacity(0.4),
                          width: 1.5,
                        ),
                        
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            session.allowJoinByCode
                                ? Icons.public
                                : Icons.lock_outline,
                            size: 16,
                            color: session.allowJoinByCode
                                ? AppStyles.info
                                : AppStyles.warning,
                          ),
                          AppStyles.spacingWidthSmall,
                          Text(
                            session.allowJoinByCode
                                ? AppStrings.public
                                : AppStrings.private,
                            style: AppStyles.captionBold(isDark).copyWith(
                              color: session.allowJoinByCode
                                  ? AppStyles.info
                                  : AppStyles.warning,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AppStyles.spacingWidthMedium,
                    Flexible(
                      child: Container(
                        padding: AppStyles.paddingHorizontalSmall,
                        decoration: BoxDecoration(
                          color: AppStyles.greyShade(500)
                              .withOpacity(isDark ? 0.18 : 0.12),
                          borderRadius: AppStyles.borderRadiusSmallValue,
                          border: Border.all(
                            color: AppStyles.greyShade(500).withOpacity(0.4),
                            width: 1.5,
                          ),
                          
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.people_outline,
                              size: 16,
                              color: AppStyles.greyShade(500),
                            ),
                            AppStyles.spacingWidthSmall,
                            Flexible(
                              child: Text(
                                '$participantCount',
                                style: AppStyles.captionBold(isDark).copyWith(
                                  color: AppStyles.greyShade(500),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                AppStyles.spacingMedium,
                SizedBox(
                  width: double.infinity,
                  child: AppButton(
                    label: isAvailable
                        ? AppStrings.join
                        : (isMaster ? AppStrings.delete : AppStrings.leaveSession),
                    icon: isAvailable
                        ? Icons.login
                        : (isMaster ? Icons.delete_outline : Icons.exit_to_app_outlined),
                    onPressed: isAvailable
                        ? () => _handleJoin(context)
                        : (isMaster
                            ? () => _handleDelete(context)
                            : () => _handleLeave(context)),
                    isFullWidth: true,
                    type: isAvailable
                        ? AppButtonType.secondaryOutlined
                        : (isMaster
                            ? AppButtonType.destructiveOutlined
                            : AppButtonType.secondaryOutlined),
                    size: AppButtonSize.compact,
                  ),
                ),
        ],
      ),
    );
  }
}
