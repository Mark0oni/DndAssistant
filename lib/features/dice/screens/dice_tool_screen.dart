import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/theme_provider.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/section_toolbar.dart';
import '../widgets/dice_roller_card.dart';
import '../../../core/constants/app_strings.dart';

/// Экран вкладки «Кости»: заголовок общий в [HomeScreen], здесь блок с описанием и бросками
class DiceToolScreen extends StatefulWidget {
  const DiceToolScreen({super.key});

  @override
  State<DiceToolScreen> createState() => _DiceToolScreenState();
}

class _DiceToolScreenState extends State<DiceToolScreen> {
  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    return SafeArea(
      child: SingleChildScrollView(
        padding: AppStyles.paddingScreen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionToolbar(
              title: AppStrings.diceToolSubtitle,
              subtitle: AppStrings.diceScreenSectionHint,
              icon: Icons.casino,
              isDark: isDark,
            ),
            AppSpacing.gap12,
            DiceRollerCard(isDark: isDark),
          ],
        ),
      ),
    );
  }
}
