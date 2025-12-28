import 'package:flutter/material.dart';
import '../theme/app_styles.dart';
import '../constants/app_strings.dart';
import '../../data/api/api_exceptions.dart';

class ErrorHandler {
  static String message(Object error) {
    if (error is ApiException) return error.message;

    final raw = error.toString();
    const prefix = 'Exception: ';
    if (raw.startsWith(prefix)) return raw.substring(prefix.length);

    if (error is Map && error['error'] != null) {
      return error['error'].toString();
    }

    return AppStrings.errorOccurred;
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

  static void showDialog(BuildContext context, Object error,
      {VoidCallback? onRetry}) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Error',
      pageBuilder: (ctx, anim1, anim2) {
        return AlertDialog(
          scrollable: true,
          title: const Text(AppStrings.error),
          content: Text(message(error)),
          actionsOverflowDirection: VerticalDirection.down,
          actionsOverflowAlignment: OverflowBarAlignment.end,
          actionsOverflowButtonSpacing: 8,
          actions: [
            if (onRetry != null)
              TextButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  onRetry();
                },
                child: const Text(AppStrings.retry),
              ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text(AppStrings.ok),
            ),
          ],
        );
      },
    );
  }
}
