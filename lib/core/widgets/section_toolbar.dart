import 'package:flutter/material.dart';

import '../theme/app_radii.dart';
import '../theme/app_spacing.dart';
import '../theme/app_styles.dart';
import 'app_badge.dart';

/// Компактный заголовок секции: одна строка, без тяжёлой «карточки» и верхнего разделителя.
///
/// Для длинных подсказок используйте [subtitle] (1–2 строки); при необходимости
/// действия справа — [trailing], счётчик — [countBadge].
class SectionToolbar extends StatelessWidget {
  final bool isDark;
  final String title;
  final String? subtitle;
  final IconData? icon;
  final String? countBadge;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  const SectionToolbar({
    super.key,
    required this.isDark,
    required this.title,
    this.subtitle,
    this.icon,
    this.countBadge,
    this.trailing,
    this.padding = AppSpacing.padBottom12,
  });

  @override
  Widget build(BuildContext context) {
    final secondary = AppStyles.textSecondary(isDark);
    final tertiary = AppStyles.textTertiary(isDark);
    final iconTint = AppStyles.sectionLeadIconTint(isDark);
    final iconBg = AppStyles.sectionLeadIconBackground(isDark);
    final iconBorder = AppStyles.sectionLeadIconBorder(isDark);

    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: AppRadii.smallRadius,
                    border: Border.all(
                      color: iconBorder,
                      width: 1,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    icon,
                    color: iconTint,
                    size: 20,
                  ),
                ),
                AppSpacing.w12,
              ],
              Expanded(
                child: Text(
                  title,
                  style: AppStyles.titleMedium(isDark).copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                    color: AppStyles.text(isDark),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (countBadge != null) ...[
                AppSpacing.w8,
                AppBadge(isDark: isDark, text: countBadge!),
              ],
              if (trailing != null) ...[
                AppSpacing.w8,
                trailing!,
              ],
            ],
          ),
          if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
            AppSpacing.gap4,
            Text(
              subtitle!,
              style: AppStyles.bodySmall(isDark).copyWith(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: isDark ? tertiary : secondary,
                height: 1.35,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}
