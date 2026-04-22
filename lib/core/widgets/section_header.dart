import 'package:flutter/material.dart';
import '../theme/app_radii.dart';
import '../theme/app_spacing.dart';
import '../theme/app_styles.dart';
import 'app_badge.dart';

/// Общий виджет заголовка секции с иконкой и описанием
class SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isDark;
  final Widget? trailing;
  /// Необязательный счётчик (количество элементов и т.п.).
  final String? countBadge;

  const SectionHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isDark,
    this.trailing,
    this.countBadge,
  });

  @override
  Widget build(BuildContext context) {
    final grayColor = AppStyles.textSecondary(isDark);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Разделяющая линия
        Container(
          margin: AppSpacing.marginBottom12,
          height: 2,
          decoration: BoxDecoration(
            color: grayColor.withOpacity(0.22),
          ),
        ),
        // Основной контейнер заголовка
        Container(
          margin: AppSpacing.marginBottom6,
          decoration: BoxDecoration(
            color: grayColor.withOpacity(isDark ? 0.10 : 0.08),
            borderRadius: AppStyles.borderRadiusMediumValue,
            border: Border.all(
              color: grayColor.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Padding(
            padding: AppSpacing.sectionHeaderInner,
            child: Row(
              children: [
                // Иконка
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: grayColor.withOpacity(isDark ? 0.2 : 0.15),
                    borderRadius: AppRadii.smallRadius,
                    border: Border.all(
                      color: grayColor.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    icon,
                    color: grayColor,
                    size: 22,
                  ),
                ),
                AppSpacing.w12,
                // Текстовая информация
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: AppStyles.titleMedium(isDark).copyWith(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: AppStyles.text(isDark),
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (countBadge != null) ...[
                            AppSpacing.w8,
                            AppBadge(
                              isDark: isDark,
                              text: countBadge!,
                            ),
                          ],
                        ],
                      ),
                      AppSpacing.gap4,
                      Text(
                        subtitle,
                        style: AppStyles.bodySmall(isDark).copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                // Виджет справа (кнопка)
                if (trailing != null) ...[
                  AppSpacing.w8,
                  trailing!,
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
