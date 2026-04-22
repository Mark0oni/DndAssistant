import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';

/// Виджет для изменения количества кубиков и модификатора
class DiceStepperTile extends StatelessWidget {
  final String title;
  final int value;
  final int min;
  final int max;
  final bool showSign;
  final ValueChanged<int> onChanged;

  const DiceStepperTile({
    super.key,
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    this.showSign = false,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    final secondary = AppStyles.textSecondary(isDark);
    final textTheme = Theme.of(context).textTheme;

    void dec() => onChanged(math.max(min, value - 1));
    void inc() => onChanged(math.min(max, value + 1));

    return Container(
      padding: AppSpacing.levelStepperPanel,
      decoration: BoxDecoration(
        color: (isDark ? Colors.white : Colors.black).withOpacity(0.08),
        borderRadius: AppRadii.smallRadius,
        border: Border.all(
          color: (isDark ? Colors.white : Colors.black).withOpacity(0.18),
          width: 1,
        ),
        
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              title,
              style: textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppStyles.textSecondary(isDark),
                height: 1.0,
                letterSpacing: 0.5,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          AppSpacing.gap3,
          Flexible(
            child: Text(
              showSign ? (value > 0 ? '+$value' : '$value') : '$value',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w900,
                height: 1.0,
                color: AppStyles.text(isDark),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          AppSpacing.gap2,
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: value <= min ? null : dec,
                  borderRadius: AppRadii.pillRadius,
                  child: Container(
                    width: 32,
                    height: 32,
                    padding: AppSpacing.inkIconInsetMedium,
                    decoration: BoxDecoration(
                      color: value <= min
                          ? Colors.transparent
                          : AppStyles.primaryAccent(isDark).withOpacity(0.18),
                      borderRadius: AppRadii.pillRadius,
                      border: Border.all(
                        color: value <= min
                            ? AppStyles.steel.withOpacity(0.3)
                            : AppStyles.primaryAccent(isDark).withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Icon(
                      Icons.remove,
                      color: value <= min
                          ? secondary
                          : AppStyles.primaryAccent(isDark),
                      size: 18,
                    ),
                  ),
                ),
              ),
              AppSpacing.w8,
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: value >= max ? null : inc,
                  borderRadius: AppRadii.pillRadius,
                  child: Container(
                    width: 32,
                    height: 32,
                    padding: AppSpacing.inkIconInsetMedium,
                    decoration: BoxDecoration(
                      color: value >= max
                          ? Colors.transparent
                          : AppStyles.primaryAccent(isDark).withOpacity(0.18),
                      borderRadius: AppRadii.pillRadius,
                      border: Border.all(
                        color: value >= max
                            ? AppStyles.steel.withOpacity(0.3)
                            : AppStyles.primaryAccent(isDark).withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Icon(
                      Icons.add,
                      color: value >= max
                          ? secondary
                          : AppStyles.primaryAccent(isDark),
                      size: 18,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
