import 'package:flutter/material.dart';

import '../theme/app_accent_scope.dart';
import '../theme/app_styles.dart';

/// Маленький бейдж / «таблетка» для роли, уровня, статуса
class AppBadge extends StatelessWidget {
  final bool isDark;
  final String text;
  final Color? color;

  const AppBadge({
    super.key,
    required this.isDark,
    required this.text,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppAccentScope.resolve(context, isDark);
    return Container(
      padding: AppStyles.paddingBadgeSmall,
      decoration: BoxDecoration(
        color: c.withOpacity(isDark ? 0.20 : 0.12),
        borderRadius: AppStyles.borderRadiusPillValue,
        border: Border.all(color: c.withOpacity(0.35), width: 1),
      ),
      child: Text(
        text,
        style: AppStyles.badge(isDark).copyWith(color: c),
      ),
    );
  }
}

