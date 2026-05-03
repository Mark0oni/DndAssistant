import 'package:flutter/material.dart';

/// Токены радиусов скругления
/// 
/// Режим strict: три радиуса + «таблетка» (pill)
class AppRadii {
  AppRadii._();

  /// Малый радиус
  static const double small = 12.0;

  /// Средний радиус
  static const double medium = 16.0;

  /// Большой радиус
  static const double large = 20.0;

  /// Таблетка
  static const double pill = 999.0;

  /// Малый радиус
  static BorderRadius get smallRadius => BorderRadius.circular(small);

  /// Средний радиус
  static BorderRadius get mediumRadius => BorderRadius.circular(medium);

  /// Большой радиус
  static BorderRadius get largeRadius => BorderRadius.circular(large);

  /// Таблетка
  static BorderRadius get pillRadius => BorderRadius.circular(pill);
}
