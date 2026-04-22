import 'package:flutter/material.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import 'dice_roller_card.dart';

/// Строка истории бросков
class DiceHistoryRow extends StatelessWidget {
  final RollEntry entry;
  final bool isDark;

  const DiceHistoryRow({
    super.key,
    required this.entry,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final secondary = AppStyles.textSecondary(isDark);
    final textTheme = Theme.of(context).textTheme;
    final mod = entry.modifier;
    final modStr = mod == 0 ? '' : (mod > 0 ? '+$mod' : '$mod');
    final diceSum = entry.rolls.fold<int>(0, (sum, v) => sum + v);

    return Padding(
      padding: AppSpacing.padBottom12,
      child: Container(
        padding: AppSpacing.dropdownFieldContent,
        decoration: BoxDecoration(
          color: (isDark ? Colors.white : Colors.black).withOpacity(0.08),
          borderRadius: AppRadii.mediumRadius,
          border: Border.all(
            color: (isDark ? Colors.white : Colors.black).withOpacity(0.18),
            width: 1,
          ),
          
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppStyles.sectionLeadIconBackground(isDark),
                borderRadius: AppRadii.pillRadius,
                border: Border.all(
                  color: AppStyles.sectionLeadIconBorder(isDark),
                  width: 1.5,
                ),
                
              ),
              child: Icon(
                Icons.casino,
                color: AppStyles.sectionLeadIconTint(isDark),
                size: 22,
              ),
            ),
            AppSpacing.w12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${entry.count}d${entry.sides}$modStr',
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppStyles.text(isDark),
                    ),
                  ),
                  AppSpacing.gap4,
                  _buildHistoryBreakdown(
                    diceSum,
                    mod,
                    entry.rolls,
                    textTheme,
                    secondary,
                    isDark,
                  ),
                ],
              ),
            ),
            Container(
              padding: AppSpacing.horizontalSmall,
              decoration: BoxDecoration(
                color: AppStyles.success.withOpacity(isDark ? 0.18 : 0.12),
                borderRadius: AppRadii.pillRadius,
                border: Border.all(
                  color: AppStyles.success.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Text(
                '${entry.total}',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: AppStyles.success,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryBreakdown(
    int diceSum,
    int modifier,
    List<int> rolls,
    TextTheme textTheme,
    Color secondary,
    bool isDark,
  ) {
    if (modifier == 0) {
      if (rolls.length == 1) {
        return Text(
          '${rolls.first}',
          style: textTheme.bodySmall?.copyWith(color: secondary),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        );
      }
      return Text(
        '${rolls.join(', ')} = $diceSum',
        style: textTheme.bodySmall?.copyWith(color: secondary),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    final modStr = modifier > 0 ? '+$modifier' : '$modifier';
    final modColor = modifier > 0
        ? AppStyles.success.withOpacity(0.8)
        : AppStyles.gameHighlightRed(isDark).withOpacity(0.8);

    final rollsText = rolls.length == 1
        ? '${rolls.first}'
        : '${rolls.join(' + ')} = $diceSum';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Flexible(
          child: Text(
            rollsText,
            style: textTheme.bodySmall?.copyWith(color: secondary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Text(
          ' $modStr',
          style: textTheme.bodySmall?.copyWith(
            color: modColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

