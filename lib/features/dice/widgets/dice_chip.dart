import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_spacing.dart';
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
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: AppStyles.borderRadiusMediumValue,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: selected
              ? AppStyles.primaryAccent(isDark)
              : AppStyles.steel.withOpacity(isDark ? 0.18 : 0.12),
          borderRadius: AppStyles.borderRadiusMediumValue,
          border: Border.all(
            color: selected
                ? AppStyles.primaryAccent(isDark).withOpacity(0.6)
                : AppStyles.steel.withOpacity(0.3),
            width: 1.5,
          ),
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
            AppSpacing.gap2,
            Text(
              'd$sides',
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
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

