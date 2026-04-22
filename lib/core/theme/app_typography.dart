import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Токены типографики (декоративные тени у текста по умолчанию выключены).
class AppTypography {
  AppTypography._();

  static TextStyle titleLarge(bool isDark) => TextStyle(
        fontSize: 40,
        fontWeight: FontWeight.bold,
        color: isDark ? AppColors.text(isDark) : AppColors.primaryAccent(false),
      );

  /// Заголовки экранов и секций: в тёмной теме максимальная читаемость без «красного полотна».
  static TextStyle titleMedium(bool isDark) => TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        color: AppColors.text(isDark),
        height: 1.2,
      );

  static TextStyle body(bool isDark) => TextStyle(
        fontSize: 16,
        color: AppColors.text(isDark),
        height: 1.35,
      );

  static TextStyle bodySecondary(bool isDark) => TextStyle(
        fontSize: 16,
        color: AppColors.textSecondary(isDark),
        height: 1.35,
      );

  static TextStyle bodySmall(bool isDark) => TextStyle(
        fontSize: 14,
        color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight,
        height: 1.35,
      );

  static TextStyle caption(bool isDark) => TextStyle(
        fontSize: 12,
        color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight,
        height: 1.3,
      );

  static TextStyle button(bool isDark) => const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      );

  static TextStyle bodyMediumBold(bool isDark) => TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.text(isDark),
      );

  static TextStyle bodySmallSemiBold(bool isDark) => TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color:
            isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
        height: 1.3,
      );

  static TextStyle appBarTitle(bool isDark) => TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: AppColors.text(isDark),
      );
}

