import 'package:flutter/material.dart';

import '../theme/app_styles.dart';
import 'app_surface.dart';

/// Нажимаемая плитка списка с единым стилем поверхности.
class AppTile extends StatelessWidget {
  final bool isDark;
  final VoidCallback onTap;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final AppSurfaceVariant variant;

  const AppTile({
    super.key,
    required this.isDark,
    required this.onTap,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.variant = AppSurfaceVariant.subtle,
  });

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      isDark: isDark,
      variant: variant,
      borderRadius: AppStyles.borderRadiusMediumValue,
      padding: padding,
      onTap: onTap,
      child: child,
    );
  }
}

