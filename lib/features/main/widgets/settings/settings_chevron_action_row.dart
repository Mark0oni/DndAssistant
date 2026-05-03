import 'package:flutter/material.dart';

import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_styles.dart';

/// Однострочный ряд настроек: иконка в рамке + заголовок + chevron (как в Telegram)
class SettingsChevronActionRow extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final Color leadingColor;
  final String title;
  final Color titleColor;
  final bool showChevron;
  final Color? chevronColor;

  const SettingsChevronActionRow({
    super.key,
    required this.isDark,
    required this.icon,
    required this.leadingColor,
    required this.title,
    required this.titleColor,
    this.showChevron = true,
    this.chevronColor,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveChevron = chevronColor ??
        AppStyles.textSecondary(isDark).withOpacity(0.7);
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: AppStyles.paddingSmall,
          decoration: BoxDecoration(
            color: leadingColor.withOpacity(isDark ? 0.18 : 0.12),
            borderRadius: AppRadii.mediumRadius,
            border: Border.all(
              color: leadingColor.withOpacity(0.3),
              width: 1.5,
            ),
          ),
          child: Icon(
            icon,
            color: leadingColor,
            size: 24,
          ),
        ),
        AppSpacing.w16,
        Expanded(
          child: Text(
            title,
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: titleColor,
            ),
          ),
        ),
        if (showChevron)
          Icon(
            Icons.chevron_right,
            color: effectiveChevron,
          ),
      ],
    );
  }
}
