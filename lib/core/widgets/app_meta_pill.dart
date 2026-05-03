import 'package:flutter/material.dart';

import '../theme/app_radii.dart';
import '../theme/app_spacing.dart';

/// Вариант оформления цветной пилюли метаданных
enum AppMetaPillStyle {
  /// Скруглённый прямоугольник, отступы как у строки листа в пикере
  rounded,

  /// Плотнее, как у карточки персонажа в лобби
  dense,

  /// Капсула (как статусы готовности / онлайн)
  capsule,
}

/// Единая цветная пилюля для метаданных (раса/класс, уровень, статусы и т.д.)
class AppMetaPill extends StatelessWidget {
  final bool isDark;
  final Color color;
  final String text;
  final AppMetaPillStyle style;
  final IconData? leadingIcon;
  final double leadingIconSize;

  /// Занять всю доступную ширину (равные колонки в [Row] из [Expanded])
  final bool expandWidth;

  const AppMetaPill({
    super.key,
    required this.isDark,
    required this.color,
    required this.text,
    this.style = AppMetaPillStyle.rounded,
    this.leadingIcon,
    this.leadingIconSize = 8,
    this.expandWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final BorderRadius borderRadius;
    final EdgeInsets padding;
    switch (style) {
      case AppMetaPillStyle.rounded:
        borderRadius = AppRadii.smallRadius;
        padding = AppSpacing.symmetricH10V6;
      case AppMetaPillStyle.dense:
        borderRadius = AppRadii.smallRadius;
        padding = AppSpacing.pillBadgeTight;
      case AppMetaPillStyle.capsule:
        borderRadius = AppRadii.pillRadius;
        padding = AppSpacing.pillBadgeTight;
    }

    final textStyle = theme.labelSmall?.copyWith(
      color: color,
      fontWeight: FontWeight.w700,
    );

    final Widget label;
    if (leadingIcon != null) {
      if (expandWidth) {
        label = Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(leadingIcon, size: leadingIconSize, color: color),
            AppSpacing.w4,
            Expanded(
              child: Text(
                text,
                style: textStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        );
      } else {
        label = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(leadingIcon, size: leadingIconSize, color: color),
            AppSpacing.w4,
            Text(text, style: textStyle),
          ],
        );
      }
    } else {
      label = Text(
        text,
        style: textStyle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: expandWidth ? TextAlign.center : TextAlign.start,
      );
    }

    return Container(
      width: expandWidth ? double.infinity : null,
      padding: padding,
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.18 : 0.12),
        borderRadius: borderRadius,
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      alignment: expandWidth ? Alignment.center : null,
      child: label,
    );
  }
}
