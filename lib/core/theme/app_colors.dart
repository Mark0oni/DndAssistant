import 'package:flutter/material.dart';

/// Семантические цвета дизайн-системы приложения.
///
/// Роли: поверхность, текст, обводка, акцент, статусы — без привязки к конкретным виджетам.
class AppColors {
  AppColors._();

  // Бренд / акцент
  static const primary = Color.fromARGB(255, 178, 13, 13);

  /// Чуть более светлый красный для акцентов на тёмном фоне (иконки, бейджи).
  static const primaryAccentDark = Color(0xFFE05252);

  /// Акцент UI: в светлой теме — [primary], в тёмной — [primaryAccentDark].
  static Color primaryAccent(bool isDark) =>
      isDark ? primaryAccentDark : primary;

  /// Бронзово-золотой акцент (тёплый, с уходом в коричневый).
  static const gold = Color.fromARGB(255, 222, 160, 68);

  /// Более тёмная бронза для вторичных акцентов (бейджи и т.п.).
  static const bronze = Color(0xFF9A6B3F);

  // Фон и поверхности
  static const backgroundLight = Color(0xFFF6F0E3);
  static const backgroundDark = Color(0xFF121212);

  static const cardLight = Color(0xFFFFFBF3);
  static const cardDark = Color(0xFF1E1E1E);

  /// Лёгкие вариации поверхности в светлой теме (наведение, чипы и т.д.).
  static const surfaceLight = Color(0xFFF3F4F6);

  // Текст
  static const textLight = Color(0xFF1A1D29);
  static const textDark = Color(0xFFF5F5F5);

  static const textSecondaryLight = Color(0xFF4B5563);
  static const textSecondaryDark = Color(0xFFB0B0B0);

  static const textTertiaryLight = Color(0xFF6B7280);

  /// Третичный текст на тёмном фоне (подписи, второстепенные подсказки).
  static const textTertiaryDark = Color(0xFF9CA3AF);

  static Color textTertiary(bool isDark) =>
      isDark ? textTertiaryDark : textTertiaryLight;

  // Границы / обводки
  static const borderLight = Color(0xFFD1D5DB);
  /// Обводка на тёмных поверхностях (поля, разделители).
  static const borderDark = Color(0xFF3F3F46);
  static const parchmentStroke = Color(0xFFE3D6BE);

  // Статусы
  static const error = Color(0xFFC92A2A);
  static const success = Color(0xFF2F6A4A);
  static const warning = Color(0xFFC9A24A);
  static const info = Color(0xFF17A2B8);

  // Нейтральные
  static const transparent = Colors.transparent;
  static const white = Colors.white;
  static const black = Colors.black;

  // Производные хелперы
  static Color background(bool isDark) =>
      isDark ? backgroundDark : backgroundLight;
  static Color card(bool isDark) => isDark ? cardDark : cardLight;
  static Color text(bool isDark) => isDark ? textDark : textLight;
  static Color textSecondary(bool isDark) =>
      isDark ? textSecondaryDark : textSecondaryLight;

  /// Наложение с прозрачностью (лёгкие границы, заливки).
  static Color overlay(bool isDark, double opacity) =>
      (isDark ? white : black).withOpacity(opacity);

  /// Поверхность тоста в тон остальным поверхностям.
  static Color toastSurface(bool isDark) =>
      isDark ? const Color(0xFF2A2A2E) : cardLight;
}
