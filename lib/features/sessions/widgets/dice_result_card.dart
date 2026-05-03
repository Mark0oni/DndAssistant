import 'package:flutter/material.dart';
import '../../../core/constants/app_strings.dart';

class SessionDiceResultCard extends StatelessWidget {
  final String formula;
  final int total;
  final List<int> rolls;

  const SessionDiceResultCard({
    super.key,
    required this.formula,
    required this.total,
    required this.rolls,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.casino_outlined),
        title: Text('$formula = $total'),
        subtitle: Text(
          AppStrings.diceRollsLabel.replaceAll('{rolls}', rolls.join(', ')),
        ),
      ),
    );
  }
}
