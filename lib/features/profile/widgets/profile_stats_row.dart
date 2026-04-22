import 'package:flutter/material.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';

/// Одна метрика в строке статистики профиля / карточки друга.
class UserProfileStat {
  final String label;
  final int value;
  final VoidCallback? onTap;

  const UserProfileStat({
    required this.label,
    required this.value,
    this.onTap,
  });
}

/// Строка с числами и подписями (как в карточке профиля).
class ProfileStatsRow extends StatelessWidget {
  final bool isDark;
  final List<UserProfileStat> stats;

  const ProfileStatsRow({
    super.key,
    required this.isDark,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    if (stats.isEmpty) return const SizedBox.shrink();
    final textTheme = Theme.of(context).textTheme;
    final borderColor = AppStyles.textSecondary(isDark).withOpacity(0.18);
    return Container(
      padding: AppSpacing.symmetricH14V12,
      decoration: BoxDecoration(
        color: AppStyles.textSecondary(isDark).withOpacity(isDark ? 0.10 : 0.06),
        borderRadius: AppRadii.mediumRadius,
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        children: [
          for (int i = 0; i < stats.length; i++) ...[
            Expanded(
              child: InkWell(
                onTap: stats[i].onTap,
                borderRadius: AppRadii.smallRadius,
                child: Padding(
                  padding: AppSpacing.padV8,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${stats[i].value}',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: AppStyles.text(isDark),
                        ),
                      ),
                      AppSpacing.gap2,
                      Text(
                        stats[i].label,
                        style: textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppStyles.textSecondary(isDark),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (i != stats.length - 1)
              Container(
                width: 1,
                height: 36,
                color: borderColor,
              ),
          ],
        ],
      ),
    );
  }
}
