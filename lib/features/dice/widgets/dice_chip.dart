import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_styles.dart';
import '../../../providers/theme_provider.dart';

/// Чип для выбора типа кубика
class DiceChip extends StatelessWidget {
  final int sides;
  final bool selected;
  final VoidCallback onTap;

  const DiceChip({
    super.key,
    required this.sides,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;

    return InkWell(
      onTap: onTap,
      borderRadius: AppStyles.borderRadiusMediumValue,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          gradient: selected
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppStyles.primary,
                    AppStyles.primary.withOpacity(0.8),
                  ],
                )
              : LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppStyles.steel.withOpacity(isDark ? 0.3 : 0.2),
                    AppStyles.steel.withOpacity(isDark ? 0.2 : 0.12),
                  ],
                ),
          borderRadius: AppStyles.borderRadiusMediumValue,
          border: Border.all(
            color: selected
                ? AppStyles.primary.withOpacity(0.6)
                : AppStyles.steel.withOpacity(0.3),
            width: 1.5,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppStyles.primary.withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [
                  BoxShadow(
                    color: AppStyles.steel.withOpacity(0.15),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.hexagon,
              size: 24,
              color: selected
                  ? AppStyles.white
                  : AppStyles.steel.withOpacity(0.7),
            ),
            const SizedBox(height: 2),
            Text(
              'd$sides',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: selected
                    ? AppStyles.white
                    : AppStyles.steel.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

