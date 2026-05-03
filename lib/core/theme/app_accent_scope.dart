import 'package:flutter/material.dart';

import 'app_styles.dart';

/// Контекстный акцент для экранов
/// 
/// По умолчанию акцент НЕ переопределяется, чтобы не разъезжалась
/// палитра по всему приложению. Локальный цвет включается только если
/// явно передать `enabled: true`
class AppAccentScope extends InheritedWidget {
  final Color? accentColor;
  final bool enabled;

  const AppAccentScope({
    super.key,
    required super.child,
    this.accentColor,
    this.enabled = false,
  });

  static AppAccentScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppAccentScope>();
  }

  static Color resolve(BuildContext context, bool isDark) {
    final scope = maybeOf(context);
    if (scope != null && scope.enabled && scope.accentColor != null) {
      return scope.accentColor!;
    }
    return AppStyles.primaryAccent(isDark);
  }

  @override
  bool updateShouldNotify(AppAccentScope oldWidget) {
    return oldWidget.accentColor != accentColor || oldWidget.enabled != enabled;
  }
}
