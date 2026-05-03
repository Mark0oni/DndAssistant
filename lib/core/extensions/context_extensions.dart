import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_styles.dart';
import '../widgets/app_overlay_toast.dart';

export '../widgets/app_overlay_toast.dart' show AppMessenger, AppToastKind;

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

  /// Уведомление в едином стиле приложения (плашка под вырезом камеры)
  void showAppToast(
    String message, {
    AppToastKind kind = AppToastKind.info,
    String? title,
    Duration duration = const Duration(seconds: 3),
  }) {
    AppMessenger.show(
      this,
      message: message,
      kind: kind,
      title: title,
      visibleDuration: duration,
    );
  }

  /// @deprecated вызывайте [showAppToast] вместо этого метода
  void showSnackBar(String message,
      {Color? backgroundColor, Duration? duration}) {
    var kind = AppToastKind.info;
    final bg = backgroundColor;
    if (bg != null) {
      if (bg == AppStyles.error) kind = AppToastKind.error;
      if (AppColors.isSuccessColor(bg)) {
        kind = AppToastKind.success;
      }
    }
    showAppToast(
      message,
      kind: kind,
      duration: duration ?? const Duration(seconds: 3),
    );
  }

  /// Показать уведомление об успехе
  void showSuccess(String message) {
    AppMessenger.showSuccess(this, message);
  }

  /// Показать уведомление об ошибке
  void showError(String message) {
    AppMessenger.showError(this, message);
  }
}
