import 'package:flutter/material.dart';

import '../theme/app_styles.dart';

/// Простой чип метаданных (без градиентов по умолчанию).
class AppChip extends StatelessWidget {
  final bool isDark;
  final String label;
  final String value;
  final Color? color;

  const AppChip({
    super.key,
    required this.isDark,
    required this.label,
    required this.value,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppStyles.primaryAccent(isDark);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: c.withOpacity(isDark ? 0.18 : 0.10),
        borderRadius: AppStyles.borderRadiusSmallValue,
        border: Border.all(color: c.withOpacity(0.35), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: AppStyles.caption(isDark).copyWith(
              fontWeight: FontWeight.w700,
              color: c.withOpacity(0.95),
            ),
          ),
          Text(
            value,
            style: AppStyles.caption(isDark).copyWith(
              fontWeight: FontWeight.w800,
              color: c,
            ),
          ),
        ],
      ),
    );
  }
}

