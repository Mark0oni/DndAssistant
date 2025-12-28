import 'package:flutter/material.dart';
import '../../core/constants/app_strings.dart';
import '../theme/app_styles.dart';
import 'auto_fit_text.dart';
import 'fantasy_decorations.dart';

/// Базовый диалог приложения с единым стилем
class AppDialog extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget content;
  final List<Widget>? actions;
  final IconData? icon;
  final bool isDark;

  const AppDialog({
    super.key,
    required this.title,
    this.subtitle,
    required this.content,
    this.actions,
    this.icon,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: 400,
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppStyles.card(isDark),
              AppStyles.card(isDark).withOpacity(0.98),
            ],
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.5 : 0.2),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null || subtitle != null)
              DialogHeader(
                icon: icon ?? Icons.info,
                title: title,
                subtitle: subtitle,
                isDark: isDark,
              )
            else
              Padding(
                padding: AppStyles.paddingDialog,
                child: AutoFitText(
                  title,
                  maxLines: 3,
                  minFontSize: 14,
                  style: AppStyles.titleMedium(isDark),
                ),
              ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: content,
              ),
            ),
            if (actions != null && actions!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 12,
                  runSpacing: 8,
                  children: actions!,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Диалог подтверждения действия
class AppConfirmDialog extends StatelessWidget {
  final String title;
  final String message;
  final String confirmText;
  final String cancelText;
  final VoidCallback onConfirm;
  final bool isDark;

  const AppConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmText = AppStrings.delete,
    this.cancelText = AppStrings.cancel,
    required this.onConfirm,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      title: title,
      content: Text(
        message,
        style: AppStyles.body(isDark),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(cancelText),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop(true);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppStyles.error,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: AppStyles.borderRadiusRoundValue,
            ),
            elevation: 4,
            shadowColor: AppStyles.error.withOpacity(0.4),
          ),
          child: Text(
            confirmText,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
        ),
      ],
      isDark: isDark,
    );
  }

  static Future<bool?> show(
    BuildContext context, {
    required String title,
    required String message,
    String confirmText = AppStrings.delete,
    String cancelText = AppStrings.cancel,
    required bool isDark,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AppConfirmDialog(
        title: title,
        message: message,
        confirmText: confirmText,
        cancelText: cancelText,
        onConfirm: () => Navigator.of(context).pop(true),
        isDark: isDark,
      ),
    );
  }
}

/// Диалог с информацией
class AppInfoDialog extends StatelessWidget {
  final String title;
  final String message;
  final String buttonText;
  final bool isDark;

  const AppInfoDialog({
    super.key,
    required this.title,
    required this.message,
    this.buttonText = AppStrings.ok,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      title: title,
      content: Text(
        message,
        style: AppStyles.body(isDark),
      ),
      actions: [
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(buttonText),
        ),
      ],
      isDark: isDark,
    );
  }

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String message,
    String buttonText = AppStrings.ok,
    required bool isDark,
  }) {
    return showDialog(
      context: context,
      builder: (context) => AppInfoDialog(
        title: title,
        message: message,
        buttonText: buttonText,
        isDark: isDark,
      ),
    );
  }
}

/// Утилита для показа SnackBar с единым стилем
class AppSnackBar {
  static void showSuccess(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppStyles.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  static void showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppStyles.error,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  static void showInfo(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppStyles.primary,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
