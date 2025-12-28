import 'package:flutter/material.dart';
import '../theme/app_styles.dart';

/// Типы кнопок
enum AppButtonType { primary, outlined, text }

/// Общий виджет кнопки с единым стилем
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonType type;
  final IconData? icon;
  final bool isLoading;
  final bool isFullWidth;
  final EdgeInsetsGeometry? padding;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.type = AppButtonType.primary,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = false,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final button = _buildButton(context);

    if (isFullWidth) {
      return SizedBox(width: double.infinity, child: button);
    }

    return button;
  }

  Widget _buildButton(BuildContext context) {
    if (isLoading) {
      return _buildLoadingButton();
    }

    switch (type) {
      case AppButtonType.primary:
        return ElevatedButton.icon(
          onPressed: onPressed,
          icon: icon != null ? Icon(icon) : const SizedBox.shrink(),
          label: Text(label),
          style: AppStyles.buttonPrimary.copyWith(
            padding: MaterialStateProperty.all(padding),
          ),
        );
      case AppButtonType.outlined:
        return OutlinedButton.icon(
          onPressed: onPressed,
          icon: icon != null ? Icon(icon) : const SizedBox.shrink(),
          label: Text(label),
          style: AppStyles.buttonOutlined.copyWith(
            padding: MaterialStateProperty.all(padding),
          ),
        );
      case AppButtonType.text:
        return TextButton.icon(
          onPressed: onPressed,
          icon: icon != null ? Icon(icon) : const SizedBox.shrink(),
          label: Text(label),
        );
    }
  }

  Widget _buildLoadingButton() {
    return ElevatedButton(
      onPressed: null,
      style: AppStyles.buttonPrimary,
        child: const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(AppStyles.white),
        ),
      ),
    );
  }
}
