import 'package:flutter/material.dart';

import '../theme/app_styles.dart';
import '../theme/app_colors.dart';

/// Переиспользуемый контейнер поверхности: фон, обводка, скругление.
///
/// Вариант [variant] задаёт роль в дизайн-системе.
enum AppSurfaceVariant {
  card,
  subtle,
  toast,
}

class AppSurface extends StatelessWidget {
  final Widget child;
  final bool isDark;
  final AppSurfaceVariant variant;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;

  const AppSurface({
    super.key,
    required this.child,
    required this.isDark,
    this.variant = AppSurfaceVariant.card,
    this.padding,
    this.borderRadius,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? AppStyles.borderRadiusLargeValue;
    final bg = _backgroundColor();
    final border = _borderColor();

    final content = DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: radius,
        border: border != null ? Border.all(color: border, width: 1) : null,
        boxShadow: variant == AppSurfaceVariant.card
            ? AppStyles.cardShadow(isDark)
            : null,
      ),
      child: padding != null ? Padding(padding: padding!, child: child) : child,
    );

    if (onTap == null) return content;
    return Material(
      color: AppStyles.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: content,
      ),
    );
  }

  Color _backgroundColor() {
    switch (variant) {
      case AppSurfaceVariant.card:
        return AppStyles.card(isDark);
      case AppSurfaceVariant.subtle:
        return AppStyles.overlayColor(isDark, 0.06);
      case AppSurfaceVariant.toast:
        // Цвет тоста задан в AppColors; позже можно вынести в AppStyles.
        return AppColors.toastSurface(isDark);
    }
  }

  Color? _borderColor() {
    switch (variant) {
      case AppSurfaceVariant.card:
        return isDark ? AppColors.borderDark : AppStyles.overlayColor(isDark, 0.12);
      case AppSurfaceVariant.subtle:
        return AppStyles.overlayColor(isDark, 0.10);
      case AppSurfaceVariant.toast:
        return AppStyles.overlayColor(isDark, 0.14);
    }
  }

}

