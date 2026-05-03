import 'package:flutter/material.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import 'avatar_widget.dart';
import 'profile_stats_row.dart';
import 'profile_role_pill.dart';

class UserProfileHeader extends StatelessWidget {
  final bool isDark;
  final String username;
  final int? userId;
  final bool isMaster;
  final String? avatarUrl;
  final bool isUploadingAvatar;
  final bool allowAvatarEdit;
  final VoidCallback? onAvatarTap;
  final bool allowEdit;
  final VoidCallback? onEditTap;
  final List<String> roles;
  final String? role;
  final String? experience;
  final List<UserProfileStat> stats;
  /// «Пилюля» без мастер/игрок: до первого входа на «Игровой стол» или если у друга нет роли в данных
  final bool showPendingRolePlaceholder;
  /// Необязательная строка под ником (например, статус «в сети» у друга)
  final Widget? betweenUsernameAndRoles;

  /// Бейдж активности на аватаре (низ справа). Не показывается вместе с кнопкой смены аватара
  final Widget? avatarPresenceBadge;

  const UserProfileHeader({
    super.key,
    required this.isDark,
    required this.username,
    required this.userId,
    required this.isMaster,
    required this.avatarUrl,
    required this.isUploadingAvatar,
    required this.allowAvatarEdit,
    required this.onAvatarTap,
    required this.allowEdit,
    required this.onEditTap,
    required this.roles,
    this.role,
    required this.experience,
    this.stats = const [],
    this.showPendingRolePlaceholder = false,
    this.betweenUsernameAndRoles,
    this.avatarPresenceBadge,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final ringColor = isDark ? Colors.grey.shade700 : Colors.grey.shade300;
    final midRow = betweenUsernameAndRoles;
    final normalizedRoles = roles
        .map((r) => r.trim())
        .where((r) => r.isNotEmpty)
        .toList(growable: false);
    final fallbackRole = role?.trim();
    final showFallbackRole = fallbackRole != null &&
        fallbackRole.isNotEmpty &&
        !normalizedRoles.contains(fallbackRole);
    final displayRoles = [
      ...normalizedRoles,
      if (showFallbackRole) fallbackRole,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Spacer(),
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                _AvatarRing(
                  color: ringColor,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Semantics(
                        button: allowAvatarEdit && !isUploadingAvatar,
                        label: allowAvatarEdit
                            ? AppStrings.changeAvatar
                            : AppStrings.avatar,
                        child: InkWell(
                          onTap: (allowAvatarEdit && !isUploadingAvatar)
                              ? onAvatarTap
                              : null,
                          customBorder: const CircleBorder(),
                          child: AvatarWidget(
                            avatarUrl: avatarUrl,
                            username: username,
                            radius: 54,
                            isMaster: isMaster,
                            isDark: isDark,
                          ),
                        ),
                      ),
                      if (isUploadingAvatar)
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.black.withOpacity(0.55),
                            ),
                            child: Center(
                              child: SizedBox(
                                width: AppSpacing.overlayProgressSize,
                                height: AppSpacing.overlayProgressSize,
                                child: const CircularProgressIndicator(strokeWidth: 2),
                              ),
                            ),
                          ),
                        )
                      else if (allowAvatarEdit)
                        Positioned(
                          bottom: 2,
                          right: 2,
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: AppStyles.primaryAccent(isDark),
                              shape: BoxShape.circle,
                              border: Border.all(color: AppStyles.white, width: 3),
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              size: 17,
                              color: AppStyles.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (avatarPresenceBadge != null && !allowAvatarEdit)
                  Positioned(
                    right: 2,
                    bottom: 2,
                    child: avatarPresenceBadge!,
                  ),
              ],
            ),
            Expanded(
              child: Align(
                alignment: Alignment.topRight,
                child: allowEdit
                    ? IconButton(
                        tooltip: AppStrings.editProfile,
                        onPressed: onEditTap,
                        icon: Icon(
                          Icons.edit,
                          color: AppStyles.textSecondary(isDark),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ],
        ),
        AppSpacing.gap16,
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                username,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: AppStyles.text(isDark),
                ),
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
            if (userId != null) ...[
              AppSpacing.w10,
              Container(
                padding: AppSpacing.symmetricH10V6,
                decoration: BoxDecoration(
                  color: AppStyles.textSecondary(isDark)
                      .withOpacity(isDark ? 0.18 : 0.12),
                  borderRadius: AppRadii.pillRadius,
                  border: Border.all(
                    color: AppStyles.textSecondary(isDark).withOpacity(0.25),
                    width: 1,
                  ),
                ),
                child: Text(
                  '#$userId',
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppStyles.textSecondary(isDark),
                  ),
                ),
              ),
            ],
          ],
        ),
        AppSpacing.gap12,
        if (midRow != null) ...[
          midRow,
          AppSpacing.gap12,
        ],
        if (showPendingRolePlaceholder)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              ProfileRolePill(
                isDark: isDark,
                text: AppStrings.rolePendingPlaceholderShort,
                icon: Icons.sports_esports_outlined,
                color: AppStyles.textSecondary(isDark),
              ),
              if (experience != null && experience!.isNotEmpty)
                ProfileRolePill(
                  isDark: isDark,
                  text: experience!,
                  icon: Icons.star_outline,
                  color: AppStyles.gold(isDark),
                ),
            ],
          )
        else if (displayRoles.isNotEmpty ||
            (experience != null && experience!.isNotEmpty))
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              ...displayRoles.map(
                (role) => ProfileRolePill(
                  isDark: isDark,
                  text: role,
                  icon: role == AppStrings.master
                      ? Icons.stars
                      : Icons.person_outline,
                  color: AppStyles.primaryAccent(isDark),
                ),
              ),
              if (experience != null && experience!.isNotEmpty)
                ProfileRolePill(
                  isDark: isDark,
                  text: experience!,
                  icon: Icons.star_outline,
                  color: AppStyles.gold(isDark),
                ),
            ],
          ),
        if (stats.isNotEmpty) ...[
          AppSpacing.gap18,
          ProfileStatsRow(isDark: isDark, stats: stats),
        ],
      ],
    );
  }
}

class _AvatarRing extends StatelessWidget {
  final Color color;
  final Widget child;

  const _AvatarRing({required this.color, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.inkIconInsetMedium,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        
      ),
      child: child,
    );
  }
}

