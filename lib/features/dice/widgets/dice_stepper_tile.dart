import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/theme_provider.dart';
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

    void dec() => onChanged(math.max(min, value - 1));
    void inc() => onChanged(math.min(max, value + 1));

    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 8,
        horizontal: 6,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            (isDark ? Colors.white : Colors.black).withOpacity(0.12),
            (isDark ? Colors.white : Colors.black).withOpacity(0.06),
          ],
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: (isDark ? Colors.white : Colors.black).withOpacity(0.18),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : Colors.white).withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              title,
              style: AppStyles.bodySmall(isDark).copyWith(
                fontSize: 12,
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
          const SizedBox(height: 3),
          Flexible(
            child: Text(
              showSign ? (value > 0 ? '+$value' : '$value') : '$value',
              style: AppStyles.body(isDark).copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                height: 1.0,
                color: AppStyles.text(isDark),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: value <= min ? null : dec,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 32,
                    height: 32,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      gradient: value <= min
                          ? null
                          : LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppStyles.primary.withOpacity(0.25),
                                AppStyles.primary.withOpacity(0.15),
                              ],
                            ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: value <= min
                            ? AppStyles.steel.withOpacity(0.3)
                            : AppStyles.primary.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Icon(
                      Icons.remove,
                      color: value <= min
                          ? secondary
                          : AppStyles.primary,
                      size: 18,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: value >= max ? null : inc,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 32,
                    height: 32,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      gradient: value >= max
                          ? null
                          : LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppStyles.primary.withOpacity(0.25),
                                AppStyles.primary.withOpacity(0.15),
                              ],
                            ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: value >= max
                            ? AppStyles.steel.withOpacity(0.3)
                            : AppStyles.primary.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Icon(
                      Icons.add,
                      color: value >= max
                          ? secondary
                          : AppStyles.primary,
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
