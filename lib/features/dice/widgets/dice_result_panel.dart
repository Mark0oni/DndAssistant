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
    final textColor = AppStyles.text(isDark);
    final secondary = AppStyles.textSecondary(isDark);

    final has = total != null;
    final diceSum = rolls.fold<int>(0, (sum, v) => sum + v);

    return Container(
      padding: AppStyles.paddingLarge,
      decoration: BoxDecoration(
        borderRadius: AppStyles.borderRadiusLargeValue,
        color: AppStyles.primaryAccent(isDark).withOpacity(isDark ? 0.18 : 0.12),
        border: Border.all(
          color: AppStyles.primaryAccent(isDark).withOpacity(0.4),
          width: 2,
        ),
        
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  diceLabel,
                  style: textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: secondary,
                  ),
                ),
                AppSpacing.gap12,
                if (has)
                  Container(
                    padding: AppSpacing.symmetricH16V16,
                    decoration: BoxDecoration(
                      color: AppStyles.card(isDark),
                      borderRadius: AppStyles.borderRadiusMediumValue,
                      border: Border.all(
                        color: AppStyles.primaryAccent(isDark).withOpacity(0.4),
                        width: 2,
                      ),
                      
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            'Итого: ',
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: textColor,
                              letterSpacing: 0.5,
                            ),
                          ),
                          Text(
                            '$total',
                            style: textTheme.displaySmall?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: AppStyles.primaryAccent(isDark),
                              height: 1.0,
                              letterSpacing: -1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Text(
                    'Готов к броску',
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppStyles.primaryAccent(isDark).withOpacity(0.7),
                    ),
                  ),
                AppSpacing.gap10,
                if (has)
                  _buildBreakdown(
                    diceSum,
                    modifier,
                    rolls,
                    textTheme,
                    secondary,
                    textColor,
                    isDark,
                  )
                else
                  Text(
                    'Выбери куб, количество и модификатор.',
                    style: textTheme.bodySmall?.copyWith(color: secondary),
                  ),
              ],
            ),
          ),
          AppSpacing.w12,
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: ((has && rolls.contains(20) && diceLabel.contains('d20'))
                      ? AppStyles.success
                      : (has && rolls.contains(1) && diceLabel.contains('d20'))
                          ? AppStyles.gameHighlightRed(isDark)
                          : AppStyles.primaryAccent(isDark))
                  .withOpacity(isDark ? 0.18 : 0.12),
              borderRadius: AppRadii.pillRadius,
              border: Border.all(
                color: (has && rolls.contains(20) && diceLabel.contains('d20'))
                    ? AppStyles.success.withOpacity(0.5)
                    : (has && rolls.contains(1) && diceLabel.contains('d20'))
                        ? AppStyles.gameHighlightRed(isDark).withOpacity(0.5)
                        : AppStyles.primaryAccent(isDark).withOpacity(0.5),
                width: 2,
              ),
              
            ),
            child: Icon(
              has && rolls.contains(20) && diceLabel.contains('d20')
                  ? Icons.whatshot
                  : (has && rolls.contains(1) && diceLabel.contains('d20'))
                      ? Icons.error_outline
                      : Icons.bolt,
              color: (has && rolls.contains(20) && diceLabel.contains('d20'))
                  ? AppStyles.success
                  : (has && rolls.contains(1) && diceLabel.contains('d20'))
                      ? AppStyles.gameHighlightRed(isDark)
                      : AppStyles.primaryAccent(isDark),
              size: 28,
            ),
          ),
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
    Color textColor,
    bool isDark,
  ) {
    if (modifier == 0) {
      return Text(
        rolls.length == 1
            ? 'Выпало: ${rolls.first}'
            : 'Выпало: ${rolls.join(', ')} (${diceSum})',
        style: textTheme.bodySmall?.copyWith(color: secondary),
      );
    }

    final modStr = modifier > 0 ? '+$modifier' : '$modifier';
    final modColor = modifier > 0
        ? AppStyles.success.withOpacity(0.8)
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
