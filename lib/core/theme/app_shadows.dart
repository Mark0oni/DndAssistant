import 'package:flutter/material.dart';

/// Токены теней
class AppShadows {
  AppShadows._();

  static const BoxShadow none = BoxShadow(
    color: Color(0x00000000),
    blurRadius: 0,
    spreadRadius: 0,
    offset: Offset.zero,
  );

  /// Очень мягкая тёплая тень — отделяет карточку от пергаментного фона в светлой теме
  static final BoxShadow cardLight = BoxShadow(
    color: const Color(0xFF4A3F32).withOpacity(0.09),
    blurRadius: 12,
    spreadRadius: 0,
    offset: const Offset(0, 3),
  );

  /// Лёгкая тень карточки в тёмной теме (отделение от фона без «грязи»)
  static final BoxShadow cardDark = BoxShadow(
    color: Colors.black.withOpacity(0.42),
    blurRadius: 14,
    spreadRadius: 0,
    offset: const Offset(0, 5),
  );

  static List<BoxShadow> card(bool isDark) =>
      isDark ? <BoxShadow>[cardDark] : <BoxShadow>[cardLight];

  static List<BoxShadow> standard(bool isDark) => const <BoxShadow>[];

  static List<BoxShadow> primary(bool isDark) => const <BoxShadow>[];
}
