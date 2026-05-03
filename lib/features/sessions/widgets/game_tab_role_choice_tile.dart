import 'package:flutter/material.dart';

import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/app_surface.dart';

/// Карточка выбора роли на экране входа во вкладку «Кампании»
class GameTabRoleChoiceTile extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const GameTabRoleChoiceTile({
    super.key,
    required this.isDark,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = AppStyles.primaryAccent(isDark);
    const stroke = 2.0;
    final borderColor = selected
        ? accent.withValues(alpha: isDark ? 0.95 : 0.85)
        : AppStyles.textSecondary(isDark)
            .withValues(alpha: isDark ? 0.35 : 0.28);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: AppRadii.largeRadius,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            borderRadius: AppRadii.largeRadius,
            // Одна ширина обводки — иначе при выборе карточки «прыгает» компоновка
            border: Border.all(color: borderColor, width: stroke),
          ),
          child: AppSurface(
            isDark: isDark,
            variant: selected ? AppSurfaceVariant.card : AppSurfaceVariant.subtle,
            padding: AppSpacing.medium,
            borderRadius: AppRadii.largeRadius,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 28, color: selected ? accent : AppStyles.textSecondary(isDark)),
                AppSpacing.w12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppStyles.text(isDark),
                            ),
                      ),
                      AppSpacing.gap6,
                      Text(
                        subtitle,
                        style: AppStyles.bodySmall(isDark).copyWith(
                          color: AppStyles.textSecondary(isDark),
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                // Место под галочку всегда — иначе ряд «дёргается» по горизонтали
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: selected
                        ? Icon(
                            Icons.check_circle_rounded,
                            color: accent,
                            size: 22,
                          )
                        : const SizedBox.shrink(),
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
