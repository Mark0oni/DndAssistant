import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/character_creation_sheet_styles.dart';

/// Серый неяркий знак «?» у заголовка секции формы персонажа
class CharacterCreationTheoryHelpButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String tooltipLabel;
  final bool isDark;

  const CharacterCreationTheoryHelpButton({
    super.key,
    required this.onPressed,
    required this.tooltipLabel,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltipLabel,
      child: Semantics(
        button: true,
        label:
            '${AppStrings.characterCreationTheoryHelpSemanticsHint}: $tooltipLabel',
        child: IconButton(
          onPressed: onPressed,
          style: CharacterCreationSheetStyles.helpIconButtonStyle(isDark),
          iconSize: CharacterCreationSheetStyles.helpIconSize,
          icon: Icon(
            Icons.help_outline_rounded,
            color: CharacterCreationSheetStyles.mutedHelpIconColor(isDark),
          ),
        ),
      ),
    );
  }
}
