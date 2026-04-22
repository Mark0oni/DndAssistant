import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../theme/app_spacing.dart';
import '../theme/app_styles.dart';
import 'app_button.dart';
import 'app_dialog_hero_header.dart';
import 'app_overlay_toast.dart';

/// Выровнять кнопки диалога в одну строку на всю ширину (как в эталонных модалках).
Widget _layoutAppDialogActions(List<Widget> actions) {
  if (actions.isEmpty) return const SizedBox.shrink();
  if (actions.length == 1) {
    final only = actions.first;
    if (only is Row) {
      return SizedBox(width: double.infinity, child: only);
    }
    if (only is AppButton) {
      return Row(
        children: [Expanded(child: only)],
      );
    }
    return SizedBox(width: double.infinity, child: only);
  }
  return Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      for (final w in actions)
        if (w is AppButton) Expanded(child: w) else w,
    ],
  );
}

/// Тон кнопки подтверждения в [AppConfirmDialog].
enum AppConfirmTone {
  /// Красная заливка: удаление, выход, отмена подписки и т.п.
  destructive,

  /// Зелёная заливка: присоединиться, принять, подтвердить безопасное действие.
  positive,
}

/// Базовый диалог приложения: красная hero-шапка + кремовое тело + действия.
class AppDialog extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget content;
  final List<Widget>? actions;
  final IconData? icon;
  final bool isDark;
  final bool showClose;
  final Color? headerColor;
  /// Ограничение ширины карточки; по умолчанию почти на всю ширину экрана с учётом inset.
  final double? maxWidth;
  /// Ограничение высоты; по умолчанию 90% высоты экрана.
  final double? maxHeight;

  const AppDialog({
    super.key,
    required this.title,
    this.subtitle,
    required this.content,
    this.actions,
    this.icon,
    required this.isDark,
    this.showClose = true,
    this.headerColor,
    this.maxWidth,
    this.maxHeight,
  });

  /// Прокручиваемый диалог в стиле приложения (как старые диалоги персонажа).
  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required Widget content,
    required List<Widget> actions,
    double maxHeightFactor = 0.72,
    String? subtitle,
    IconData? icon,
    bool showClose = true,
    Color? headerColor,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final size = MediaQuery.sizeOf(context);
    final maxH = size.height * maxHeightFactor;
    final maxW = size.width * 0.92;

    return showDialog<T>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return AppDialog(
          title: title,
          subtitle: subtitle,
          icon: icon,
          content: content,
          actions: actions,
          isDark: isDark,
          showClose: showClose,
          headerColor: headerColor,
          maxWidth: maxW,
          maxHeight: maxH,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final dialogTheme = Theme.of(context).dialogTheme;
    final screenW = MediaQuery.sizeOf(context).width;
    // `DialogThemeData.insetPadding` nullable — как у дефолтного Material-диалога.
    const fallbackInsets =
        EdgeInsets.symmetric(horizontal: 40, vertical: 24);
    final insetPadding = dialogTheme.insetPadding ?? fallbackInsets;
    final defaultMaxW =
        (screenW - insetPadding.horizontal).clamp(280.0, 560.0);
    final maxW = maxWidth ?? defaultMaxW;
    final maxH = maxHeight ?? MediaQuery.sizeOf(context).height * 0.9;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: insetPadding,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxW,
          maxHeight: maxH,
        ),
        child: ClipRRect(
          borderRadius: AppStyles.borderRadiusLargeValue,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppDialogHeroHeader(
                icon: icon ?? Icons.article_outlined,
                title: title,
                subtitle: subtitle,
                isDark: isDark,
                color: headerColor,
                showClose: showClose,
              ),
              Flexible(
                child: ColoredBox(
                  color: AppStyles.card(isDark),
                  child: SingleChildScrollView(
                    padding: AppSpacing.screen,
                    child: content,
                  ),
                ),
              ),
              if (actions != null && actions!.isNotEmpty)
                ColoredBox(
                  color: AppStyles.card(isDark),
                  child: Padding(
                    padding: AppSpacing.dialogBottom,
                    child: _layoutAppDialogActions(actions!),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Диалог подтверждения действия
class AppConfirmDialog extends StatelessWidget {
  final String title;
  final String? message;
  final String confirmText;
  final String cancelText;
  final bool isDark;
  final AppConfirmTone confirmTone;
  final IconData? icon;

  const AppConfirmDialog({
    super.key,
    required this.title,
    this.message,
    this.confirmText = AppStrings.delete,
    this.cancelText = AppStrings.cancel,
    required this.isDark,
    this.confirmTone = AppConfirmTone.destructive,
    this.icon,
  });

  IconData get _effectiveIcon {
    if (icon != null) return icon!;
    return confirmTone == AppConfirmTone.positive
        ? Icons.check_circle_outline
        : Icons.warning_amber_rounded;
  }

  AppButtonType get _confirmButtonType {
    switch (confirmTone) {
      case AppConfirmTone.destructive:
        return AppButtonType.destructive;
      case AppConfirmTone.positive:
        return AppButtonType.positive;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bodyText = message?.trim() ?? '';
    final hasBody = bodyText.isNotEmpty;

    return AppDialog(
      title: title,
      icon: _effectiveIcon,
      content: hasBody
          ? Text(
              bodyText,
              style: AppStyles.body(isDark),
            )
          : const SizedBox.shrink(),
      actions: [
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: cancelText,
                onPressed: () => Navigator.of(context).pop(false),
                type: AppButtonType.secondaryOutlined,
                size: AppButtonSize.compact,
              ),
            ),
            AppSpacing.w12,
            Expanded(
              child: AppButton(
                label: confirmText,
                onPressed: () => Navigator.of(context).pop(true),
                type: _confirmButtonType,
                size: AppButtonSize.compact,
              ),
            ),
          ],
        ),
      ],
      isDark: isDark,
    );
  }

  static Future<bool?> show(
    BuildContext context, {
    required String title,
    String? message,
    String confirmText = AppStrings.delete,
    String cancelText = AppStrings.cancel,
    required bool isDark,
    AppConfirmTone confirmTone = AppConfirmTone.destructive,
    IconData? icon,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AppConfirmDialog(
        title: title,
        message: message,
        confirmText: confirmText,
        cancelText: cancelText,
        isDark: isDark,
        confirmTone: confirmTone,
        icon: icon,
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
      icon: Icons.info_outline,
      content: Text(
        message,
        style: AppStyles.body(isDark),
      ),
      actions: [
        AppButton(
          label: buttonText,
          onPressed: () => Navigator.of(context).pop(),
          size: AppButtonSize.compact,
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

/// Утилита для показа уведомлений с единым стилем (плашка под вырезом камеры).
class AppSnackBar {
  static void showSuccess(BuildContext context, String message) {
    AppMessenger.showSuccess(context, message);
  }

  static void showError(BuildContext context, String message) {
    AppMessenger.showError(context, message);
  }

  static void showInfo(BuildContext context, String message) {
    AppMessenger.showInfo(context, message);
  }

  static void showWarning(BuildContext context, String message) {
    AppMessenger.showWarning(context, message);
  }
}
