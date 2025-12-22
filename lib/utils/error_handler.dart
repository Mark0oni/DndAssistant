import 'package:flutter/material.dart';
import '../styles/app_styles.dart';
import '../services/api_exceptions.dart';

class ErrorHandler {
  static String message(Object error) {
    if (error is ApiException) return error.message;

    final raw = error.toString();
    const prefix = 'Exception: ';
    if (raw.startsWith(prefix)) return raw.substring(prefix.length);

    if (error is Map && error['error'] != null) {
      return error['error'].toString();
    }

    return 'Произошла ошибка. Попробуйте ещё раз.';
  }

  static void show(BuildContext context, Object error) {
    final text = message(error);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          backgroundColor: AppStyles.error,
        ),
      );
  }
}
