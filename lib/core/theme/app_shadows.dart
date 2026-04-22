import 'package:flutter/material.dart';

/// Токены теней (декоративные тени отключены по всему приложению).
class AppShadows {
  AppShadows._();

  static const BoxShadow none = BoxShadow(
    color: Color(0x00000000),
    blurRadius: 0,
    spreadRadius: 0,
    offset: Offset.zero,
  );

  static BoxShadow cardLight = none;

  /// Лёгкая тень карточки в тёмной теме (отделение от фона без «грязи»).
  static final BoxShadow cardDark = BoxShadow(
    color: Colors.black.withOpacity(0.42),
    blurRadius: 14,
    spreadRadius: 0,
    offset: const Offset(0, 5),
  );

  static List<BoxShadow> card(bool isDark) =>
      isDark ? <BoxShadow>[cardDark] : const <BoxShadow>[];

  static List<BoxShadow> standard(bool isDark) => const <BoxShadow>[];

  static List<BoxShadow> primary(bool isDark) => const <BoxShadow>[];
}
