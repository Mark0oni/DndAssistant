import 'package:flutter/material.dart';

import '../theme/app_radii.dart';
import '../theme/app_spacing.dart';
import '../theme/app_styles.dart';
import 'app_badge.dart';

/// Компактный заголовок секции: одна строка, без тяжёлой «карточки» и верхнего разделителя
/// 
/// Для длинных подсказок используйте [subtitle] (1–2 строки); при необходимости
/// действия справа — [trailing], счётчик — [countBadge]
class SectionToolbar extends StatelessWidget {
  final bool isDark;
  final String title;
  final String? subtitle;
  /// Рендерится вместо [subtitle], если задан (например [Text.rich] с выделением слов)
  final Widget? subtitleSlot;
  final IconData? icon;
  final String? countBadge;

  /// Например узкая иконка «?» справа от заголовка (не путать с [trailing] у края строки)
  final Widget? headingAction;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;
  final Color? accentColor;

  const SectionToolbar({
    super.key,
    required this.isDark,
    required this.title,
    this.subtitle,
    this.subtitleSlot,
    this.icon,
    this.countBadge,
    this.headingAction,
    this.trailing,
    this.padding = AppSpacing.padBottom12,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final normalizedTitle = _trimTrailingDots(title);
    final normalizedSubtitle = subtitle == null
        ? null
        : _trimTrailingDots(subtitle!.trim());
    final useCustomSubtitle = subtitleSlot != null;
    final secondary = AppStyles.textSecondary(isDark);
    final tertiary = AppStyles.textTertiary(isDark);
    final iconTint = accentColor ?? AppStyles.sectionLeadIconTint(isDark);
    final iconBg = accentColor != null
        ? accentColor!.withOpacity(isDark ? 0.2 : 0.12)
        : AppStyles.sectionLeadIconBackground(isDark);
    final iconBorder = accentColor != null
        ? accentColor!.withOpacity(isDark ? 0.48 : 0.36)
        : AppStyles.sectionLeadIconBorder(isDark);
    final textTheme = Theme.of(context).textTheme;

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
                  normalizedTitle,
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                    color: AppStyles.text(isDark),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (headingAction != null) ...[
                AppSpacing.w4,
                headingAction!,
              ],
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
          if (useCustomSubtitle) ...[
            AppSpacing.gap4,
            subtitleSlot!,
          ] else if (normalizedSubtitle != null &&
              normalizedSubtitle.isNotEmpty) ...[
            AppSpacing.gap4,
            Text(
              normalizedSubtitle,
              style: textTheme.labelSmall?.copyWith(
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

  static String _trimTrailingDots(String value) {
    var result = value.trim();
    while (result.endsWith('.')) {
      result = result.substring(0, result.length - 1).trimRight();
    }
    return result;
  }
}
