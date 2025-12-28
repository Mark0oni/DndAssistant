import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../providers/session_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/fantasy_decorations.dart';
import '../../../core/widgets/app_dialog.dart';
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
      title: AppStrings.deleteSession,
      message:
          AppStrings.deleteSessionQuestion.replaceAll('{name}', session.name),
      isDark: isDark,
    );

    if (confirmed == true && context.mounted) {
      await context.read<SessionProvider>().deleteSession(session.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.sessionDeleted),
            backgroundColor: AppStyles.green,
          ),
        );
      }
    }
  }

  Future<void> _handleLeave(BuildContext context) async {
    final confirmed = await AppConfirmDialog.show(
      context,
      title: AppStrings.leaveSession,
      message:
          AppStrings.leaveSessionQuestion.replaceAll('{name}', session.name),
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
      title: AppStrings.join,
      message:
          'Вы уверены, что хотите присоединиться к сессии "{name}"?'.replaceAll(
        '{name}',
        session.name,
      ),
      confirmText: AppStrings.join,
      isDark: isDark,
    );

    if (confirmed == true && context.mounted) {
      final ok =
          await context.read<SessionProvider>().joinSessionById(session.id);
      if (!context.mounted) return;
      if (ok) {
        AppSnackBar.showSuccess(context, AppStrings.sessionJoinedSuccess);
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (ctx) => LobbyScreen(session: session),
          ),
        );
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

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: AppStyles.borderRadiusLargeValue,
      ),
      child: InkWell(
        borderRadius: AppStyles.borderRadiusLargeValue,
        onTap: () {
          if (isAvailable) {
            _handleJoin(context);
            return;
          }
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (ctx) => LobbyScreen(session: session),
            ),
          );
        },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: AppStyles.borderRadiusLargeValue,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppStyles.card(isDark),
                AppStyles.card(isDark).withOpacity(0.95),
              ],
            ),
          ),
          child: Padding(
            padding: AppStyles.paddingLarge,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin:
                      EdgeInsets.only(bottom: AppStyles.spacingMedium.height!),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppStyles.primary.withOpacity(isDark ? 0.15 : 0.1),
                        AppStyles.primary.withOpacity(isDark ? 0.1 : 0.06),
                      ],
                    ),
                    borderRadius: AppStyles.borderRadiusMediumValue,
                    border: Border.all(
                      color: AppStyles.primary.withOpacity(0.2),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppStyles.primary.withOpacity(0.15),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: AppStyles.paddingMedium,
                    child: Row(
                      children: [
                        CustomPaint(
                          size: const Size(16, 32),
                          painter: OrnamentPainter(
                            color: AppStyles.primary.withOpacity(0.5),
                          ),
                        ),
                        AppStyles.spacingWidthLarge,
                        Expanded(
                          child: Text(
                            session.name,
                            style: AppStyles.titleLargeBold(isDark).copyWith(
                              shadows: [
                                Shadow(
                                  color: AppStyles.primary.withOpacity(0.3),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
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
                            color: AppStyles.primary.withOpacity(0.5),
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
                      margin: EdgeInsets.only(
                          bottom: AppStyles.spacingMedium.height!),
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
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: session.isActive
                              ? [
                                  AppStyles.success
                                      .withOpacity(isDark ? 0.3 : 0.2),
                                  AppStyles.success
                                      .withOpacity(isDark ? 0.2 : 0.12),
                                ]
                              : [
                                  AppStyles.greyShade(500)
                                      .withOpacity(isDark ? 0.3 : 0.2),
                                  AppStyles.greyShade(500)
                                      .withOpacity(isDark ? 0.2 : 0.12),
                                ],
                        ),
                        borderRadius: AppStyles.borderRadiusSmallValue,
                        border: Border.all(
                          color: session.isActive
                              ? AppStyles.success.withOpacity(0.4)
                              : AppStyles.greyShade(500).withOpacity(0.4),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: (session.isActive
                                    ? AppStyles.success
                                    : AppStyles.greyShade(500))
                                .withOpacity(0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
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
                              boxShadow: [
                                BoxShadow(
                                  color: (session.isActive
                                          ? AppStyles.success
                                          : AppStyles.greyShade(500))
                                      .withOpacity(0.5),
                                  blurRadius: 4,
                                  spreadRadius: 1,
                                ),
                              ],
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
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: session.allowJoinByCode
                              ? [
                                  AppStyles.info
                                      .withOpacity(isDark ? 0.3 : 0.2),
                                  AppStyles.info
                                      .withOpacity(isDark ? 0.2 : 0.12),
                                ]
                              : [
                                  AppStyles.warning
                                      .withOpacity(isDark ? 0.3 : 0.2),
                                  AppStyles.warning
                                      .withOpacity(isDark ? 0.2 : 0.12),
                                ],
                        ),
                        borderRadius: AppStyles.borderRadiusSmallValue,
                        border: Border.all(
                          color: session.allowJoinByCode
                              ? AppStyles.info.withOpacity(0.4)
                              : AppStyles.warning.withOpacity(0.4),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: (session.allowJoinByCode
                                    ? AppStyles.info
                                    : AppStyles.warning)
                                .withOpacity(0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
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
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppStyles.greyShade(500)
                                  .withOpacity(isDark ? 0.3 : 0.2),
                              AppStyles.greyShade(500)
                                  .withOpacity(isDark ? 0.2 : 0.12),
                            ],
                          ),
                          borderRadius: AppStyles.borderRadiusSmallValue,
                          border: Border.all(
                            color: AppStyles.greyShade(500).withOpacity(0.4),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppStyles.greyShade(500).withOpacity(0.2),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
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
                  child: OutlinedButton.icon(
                    onPressed: isAvailable
                        ? () => _handleJoin(context)
                        : (isMaster
                            ? () => _handleDelete(context)
                            : () => _handleLeave(context)),
                    icon: Icon(
                      isAvailable
                          ? Icons.login
                          : (isMaster
                              ? Icons.delete_outline
                              : Icons.exit_to_app_outlined),
                      size: 18,
                    ),
                    label: Text(
                      isAvailable
                          ? AppStrings.join
                          : (isMaster
                              ? AppStrings.delete
                              : AppStrings.leaveSession),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor:
                          isAvailable ? AppStyles.primary : AppStyles.error,
                      side: BorderSide(
                        color:
                            (isAvailable ? AppStyles.primary : AppStyles.error)
                                .withOpacity(0.5),
                        width: 1.5,
                      ),
                      padding: AppStyles.paddingVerticalMedium,
                      shape: RoundedRectangleBorder(
                        borderRadius: AppStyles.borderRadiusRoundValue,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
