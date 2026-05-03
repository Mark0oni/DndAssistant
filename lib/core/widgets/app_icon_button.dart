import 'package:flutter/material.dart';

import '../theme/app_accent_scope.dart';
import '../theme/app_styles.dart';

enum AppIconButtonVariant {
  primary,
  secondary,
  destructive,
  positive,
  positiveFilled,
  warning,
  accent,
  /// Тёплая бронза (отмена заявки, вторичные действия)
  bronze,
}

enum AppIconButtonSize { s40, s48 }

class AppIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final bool isDark;
  final AppIconButtonVariant variant;
  final AppIconButtonSize size;

  const AppIconButton({
    super.key,
    required this.icon,
    required this.isDark,
    this.onPressed,
    this.tooltip,
    this.variant = AppIconButtonVariant.primary,
    this.size = AppIconButtonSize.s40,
  });

  double get _px => switch (size) {
        AppIconButtonSize.s40 => 40,
        AppIconButtonSize.s48 => 48,
      };

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null;
    final radius = BorderRadius.circular(_px / 2);

    late final Color bg;
    late final Color border;
    late final Color iconFg;

    if (variant == AppIconButtonVariant.positive) {
      final green = AppStyles.success(isDark);
      if (isDisabled) {
        bg = isDark ? Colors.grey.shade800 : Colors.grey.shade300;
        border = isDark ? Colors.grey.shade700 : Colors.grey.shade400;
        iconFg = Colors.grey.shade600;
      } else {
        bg = AppStyles.transparent;
        border = green;
        iconFg = green;
      }
    } else if (variant == AppIconButtonVariant.positiveFilled) {
      final green = AppStyles.success(isDark);
      if (isDisabled) {
        bg = isDark ? Colors.grey.shade800 : Colors.grey.shade300;
        border = isDark ? Colors.grey.shade700 : Colors.grey.shade400;
        iconFg = Colors.grey.shade600;
      } else {
        bg = green;
        border = green.withOpacity(0.35);
        iconFg = AppStyles.white;
      }
    } else {
      final c = _color(context);
      bg = isDisabled
          ? (isDark ? Colors.grey.shade800 : Colors.grey.shade300)
          : c;
      border = isDisabled
          ? (isDark ? Colors.grey.shade700 : Colors.grey.shade400)
          : c.withOpacity(0.35);
      iconFg = isDisabled
          ? (isDark ? Colors.grey.shade600 : Colors.grey.shade600)
          : AppStyles.white;
    }

    final btn = Container(
      width: _px,
      height: _px,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: radius,
        border: Border.all(color: border, width: 1.5),
      ),
      child: Material(
        color: AppStyles.transparent,
        child: InkWell(
          borderRadius: radius,
          onTap: onPressed,
          child: Center(
            child: Icon(
              icon,
              color: iconFg,
              size: size == AppIconButtonSize.s48 ? 22 : 20,
            ),
          ),
        ),
      ),
    );

    if (tooltip == null || tooltip!.trim().isEmpty) return btn;
    return Tooltip(message: tooltip!, child: btn);
  }

  Color _color(BuildContext context) {
    switch (variant) {
      case AppIconButtonVariant.primary:
        return AppAccentScope.resolve(context, isDark);
      case AppIconButtonVariant.secondary:
        return AppAccentScope.resolve(context, isDark).withOpacity(0.85);
      case AppIconButtonVariant.destructive:
        return AppAccentScope.resolve(context, isDark);
      case AppIconButtonVariant.positive:
        return AppStyles.success(isDark);
      case AppIconButtonVariant.positiveFilled:
        return AppStyles.success(isDark);
      case AppIconButtonVariant.warning:
        return AppStyles.warning(isDark);
      case AppIconButtonVariant.accent:
        return AppStyles.gold(isDark);
      case AppIconButtonVariant.bronze:
        return AppStyles.bronze;
    }
  }
}

