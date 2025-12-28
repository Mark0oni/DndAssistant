import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../theme/app_styles.dart';

/// Расширения для BuildContext для удобного доступа к провайдерам и стилям
extension ContextExtensions on BuildContext {
  /// Получить ThemeProvider
  ThemeProvider get themeProvider =>
      Provider.of<ThemeProvider>(this, listen: false);

  /// Получить AuthProvider
  AuthProvider get authProvider =>
      Provider.of<AuthProvider>(this, listen: false);

  /// Проверить темную тему
  bool get isDark => themeProvider.isDark;

  /// Показать SnackBar с сообщением
  void showSnackBar(String message,
      {Color? backgroundColor, Duration? duration}) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: backgroundColor,
          duration: duration ?? const Duration(seconds: 3),
        ),
      );
  }

  /// Показать SnackBar с успехом
  void showSuccess(String message) {
    showSnackBar(message, backgroundColor: Colors.green);
  }

  /// Показать SnackBar с ошибкой
  void showError(String message) {
    showSnackBar(message, backgroundColor: AppStyles.error);
  }
}
