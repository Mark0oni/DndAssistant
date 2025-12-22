import 'package:flutter/material.dart';

class AppStyles {
  // === БАЗОВЫЕ ЦВЕТА ===
  static const primary = Color(0xFF6C5CE7);
  static const backgroundLight = Color(0xFFF8F9FA);
  static const backgroundDark = Color(0xFF2f2f2f);
  static const cardLight = Colors.white;
  static const cardDark = Color(0xFF2f2f2f);
  static const textLight = Color(0xFF2f2f2f);
  static const textDark = Color(0xFFE0E0E0);
  static const textSecondaryLight = Color.fromARGB(255, 73, 73, 73);
  static const textSecondaryDark = Color(0xFFB0BEC5);
  static const error = Colors.red;

  // === ДИНАМИЧЕСКИЕ ЦВЕТА ===
  static Color background(bool isDark) =>
      isDark ? const Color(0xFF2f2f2f) : backgroundLight;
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

  static TextStyle button(bool isDark) => const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      );

  // === ОТСТУПЫ ===
  static const paddingScreen = EdgeInsets.all(24);
  static const spacingSmall = SizedBox(height: 8);
  static const spacingMedium = SizedBox(height: 16);
  static const spacingLarge = SizedBox(height: 32);

  // === КНОПКИ ===
  static final buttonPrimary = ElevatedButton.styleFrom(
    backgroundColor: primary,
    foregroundColor: Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    padding: const EdgeInsets.symmetric(vertical: 16),
    textStyle: button(false),
  );

  static final buttonOutlined = OutlinedButton.styleFrom(
    side: const BorderSide(color: primary),
    foregroundColor: primary,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    padding: const EdgeInsets.symmetric(vertical: 16),
    textStyle: button(false).copyWith(color: primary),
  );

  // === ПОЛЯ ВВОДА ===
  static InputDecoration inputDecoration(bool isDark) => InputDecoration(
        filled: true,
        fillColor: card(isDark),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade400),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade400),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      );

  // === ТЕНИ ===
  static final cardShadow = BoxShadow(
    color: Colors.black.withOpacity(0.05),
    blurRadius: 10,
    offset: const Offset(0, 4),
  );

  // === ТЕМА ПРИЛОЖЕНИЯ ===
  static ThemeData getTheme(bool isDark) => ThemeData(
        primaryColor: primary,
        scaffoldBackgroundColor: background(isDark),
        brightness: isDark ? Brightness.dark : Brightness.light,
        useMaterial3: true,
        appBarTheme: AppBarTheme(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: titleMedium(isDark).copyWith(color: Colors.white),
        ),
        cardTheme: CardThemeData(
          color: card(isDark),
          elevation: 2,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(style: buttonPrimary),
        outlinedButtonTheme: OutlinedButtonThemeData(style: buttonOutlined),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: card(isDark),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: card(isDark),
          selectedItemColor: primary,
          unselectedItemColor: textSecondary(isDark),
        ),
        textTheme: TextTheme(
          displayLarge: titleLarge(isDark),
          titleMedium: titleMedium(isDark),
          bodyMedium: body(isDark),
          bodySmall: bodySecondary(isDark),
        ),
      );
}
