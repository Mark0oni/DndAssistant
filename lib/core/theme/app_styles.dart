import 'package:flutter/material.dart';

class AppStyles {
  // === БАЗОВЫЕ ЦВЕТА ===
  static const primary = Color(0xFF6C5CE7);
  // Улучшенные цвета для светлой темы - более контрастные для лучшей читаемости
  static const backgroundLight = Color(
      0xFFEBEDF0); // Более темный серый фон для лучшего контраста с карточками
  static const backgroundDark = Color(0xFF121212);
  static const cardLight = Color(0xFFFFFFFF); // Чистый белый для карточек
  static const cardDark = Color(0xFF1E1E1E);
  // Улучшенные цвета текста для лучшего контраста и читаемости
  static const textLight =
      Color(0xFF1A1D29); // Более глубокий черный для лучшего контраста
  static const textDark = Color(0xFFF5F5F5);
  static const textSecondaryLight =
      Color(0xFF4B5563); // Более темный серый для лучшей читаемости (gray-600)
  static const textSecondaryDark = Color(0xFFB0B0B0);
  // Дополнительные цвета для светлой темы
  static const textTertiaryLight =
      Color(0xFF6B7280); // Средний серый для вспомогательного текста (gray-500)
  static const borderLight =
      Color(0xFFD1D5DB); // Более заметная граница (gray-300)
  static const surfaceLight = Color(
      0xFFF3F4F6); // Более темная поверхность для hover состояний (gray-100)
  // === ЦВЕТА СТАТУСОВ ===
  static const error = Color(0xFFDC3545); // Красный для ошибок
  static const success = Color(0xFF28A745); // Зеленый для успеха
  static const warning = Color(0xFFFFC107); // Янтарный для предупреждений
  static const info = Color(0xFF17A2B8); // Голубой для информации

  // === АКЦЕНТНЫЕ ЦВЕТА ===
  static const gold = Color(0xFFD4AF37); // Золотой для уровней и наград
  static const bronze =
      Color(0xFFCD7F32); // Бронзовый для нейтральных элементов
  static const steel = Color(0xFF71797E); // Стальной для вторичных элементов
  static const darkBlue = Color(0xFF1E3A8A); // Темно-синий для информации

  // === БАЗОВЫЕ ЦВЕТА ===
  static const transparent = Colors.transparent;
  static const white = Colors.white;
  static const black = Colors.black;

  // Устаревшие, но оставляем для обратной совместимости
  static const green = success;
  static const orange = warning;
  static const iconBackgroundLight =
      Color(0xFFEEF2FF); // Более мягкий фиолетовый оттенок

  // === ДИНАМИЧЕСКИЕ ЦВЕТА ===
  static Color themeIconColor(bool isDark) =>
      isDark ? Colors.yellow : Colors.grey.shade800;

  static Color overlayColor(bool isDark, double opacity) =>
      (isDark ? white : black).withOpacity(opacity);

  static Color greyShade(int shade) => Colors.grey[shade] ?? Colors.grey;
  static Color background(bool isDark) =>
      isDark ? const Color.fromARGB(255, 18, 18, 18) : backgroundLight;
  static Color card(bool isDark) => isDark ? cardDark : cardLight;
  static Color text(bool isDark) => isDark ? textDark : textLight;
  static Color textSecondary(bool isDark) =>
      isDark ? textSecondaryDark : textSecondaryLight;

  // === ТЕКСТОВЫЕ СТИЛИ ===
  static TextStyle titleLarge(bool isDark) => const TextStyle(
        fontSize: 40,
        fontWeight: FontWeight.bold,
        color: primary,
      );

  static TextStyle titleMedium(bool isDark) => TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: text(isDark),
      );

  static TextStyle body(bool isDark) => TextStyle(
        fontSize: 16,
        color: text(isDark),
      );

  static TextStyle bodySecondary(bool isDark) => TextStyle(
        fontSize: 16,
        color: textSecondary(isDark),
      );

  static TextStyle bodySmall(bool isDark) => TextStyle(
        fontSize: 14,
        color: textSecondary(isDark),
      );

  static TextStyle caption(bool isDark) => TextStyle(
        fontSize: 12,
        color: textSecondary(isDark),
      );

  static TextStyle titleLargeBold(bool isDark) => TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w900,
        color: const Color(0xFF6C5CE7),
      );

  static TextStyle captionBold(bool isDark) => TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        color: textSecondary(isDark),
      );

  static TextStyle dialogSubtitleStyle(bool isDark) => TextStyle(
        fontSize: 13,
        color: white.withOpacity(0.9),
      );

  static TextStyle titleExtraLarge(bool isDark) => TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w900,
        color: primary,
      );

  static TextStyle bodySmallSemiBold(bool isDark) => TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: textSecondary(isDark),
      );

  static TextStyle badgeText(bool isDark) => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w800,
        color: text(isDark),
      );

  static TextStyle characterInitial(bool isDark) => TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w900,
        color: primary,
      );

  static TextStyle characterNameSmall(bool isDark) => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w900,
        color: primary,
      );

  static TextStyle valueLarge(bool isDark) => TextStyle(
        fontSize: 48,
        fontWeight: FontWeight.w900,
        color: text(isDark),
      );

  static TextStyle bodyMediumBold(bool isDark) => TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: text(isDark),
      );

  static TextStyle bodySmallBold(bool isDark) => TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        color: textSecondary(isDark),
      );

  static TextStyle badge(bool isDark) => TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: white,
      );

  static TextStyle dialogTitle(bool isDark) => const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w900,
        color: white,
      );

  static TextStyle dialogSubtitle(bool isDark) => const TextStyle(
        fontSize: 13,
        color: white,
      );

  static TextStyle roleCardTitle(
          bool isDark, bool isSelected, bool isRequired) =>
      TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        color: isRequired
            ? warning
            : isSelected
                ? white
                : text(isDark),
      );

  static TextStyle roleCardDescription(bool isDark, bool isSelected) =>
      TextStyle(
        fontSize: 13,
        color: isSelected ? white.withOpacity(0.9) : textSecondary(isDark),
      );

  static TextStyle appBarTitle(bool isDark) => TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: text(isDark),
      );

  static TextStyle button(bool isDark) => const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      );

  // === ОТСТУПЫ ===
  static const paddingScreen = EdgeInsets.all(24);
  static const paddingLarge = EdgeInsets.all(20);
  static const paddingMedium = EdgeInsets.all(16);
  static const paddingSmall = EdgeInsets.all(12);
  static const paddingTiny = EdgeInsets.all(8);
  static const paddingHorizontalMedium = EdgeInsets.symmetric(horizontal: 12);
  static const paddingHorizontalSmall =
      EdgeInsets.symmetric(horizontal: 12, vertical: 8);
  static const paddingVerticalMedium = EdgeInsets.symmetric(vertical: 14);
  static const spacingSmall = SizedBox(height: 8);
  static const spacingMedium = SizedBox(height: 16);
  static const spacingLarge = SizedBox(height: 32);
  static const spacingWidthSmall = SizedBox(width: 6);
  static const spacingWidthMedium = SizedBox(width: 8);
  static const spacingWidthLarge = SizedBox(width: 12);
  static const spacingWidthXLarge = SizedBox(width: 16);
  static const spacingWidthXXLarge = SizedBox(width: 24);
  static const spacingHeightTiny = SizedBox(height: 4);
  static const spacingHeightSmall = SizedBox(height: 6);
  static const spacingHeightMedium = SizedBox(height: 10);
  static const spacingHeightXLarge = SizedBox(height: 24);
  static const spacingHeightXXLarge = SizedBox(height: 32);
  static const paddingDialog = EdgeInsets.all(24);
  static const paddingDialogContent = EdgeInsets.all(32);
  static const paddingDialogBottom = EdgeInsets.fromLTRB(24, 0, 24, 24);
  static const paddingHorizontalBadge =
      EdgeInsets.symmetric(horizontal: 14, vertical: 8);
  static const paddingBadgeSmall =
      EdgeInsets.symmetric(horizontal: 10, vertical: 5);

  // === РАЗМЕРЫ И РАДИУСЫ ===
  static const double borderRadiusSmall = 12.0;
  static const double borderRadiusMedium = 16.0;
  static const double borderRadiusLarge = 20.0;
  static const double borderRadiusXLarge = 24.0;
  static const double borderRadiusRound = 28.0;
  static const double borderRadiusPill = 999.0; // For pill-shaped badges

  static BorderRadius get borderRadiusSmallValue =>
      BorderRadius.circular(borderRadiusSmall);
  static BorderRadius get borderRadiusMediumValue =>
      BorderRadius.circular(borderRadiusMedium);
  static BorderRadius get borderRadiusLargeValue =>
      BorderRadius.circular(borderRadiusLarge);
  static BorderRadius get borderRadiusXLargeValue =>
      BorderRadius.circular(borderRadiusXLarge);
  static BorderRadius get borderRadiusRoundValue =>
      BorderRadius.circular(borderRadiusRound);
  static BorderRadius get borderRadiusPillValue =>
      BorderRadius.circular(borderRadiusPill);

  // === КНОПКИ ===
  // Внутренние функции для создания стилей с учетом темы
  static ButtonStyle _buttonPrimaryStyle(bool isDark) =>
      ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: white,
        elevation: isDark ? 2 : 0, // Убираем elevation для светлой темы
        shadowColor: isDark ? Colors.black : primary.withOpacity(0.3),
        shape: RoundedRectangleBorder(borderRadius: borderRadiusMediumValue),
        padding: const EdgeInsets.symmetric(vertical: 16),
        textStyle: button(isDark),
        // Состояния для Material 3
        disabledBackgroundColor:
            isDark ? Colors.grey.shade800 : Colors.grey.shade300,
        disabledForegroundColor:
            isDark ? Colors.grey.shade600 : Colors.grey.shade600,
      );

  // Статические геттеры для обратной совместимости (используют светлую тему)
  static ButtonStyle get buttonPrimary => _buttonPrimaryStyle(false);

  static ButtonStyle get buttonPrimaryRound => ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: white,
        shape: RoundedRectangleBorder(borderRadius: borderRadiusRoundValue),
        padding: const EdgeInsets.symmetric(vertical: 16),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      );

  static ButtonStyle _buttonOutlinedStyle(bool isDark) =>
      OutlinedButton.styleFrom(
        side: BorderSide(
          color: primary,
          width: 1.5,
        ),
        foregroundColor: primary,
        shape: RoundedRectangleBorder(borderRadius: borderRadiusMediumValue),
        padding: const EdgeInsets.symmetric(vertical: 16),
        textStyle: button(isDark).copyWith(color: primary),
        disabledForegroundColor:
            isDark ? Colors.grey.shade600 : Colors.grey.shade400,
      );

  // Статический геттер для обратной совместимости (использует светлую тему)
  static ButtonStyle get buttonOutlined => _buttonOutlinedStyle(false);

  // === ПОЛЯ ВВОДА ===
  static InputDecoration inputDecoration(bool isDark) => InputDecoration(
        filled: true,
        fillColor: isDark ? card(isDark) : cardLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark ? Colors.grey.shade700 : borderLight,
            width: 1.5,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark ? Colors.grey.shade700 : borderLight,
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: primary, width: 2.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: error,
            width: 1.5,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: error, width: 2.5),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark ? Colors.grey.shade800 : borderLight.withOpacity(0.5),
            width: 1.5,
          ),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      );

  // === ТЕНИ ===
  // Улучшенные тени для светлой темы - более выраженные для лучшего контраста
  static BoxShadow cardShadowLight = BoxShadow(
    color: const Color(0xFF1A1D29).withOpacity(0.12), // Более выраженная тень
    blurRadius: 24,
    spreadRadius: 0,
    offset: const Offset(0, 4),
  );

  static BoxShadow cardShadowDark = BoxShadow(
    color: Colors.black.withOpacity(0.3),
    blurRadius: 24,
    spreadRadius: 0,
    offset: const Offset(0, 4),
  );

  static BoxShadow cardShadow(bool isDark) =>
      isDark ? cardShadowDark : cardShadowLight;

  static List<BoxShadow> standardShadow(bool isDark) => [cardShadow(isDark)];

  static List<BoxShadow> primaryShadow(bool isDark) => [
        BoxShadow(
          color: primary.withOpacity(isDark ? 0.3 : 0.25),
          blurRadius: 20,
          spreadRadius: 0,
          offset: const Offset(0, 4),
        ),
      ];

  // Более выраженная тень для карточек в светлой теме
  static List<BoxShadow> get lightCardShadow => [
        BoxShadow(
          color: const Color(0xFF1A1D29).withOpacity(0.1),
          blurRadius: 12,
          spreadRadius: 0,
          offset: const Offset(0, 2),
        ),
      ];

  // Статические геттеры для обратной совместимости (используют светлую тему)
  static List<BoxShadow> get standardShadowStatic => standardShadow(false);
  static List<BoxShadow> get primaryShadowStatic => primaryShadow(false);

  // === ТЕМА ПРИЛОЖЕНИЯ ===
  static ThemeData getTheme(bool isDark) {
    final colorScheme = ColorScheme(
      brightness: isDark ? Brightness.dark : Brightness.light,
      primary: primary,
      onPrimary: white,
      secondary: primary.withOpacity(0.8),
      onSecondary: white,
      tertiary: gold,
      onTertiary: white,
      error: error,
      onError: white,
      surface: card(isDark),
      onSurface: text(isDark),
      surfaceContainerHighest: isDark ? Colors.grey.shade800 : surfaceLight,
      outline: isDark ? Colors.grey.shade700 : borderLight,
      outlineVariant:
          isDark ? Colors.grey.shade800 : borderLight.withOpacity(0.5),
      shadow: isDark ? Colors.black : const Color(0xFF1A1D29).withOpacity(0.12),
      scrim: isDark
          ? Colors.black.withOpacity(0.5)
          : Colors.black.withOpacity(0.3),
      inverseSurface: isDark ? cardLight : cardDark,
      onInverseSurface: isDark ? textLight : textDark,
      inversePrimary: primary.withOpacity(0.2),
      surfaceTint: primary,
    );

    return ThemeData(
      primaryColor: primary,
      scaffoldBackgroundColor: background(isDark),
      brightness: isDark ? Brightness.dark : Brightness.light,
      useMaterial3: true,
      colorScheme: colorScheme,
      appBarTheme: AppBarTheme(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        shadowColor: isDark
            ? Colors.black.withOpacity(0.5)
            : Colors.black.withOpacity(0.1),
        titleTextStyle: titleMedium(isDark).copyWith(
          color: Colors.white,
          fontSize: 28,
          fontWeight: FontWeight.w900,
          shadows: [
            Shadow(
              color: Colors.black.withOpacity(isDark ? 0.5 : 0.2),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
      ),
      cardTheme: CardThemeData(
        color: card(isDark),
        elevation: isDark
            ? 0
            : 2, // Увеличенная elevation для лучшей видимости карточек
        shadowColor: isDark
            ? Colors.black.withOpacity(0.5)
            : const Color(0xFF1A1D29)
                .withOpacity(0.12), // Более выраженная тень
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: isDark ? Colors.grey.shade800 : borderLight,
        thickness: 1,
        space: 1,
      ),
      dividerColor: isDark ? Colors.grey.shade800 : borderLight,
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: _buttonPrimaryStyle(isDark),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: _buttonOutlinedStyle(isDark),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? card(isDark) : cardLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark ? Colors.grey.shade700 : borderLight,
            width: 1.5,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark ? Colors.grey.shade700 : borderLight,
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: primary, width: 2.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: error,
            width: 1.5,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: error, width: 2.5),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark ? Colors.grey.shade800 : borderLight.withOpacity(0.5),
            width: 1.5,
          ),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: card(isDark),
        selectedItemColor: primary,
        unselectedItemColor: textSecondary(isDark),
        elevation: isDark ? 8 : 4, // Добавляем elevation для светлой темы
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 12,
        ),
        type: BottomNavigationBarType.fixed,
      ),
      textTheme: TextTheme(
        displayLarge: titleLarge(isDark),
        titleMedium: titleMedium(isDark),
        bodyMedium: body(isDark),
        bodySmall: bodySecondary(isDark),
        labelLarge: button(isDark),
      ),
      // Дополнительные настройки для светлой темы
      splashColor:
          isDark ? Colors.white.withOpacity(0.1) : primary.withOpacity(0.1),
      highlightColor:
          isDark ? Colors.white.withOpacity(0.05) : primary.withOpacity(0.05),
      focusColor: primary.withOpacity(0.2),
      hoverColor: isDark ? Colors.white.withOpacity(0.05) : surfaceLight,
      // Настройки для IconTheme
      iconTheme: IconThemeData(
        color: isDark ? textDark : textLight,
        size: 24,
      ),
      // Настройки для ChipTheme
      chipTheme: ChipThemeData(
        backgroundColor: isDark ? Colors.grey.shade800 : surfaceLight,
        deleteIconColor: textSecondary(isDark),
        labelStyle: bodySmall(isDark),
      ),
    );
  }
}
