import 'package:flutter/material.dart';
import '../theme/app_styles.dart';

/// Общий виджет заголовка секции с иконкой и описанием
class SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isDark;
  final Widget? trailing;

  const SectionHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isDark,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final grayColor = AppStyles.textSecondary(isDark);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Разделяющая линия
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          height: 2,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                grayColor.withOpacity(0.3),
                grayColor.withOpacity(0.3),
                Colors.transparent,
              ],
            ),
          ),
        ),
        // Основной контейнер заголовка
        Container(
          margin: const EdgeInsets.only(bottom: 6),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [
                      grayColor.withOpacity(0.15),
                      grayColor.withOpacity(0.1),
                    ]
                  : [
                      grayColor.withOpacity(0.12),
                      grayColor.withOpacity(0.08),
                    ],
            ),
            borderRadius: AppStyles.borderRadiusMediumValue,
            border: Border.all(
              color: grayColor.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            child: Row(
              children: [
                // Иконка
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: grayColor.withOpacity(isDark ? 0.2 : 0.15),
                    borderRadius: BorderRadius.circular(12),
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
                const SizedBox(width: 12),
                // Текстовая информация
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppStyles.titleMedium(isDark).copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppStyles.text(isDark),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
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
                // Trailing виджет (кнопка)
                if (trailing != null) ...[
                  const SizedBox(width: 8),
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
