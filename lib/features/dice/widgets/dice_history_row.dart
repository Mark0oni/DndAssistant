import 'package:flutter/material.dart';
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
    final mod = entry.modifier;
    final modStr = mod == 0 ? '' : (mod > 0 ? '+$mod' : '$mod');
    final diceSum = entry.rolls.fold<int>(0, (sum, v) => sum + v);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              (isDark ? Colors.white : Colors.black).withOpacity(0.12),
              (isDark ? Colors.white : Colors.black).withOpacity(0.06),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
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
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppStyles.primary.withOpacity(isDark ? 0.3 : 0.2),
                    AppStyles.primary.withOpacity(isDark ? 0.2 : 0.12),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppStyles.primary.withOpacity(0.3),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppStyles.primary.withOpacity(0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                Icons.casino,
                color: AppStyles.primary,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${entry.count}d${entry.sides}$modStr',
                    style: AppStyles.body(isDark).copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  _buildHistoryBreakdown(diceSum, mod, entry.rolls, secondary),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppStyles.success.withOpacity(isDark ? 0.25 : 0.18),
                    AppStyles.success.withOpacity(isDark ? 0.15 : 0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: AppStyles.success.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Text(
                '${entry.total}',
                style: TextStyle(
                  fontSize: 16,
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
    Color secondary,
  ) {
    if (modifier == 0) {
      if (rolls.length == 1) {
        return Text(
          '${rolls.first}',
          style: TextStyle(fontSize: 12, color: secondary),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        );
      }
      return Text(
        '${rolls.join(', ')} = $diceSum',
        style: TextStyle(fontSize: 12, color: secondary),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    final modStr = modifier > 0 ? '+$modifier' : '$modifier';
    final modColor = modifier > 0
        ? AppStyles.success.withOpacity(0.8)
        : AppStyles.error.withOpacity(0.8);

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
            style: TextStyle(fontSize: 12, color: secondary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Text(
          ' $modStr',
          style: TextStyle(
            fontSize: 12,
            color: modColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

