// lib/styles/app_styles.dart
import 'package:flutter/material.dart';

class AppStyles {
  // === ЦВЕТА ===
  static const primary = Color(0xFF6C5CE7);
  static const background = Color(0xFFF8F9FA);
  static const card = Colors.white;
  static const text = Color(0xFF2D3436);
  static const textSecondary = Color(0xFF636E72);
  static const error = Colors.red;

  // === ТЕКСТОВЫЕ СТИЛИ ===
  static const titleLarge = TextStyle(
    fontSize: 40,
    fontWeight: FontWeight.bold,
    color: primary,
  );
  static const titleMedium = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: text,
  );
  static const body = TextStyle(fontSize: 16, color: text);
  static const bodySecondary = TextStyle(fontSize: 16, color: textSecondary);
  static const button = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  // === ОТСТУПЫ ===
  static const padding = EdgeInsets.all(24);
  static const spacing = SizedBox(height: 16);
  static const spacingLarge = SizedBox(height: 32);
  static const spacingXL = SizedBox(height: 60);

  // === КНОПКИ ===
  static final buttonPrimary = ElevatedButton.styleFrom(
    backgroundColor: primary,
    foregroundColor: Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    padding: const EdgeInsets.symmetric(vertical: 16),
    textStyle: button,
  );

  static final buttonOutlined = OutlinedButton.styleFrom(
    side: const BorderSide(color: primary),
    foregroundColor: primary,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    padding: const EdgeInsets.symmetric(vertical: 16),
    textStyle: button.copyWith(color: primary),
  );

  // === ПОЛЯ ВВОДА — С РАМКОЙ ===
  static final inputDecoration = InputDecoration(
    filled: true,
    fillColor: card,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Colors.grey, width: 1),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Colors.grey, width: 1),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: primary, width: 2),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
  );

  // === ТЕНИ ===
  static final cardShadow = BoxShadow(
    color: Colors.black.withOpacity(0.05),
    blurRadius: 10,
    offset: const Offset(0, 4),
  );

  // === ТЕМА ПРИЛОЖЕНИЯ ===
  static ThemeData theme = ThemeData(
    primaryColor: primary,
    scaffoldBackgroundColor: background,
    useMaterial3: true,
    appBarTheme: const AppBarTheme(
      backgroundColor: primary,
      foregroundColor: Colors.white,
      elevation: 0,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(style: buttonPrimary),
    outlinedButtonTheme: OutlinedButtonThemeData(style: buttonOutlined),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: card,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    ),
  );
}
