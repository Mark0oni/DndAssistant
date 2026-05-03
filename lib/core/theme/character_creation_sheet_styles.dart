import 'package:flutter/material.dart';

import 'app_styles.dart';

/// Визуальные константы для листа теории создания персонажа и кнопки «?»
class CharacterCreationSheetStyles {
  CharacterCreationSheetStyles._();

  /// Доля высоты экрана под лист (как у профиля друга)
  static const double sheetMaxHeightFraction = 0.82;

  /// Цвет иконки «?» у заголовка секции
  static Color mutedHelpIconColor(bool isDark) => AppStyles.textTertiary(isDark);

  /// Размер иконки подсказки
  static const double helpIconSize = 22;

  /// Ужимаем кнопку, чтобы не отнимать место у заголовка
  static ButtonStyle helpIconButtonStyle(bool isDark) {
    return IconButton.styleFrom(
      foregroundColor: mutedHelpIconColor(isDark),
      visualDensity: VisualDensity.compact,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: EdgeInsets.zero,
      minimumSize: const Size(36, 36),
    );
  }
}
