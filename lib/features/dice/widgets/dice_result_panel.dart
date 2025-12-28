import 'package:flutter/material.dart';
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
    final textColor = AppStyles.text(isDark);
    final secondary = AppStyles.textSecondary(isDark);

    final has = total != null;
    final diceSum = rolls.fold<int>(0, (sum, v) => sum + v);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: AppStyles.borderRadiusLargeValue,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppStyles.primary.withOpacity(isDark ? 0.3 : 0.2),
            AppStyles.primary.withOpacity(isDark ? 0.2 : 0.12),
          ],
        ),
        border: Border.all(
          color: AppStyles.primary.withOpacity(0.4),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppStyles.primary.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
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
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: secondary,
                  ),
                ),
                const SizedBox(height: 12),
                if (has)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppStyles.card(isDark),
                          AppStyles.card(isDark).withOpacity(0.95),
                        ],
                      ),
                      borderRadius: AppStyles.borderRadiusMediumValue,
                      border: Border.all(
                        color: AppStyles.primary.withOpacity(0.4),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppStyles.primary.withOpacity(0.25),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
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
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: textColor,
                              letterSpacing: 0.5,
                            ),
                          ),
                          Text(
                            '$total',
                            style: TextStyle(
                              fontSize: 42,
                              fontWeight: FontWeight.w900,
                              color: AppStyles.primary,
                              height: 1.0,
                              letterSpacing: -1,
                              shadows: [
                                Shadow(
                                  color: AppStyles.primary.withOpacity(0.5),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Text(
                    'Готов к броску',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppStyles.primary.withOpacity(0.7),
                    ),
                  ),
                const SizedBox(height: 10),
                if (has)
                  _buildBreakdown(
                      diceSum, modifier, rolls, secondary, textColor)
                else
                  Text(
                    'Выбери куб, количество и модификатор.',
                    style: TextStyle(
                      color: secondary,
                      fontSize: 13,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: (has && rolls.contains(20) && diceLabel.contains('d20'))
                    ? [
                        AppStyles.success.withOpacity(isDark ? 0.4 : 0.3),
                        AppStyles.success.withOpacity(isDark ? 0.3 : 0.2),
                      ]
                    : (has && rolls.contains(1) && diceLabel.contains('d20'))
                        ? [
                            AppStyles.error.withOpacity(isDark ? 0.4 : 0.3),
                            AppStyles.error.withOpacity(isDark ? 0.3 : 0.2),
                          ]
                        : [
                            AppStyles.primary.withOpacity(isDark ? 0.4 : 0.3),
                            AppStyles.primary.withOpacity(isDark ? 0.3 : 0.2),
                          ],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: (has && rolls.contains(20) && diceLabel.contains('d20'))
                    ? AppStyles.success.withOpacity(0.5)
                    : (has && rolls.contains(1) && diceLabel.contains('d20'))
                        ? AppStyles.error.withOpacity(0.5)
                        : AppStyles.primary.withOpacity(0.5),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color:
                      ((has && rolls.contains(20) && diceLabel.contains('d20'))
                              ? AppStyles.success
                              : (has &&
                                      rolls.contains(1) &&
                                      diceLabel.contains('d20'))
                                  ? AppStyles.error
                                  : AppStyles.primary)
                          .withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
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
                      ? AppStyles.error
                      : AppStyles.primary,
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
    Color secondary,
    Color textColor,
  ) {
    if (modifier == 0) {
      return Text(
        rolls.length == 1
            ? 'Выпало: ${rolls.first}'
            : 'Выпало: ${rolls.join(', ')} (${diceSum})',
        style: TextStyle(color: secondary, fontSize: 13),
      );
    }

    final modStr = modifier > 0 ? '+$modifier' : '$modifier';
    final modColor = modifier > 0
        ? AppStyles.success.withOpacity(0.8)
        : AppStyles.error.withOpacity(0.8);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Flexible(
          child: Text(
            rolls.length == 1
                ? '${rolls.first}'
                : '${rolls.join(' + ')} = $diceSum',
            style: TextStyle(color: secondary, fontSize: 13),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Text(
          ' $modStr',
          style: TextStyle(
            color: modColor,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
