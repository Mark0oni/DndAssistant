import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/theme_provider.dart';
import '../../../core/theme/app_styles.dart';
import '../../game_tools/widgets/game_tool_scaffold.dart';
import '../widgets/dice_roller_card.dart';

class DiceToolScreen extends StatelessWidget {
  const DiceToolScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    return GameToolScaffold(
      title: 'Кости',
      body: SingleChildScrollView(
        padding: AppStyles.paddingScreen,
        child: DiceRollerCard(isDark: isDark),
      ),
    );
  }
}

