import 'package:flutter/material.dart';

/// Семантические цвета дизайн-системы приложения
/// 
/// Роли: поверхность, текст, обводка, акцент, статусы — без привязки к конкретным виджетам
class AppColors {
  AppColors._();

  // Бренд / акцент
  static const primary = Color.fromARGB(255, 178, 13, 13);

  /// Чуть более светлый красный для акцентов на тёмном фоне (иконки, бейджи)
  static const primaryAccentDark = Color(0xFFE05252);

  /// Акцент UI: в светлой теме — [primary], в тёмной — [primaryAccentDark]
  static Color primaryAccent(bool isDark) =>
      isDark ? primaryAccentDark : primary;

  /// Золотой акцент UI на светлом пергаменте — «старинное» золото, без кислотного жёлтого
  static const goldLight = Color(0xFFC79A2A);

  /// Золотой акцент UI на тёмном фоне — насыщеннее и светлее, чем песочный #E4C978,
  /// чтобы иконки и текст избранного читались как «живое» золото на charcoal
  static const goldDark = Color(0xFFFFD45C);

  /// Тон золота в зависимости от темы (для избранного, костей в журнале и т.д.)
  static Color goldTone(bool isDark) => isDark ? goldDark : goldLight;

  /// Предупреждения на светлой теме — янтарь потемнее, отчётливо отделяется от [goldLight]
  static const warningLight = Color(0xFFB0771A);

  /// Предупреждения на тёмной теме — сочный, но не «канареечный» янтарь
  static const warningDark = Color(0xFFF4B54A);

  static Color warningTone(bool isDark) => isDark ? warningDark : warningLight;

  /// Акцент вкладки «Кампании» и сессионных экранов: мёд / тёплое золото (вместо чисто оранжевого #FFA14A)
  static const campaignAccentLight = Color(0xFFC8962E);
  static const campaignAccentDark = Color(0xFFE8B85A);

  static Color campaignAccent(bool isDark) =>
      isDark ? campaignAccentDark : campaignAccentLight;

  /// Акцент режима «Повествование»
  static Color narrationAccent(bool isDark) => campaignAccent(isDark);

  /// Акцент режима «Действия» — основной красный бренда
  static Color actionsAccent(bool isDark) => primaryAccent(isDark);

  /// Акцент режима «Битва» — янтарь (боевой, заметный, но в палитре приложения)
  static Color battleAccent(bool isDark) => warningTone(isDark);

  /// Соответствие [Color] одному из оттенков золота (для обратной совместимости в виджетах)
  static bool matchesGoldTone(Color c) => c == goldLight || c == goldDark;

  static bool matchesWarningTone(Color c) => c == warningLight || c == warningDark;

  /// Более тёмная бронза для вторичных акцентов (бейджи и т.п.)
  static const bronze = Color(0xFF9A6B3F);

  // Фон и поверхности
  static const backgroundLight = Color(0xFFF6F0E3);
  static const backgroundDark = Color(0xFF121212);

  static const cardLight = Color(0xFFFFFBF3);
  static const cardDark = Color(0xFF1E1E1E);

  /// Лёгкие вариации поверхности в светлой теме (наведение, чипы и т.д.)
  static const surfaceLight = Color(0xFFF3F4F6);

  // Текст
  static const textLight = Color(0xFF1A1D29);
  static const textDark = Color(0xFFF5F5F5);

  static const textSecondaryLight = Color(0xFF4B5563);
  static const textSecondaryDark = Color(0xFFB0B0B0);

  static const textTertiaryLight = Color(0xFF6B7280);

  /// Третичный текст на тёмном фоне (подписи, второстепенные подсказки)
  static const textTertiaryDark = Color(0xFF9CA3AF);

  static Color textTertiary(bool isDark) =>
      isDark ? textTertiaryDark : textTertiaryLight;

  // Границы / обводки
  static const borderLight = Color(0xFFD1D5DB);
  /// Обводка на тёмных поверхностях (поля, разделители)
  static const borderDark = Color(0xFF3F3F46);
  static const parchmentStroke = Color(0xFFE3D6BE);

  // Статусы
  static const error = Color(0xFFC92A2A);
  /// Успех на светлом пергаменте — приглушённый зелёный
  static const successLight = Color(0xFF2F6A4A);
  /// Успех в тёмной теме — светлее, чтобы читался на карточках и вложенных плитках
  static const successDark = Color(0xFF5BE49A);
  static Color successTone(bool isDark) =>
      isDark ? successDark : successLight;

  static bool isSuccessColor(Color c) =>
      c == successLight || c == successDark;

  /// Публичная кампания на карточке в списке (голубой акцент)
  static const sessionListingPublicLight = Color(0xFF0277BD);
  static const sessionListingPublicDark = Color(0xFF4FC3F7);

  static Color sessionListingPublicAccent(bool isDark) =>
      isDark ? sessionListingPublicDark : sessionListingPublicLight;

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

  /// Наложение с прозрачностью (лёгкие границы, заливки)
  static Color overlay(bool isDark, double opacity) =>
      (isDark ? white : black).withOpacity(opacity);

  /// Поверхность тоста в тон остальным поверхностям
  static Color toastSurface(bool isDark) =>
      isDark ? const Color(0xFF2A2A2E) : cardLight;
}
