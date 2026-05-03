import 'package:flutter/material.dart' as flutter;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sqflite/sqflite.dart';

import '../constants/app_strings.dart';
import '../theme/app_spacing.dart';
import '../theme/app_styles.dart';
import '../widgets/app_button.dart';
import '../widgets/app_dialog.dart';
import '../widgets/app_overlay_toast.dart';
import '../../data/api/api_exceptions.dart';

/// Утилита для обработки ошибок приложения
class ErrorHandler {
  ErrorHandler._();

  /// Получить сообщение об ошибке из объекта
  static String message(Object error) {
    if (error is String) {
      final s = error.trim();
      if (s.isNotEmpty) return s;
    }

    /// Обработка ошибок API
    if (error is ApiException) {
      return _apiExceptionMessage(error);
    }

    /// Обработка ошибок базы данных
    if (error is DatabaseException) {
      final s = error.toString().trim();
      if (s.isNotEmpty) return s;
    }

    /// Ошибки Firebase auth для realtime-слоя
    if (error is FirebaseAuthException) {
      final code = error.code.toLowerCase();
      final msg = (error.message ?? '').toLowerCase();
      if (code.contains('internal') || msg.contains('configuration_not_found')) {
        return AppStrings.realtimeConnectFailed;
      }
      final fallback = error.message?.trim();
      if (fallback != null && fallback.isNotEmpty) return fallback;
    }

    /// Обработка ошибок SQL
    final raw = error.toString();
    const prefix = 'Exception: ';
    if (raw.startsWith(prefix)) {
      final inner = raw.substring(prefix.length).trim();
      if (inner.isNotEmpty) return inner;
    }

    /// Обработка ошибок Map
    if (error is Map && error['error'] != null) {
      final m = error['error'].toString().trim();
      if (m.isNotEmpty) return m;
    }

    final fallback = raw.trim();
    if (fallback.toLowerCase().contains('configuration_not_found') ||
        fallback.toLowerCase().contains('firebase_auth/internal-error')) {
      return AppStrings.firebaseAuthNotEnabled;
    }
    if (fallback.isNotEmpty && !fallback.startsWith('Instance of')) {
      return fallback;
    }

    return AppStrings.errorOccurred;
  }

  /// Получить сообщение об ошибке из ApiException
  static String _apiExceptionMessage(ApiException e) {
    final m = e.message.trim();
    if (m.isNotEmpty) return m;

    switch (e.statusCode) {
      case 400:
        return AppStrings.errorHttp400;
      case 401:
        return AppStrings.errorHttp401;
      case 403:
        return AppStrings.errorHttp403;
      case 404:
        return AppStrings.errorHttp404;
      default:
        if ((e.statusCode ?? 0) >= 500) return AppStrings.errorHttp500;
        return AppStrings.errorOccurred;
    }
  }

  /// Показать ошибку в Toast
  static void show(flutter.BuildContext context, Object error) {
    final text = message(error);
    AppMessenger.show(
      context,
      message: text,
      kind: AppToastKind.error,
    );
  }

  /// Показать ошибку в диалоге
  static void showDialog(flutter.BuildContext context, Object error,
      {flutter.VoidCallback? onRetry}) {
    final isDark =
        flutter.Theme.of(context).brightness == flutter.Brightness.dark;
    final msg = message(error);
    flutter.showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return AppDialog(
          title: AppStrings.error,
          icon: flutter.Icons.error_outline,
          isDark: isDark,
          content: flutter.Text(
            msg,
            style: AppStyles.body(isDark),
          ),
          actions: [
            flutter.Row(
              children: [
                if (onRetry != null) ...[
                  flutter.Expanded(
                    child: AppButton(
                      label: AppStrings.retry,
                      onPressed: () {
                        flutter.Navigator.of(ctx).pop();
                        onRetry();
                      },
                      type: AppButtonType.secondaryOutlined,
                      size: AppButtonSize.compact,
                    ),
                  ),
                  AppSpacing.w12,
                ],
                flutter.Expanded(
                  child: AppButton(
                    label: AppStrings.ok,
                    onPressed: () => flutter.Navigator.of(ctx).pop(),
                    size: AppButtonSize.compact,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
