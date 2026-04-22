import 'package:flutter/material.dart';

/// Токены радиусов скругления.
///
/// Режим strict: три радиуса + «таблетка» (pill).
class AppRadii {
  AppRadii._();

  static const double small = 12.0;
  static const double medium = 16.0;
  static const double large = 20.0;
  static const double pill = 999.0;

  static BorderRadius get smallRadius => BorderRadius.circular(small);
  static BorderRadius get mediumRadius => BorderRadius.circular(medium);
  static BorderRadius get largeRadius => BorderRadius.circular(large);
  static BorderRadius get pillRadius => BorderRadius.circular(pill);
}

