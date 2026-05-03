import 'package:flutter/material.dart';
import '../theme/app_accent_scope.dart';
import '../theme/app_styles.dart';

/// Варианты кнопок (единые по всему приложению)
enum AppButtonType {
  primary,
  secondaryOutlined,
  /// Контурная кнопка в цвете текущего акцента (через [AppAccentScope])
  accentOutlined,
  tertiaryText,
  positive,
  positiveOutlined,
  positiveFilled,
  positiveText,
  destructive,
  destructiveOutlined,
  destructiveText,
}

enum AppButtonSize { normal, compact }

/// Общий виджет кнопки с единым стилем
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonType type;
  final IconData? icon;
  final bool isLoading;
  final bool isFullWidth;
  final AppButtonSize size;
  final EdgeInsetsGeometry? paddingOverride;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.type = AppButtonType.primary,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = false,
    this.size = AppButtonSize.normal,
    this.paddingOverride,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final padding = paddingOverride ??
        (size == AppButtonSize.compact
            ? AppStyles.buttonPaddingCompact
            : AppStyles.buttonPadding);

    final effectiveOnPressed = isLoading ? null : onPressed;
    final spinnerColor = _spinnerColor(isDark);
    final accent = AppAccentScope.resolve(context, isDark);

    switch (type) {
      case AppButtonType.primary:
        return _buildMaterialButton(
          kind: _MaterialButtonKind.elevated,
          onPressed: effectiveOnPressed,
          icon: icon,
          label: label,
          padding: padding,
          style: Theme.of(context).elevatedButtonTheme.style,
          isLoading: isLoading,
          spinnerColor: spinnerColor,
        );
      case AppButtonType.secondaryOutlined:
        return _buildMaterialButton(
          kind: _MaterialButtonKind.outlined,
          onPressed: effectiveOnPressed,
          icon: icon,
          label: label,
          padding: padding,
          style: Theme.of(context).outlinedButtonTheme.style,
          isLoading: isLoading,
          spinnerColor: spinnerColor,
        );
      case AppButtonType.accentOutlined:
        final base = Theme.of(context).outlinedButtonTheme.style;
        return _buildMaterialButton(
          kind: _MaterialButtonKind.outlined,
          onPressed: effectiveOnPressed,
          icon: icon,
          label: label,
          padding: padding,
          style: (base ?? const ButtonStyle()).copyWith(
            foregroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) {
                return AppStyles.textSecondary(isDark);
              }
              return accent;
            }),
            side: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) {
                return BorderSide(
                  color: AppStyles.textSecondary(isDark),
                  width: 1.5,
                );
              }
              return BorderSide(color: accent, width: 1.5);
            }),
          ),
          isLoading: isLoading,
          spinnerColor: accent,
        );
      case AppButtonType.tertiaryText:
        return _buildMaterialButton(
          kind: _MaterialButtonKind.text,
          onPressed: effectiveOnPressed,
          icon: icon,
          label: label,
          padding: padding,
          style: Theme.of(context).textButtonTheme.style,
          isLoading: isLoading,
          spinnerColor: spinnerColor,
        );
      case AppButtonType.positive:
        return _buildMaterialButton(
          kind: _MaterialButtonKind.outlined,
          onPressed: effectiveOnPressed,
          icon: icon,
          label: label,
          padding: padding,
          style: AppStyles.buttonPositiveOutlined(isDark),
          isLoading: isLoading,
          spinnerColor: AppStyles.success(isDark),
        );
      case AppButtonType.positiveOutlined:
        return _buildMaterialButton(
          kind: _MaterialButtonKind.outlined,
          onPressed: effectiveOnPressed,
          icon: icon,
          label: label,
          padding: padding,
          style: AppStyles.buttonPositiveOutlined(isDark),
          isLoading: isLoading,
          spinnerColor: AppStyles.success(isDark),
        );
      case AppButtonType.positiveFilled:
        return _buildMaterialButton(
          kind: _MaterialButtonKind.elevated,
          onPressed: effectiveOnPressed,
          icon: icon,
          label: label,
          padding: padding,
          style: AppStyles.buttonPositiveFilled(isDark),
          isLoading: isLoading,
          spinnerColor: AppStyles.white,
        );
      case AppButtonType.positiveText:
        final success = AppStyles.success(isDark);
        final disabledLabel = AppStyles.textSecondary(isDark);
        return _buildMaterialButton(
          kind: _MaterialButtonKind.text,
          onPressed: effectiveOnPressed,
          icon: icon,
          label: label,
          padding: padding,
          style: AppStyles.buttonText(isDark).copyWith(
            foregroundColor: WidgetStateProperty.resolveWith((states) {
              return states.contains(WidgetState.disabled)
                  ? disabledLabel
                  : success;
            }),
            overlayColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) return null;
              if (states.contains(WidgetState.pressed)) {
                return success.withOpacity(isDark ? 0.18 : 0.12);
              }
              if (states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.focused)) {
                return success.withOpacity(isDark ? 0.12 : 0.08);
              }
              return null;
            }),
          ),
          isLoading: isLoading,
          spinnerColor: AppStyles.success(isDark),
        );
      case AppButtonType.destructive:
        return _buildMaterialButton(
          kind: _MaterialButtonKind.elevated,
          onPressed: effectiveOnPressed,
          icon: icon,
          label: label,
          padding: padding,
          style: AppStyles.buttonDestructiveFilled(isDark),
          isLoading: isLoading,
          spinnerColor: AppStyles.white,
        );
      case AppButtonType.destructiveOutlined:
        return _buildMaterialButton(
          kind: _MaterialButtonKind.outlined,
          onPressed: effectiveOnPressed,
          icon: icon,
          label: label,
          padding: padding,
          style: AppStyles.buttonDestructiveOutlined(isDark),
          isLoading: isLoading,
          spinnerColor: accent,
        );
      case AppButtonType.destructiveText:
        return _buildMaterialButton(
          kind: _MaterialButtonKind.text,
          onPressed: effectiveOnPressed,
          icon: icon,
          label: label,
          padding: padding,
          style: AppStyles.buttonText(isDark),
          isLoading: isLoading,
          spinnerColor: accent,
        );
    }
  }

  Color _spinnerColor(bool isDark) => isDark ? AppStyles.white : AppStyles.white;
}

enum _MaterialButtonKind { elevated, outlined, text }

Widget _buildMaterialButton({
  required _MaterialButtonKind kind,
  required VoidCallback? onPressed,
  required IconData? icon,
  required String label,
  required EdgeInsetsGeometry padding,
  required ButtonStyle? style,
  required bool isLoading,
  required Color spinnerColor,
}) {
  final baseStyle = style ?? const ButtonStyle();
  final effectiveStyle = baseStyle.copyWith(
    padding: WidgetStateProperty.all(padding),
  );

  final hasLabel = label.trim().isNotEmpty;

  final child = isLoading
      ? SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(spinnerColor),
          ),
        )
      : (hasLabel
          ? FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
              ),
            )
          : const SizedBox.shrink());

  final hasIcon = icon != null;
  final showIconAndLabel = hasIcon && (hasLabel || isLoading);
  final iconWidget = hasIcon ? Icon(icon) : null;

  switch (kind) {
    case _MaterialButtonKind.elevated:
      return showIconAndLabel
          ? ElevatedButton.icon(
              onPressed: onPressed,
              icon: iconWidget!,
              label: child,
              style: effectiveStyle,
            )
          : ElevatedButton(
              onPressed: onPressed,
              style: effectiveStyle,
              child: hasIcon ? iconWidget! : child,
            );
    case _MaterialButtonKind.outlined:
      return showIconAndLabel
          ? OutlinedButton.icon(
              onPressed: onPressed,
              icon: iconWidget!,
              label: child,
              style: effectiveStyle,
            )
          : OutlinedButton(
              onPressed: onPressed,
              style: effectiveStyle,
              child: hasIcon ? iconWidget! : child,
            );
    case _MaterialButtonKind.text:
      return showIconAndLabel
          ? TextButton.icon(
              onPressed: onPressed,
              icon: iconWidget!,
              label: child,
              style: effectiveStyle,
            )
          : TextButton(
              onPressed: onPressed,
              style: effectiveStyle,
              child: hasIcon ? iconWidget! : child,
            );
  }
}
