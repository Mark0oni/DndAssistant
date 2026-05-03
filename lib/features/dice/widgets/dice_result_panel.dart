import 'package:flutter/material.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';

/// Панель с результатом броска
class DiceResultPanel extends StatelessWidget {
  final bool isDark;
  final String diceLabel;
  final int? total;
  final List<int> rolls;
  final int modifier;

  const DiceResultPanel({
    super.key,
    required this.isDark,
    required this.diceLabel,
    required this.total,
    required this.rolls,
    required this.modifier,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final secondary = AppStyles.textSecondary(isDark);

    final has = total != null;
    final diceSum = rolls.fold<int>(0, (sum, v) => sum + v);

    return Container(
      padding: AppSpacing.dropdownFieldContent,
      decoration: AppStyles.nestedTileDecoration(
        isDark,
        borderRadius: AppRadii.mediumRadius,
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
            child: Icon(Icons.casino, color: AppStyles.sectionLeadIconTint(isDark), size: 22),
          ),
          AppSpacing.w12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  diceLabel,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppStyles.text(isDark),
                  ),
                ),
                AppSpacing.gap4,
                if (has)
                  _buildBreakdown(
                    diceSum,
                    modifier,
                    rolls,
                    textTheme,
                    secondary,
                    isDark,
                  )
                else
                  Text(
                    '—',
                    style: textTheme.bodySmall?.copyWith(color: secondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          if (has) ...[
            AppSpacing.w12,
            Container(
              padding: AppSpacing.horizontalSmall,
              decoration: BoxDecoration(
                color: AppStyles.success(isDark).withOpacity(isDark ? 0.18 : 0.12),
                borderRadius: AppRadii.pillRadius,
                border: Border.all(
                  color: AppStyles.success(isDark).withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Text(
                '$total',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: AppStyles.success(isDark),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBreakdown(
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
        ? AppStyles.success(isDark).withOpacity(0.8)
        : AppStyles.gameHighlightRed(isDark).withOpacity(0.8);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Flexible(
          child: Text(
            rolls.length == 1
                ? '${rolls.first}'
                : '${rolls.join(' + ')} = $diceSum',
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
