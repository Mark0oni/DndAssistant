import 'package:flutter/material.dart';

import '../theme/app_radii.dart';
import '../theme/app_styles.dart';

/// Квадратная кнопка-иконка в стиле AppButton (для действий рядом с основными CTA)
class AppSquareIconButton extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final ButtonStyle style;
  final double size;

  const AppSquareIconButton({
    super.key,
    required this.isDark,
    required this.icon,
    required this.onPressed,
    required this.style,
    this.tooltip,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    final btn = SizedBox(
      width: size,
      height: size,
      child: OutlinedButton(
        onPressed: onPressed,
        style: style.copyWith(
          padding: WidgetStateProperty.all(EdgeInsets.zero),
          minimumSize: WidgetStateProperty.all(Size(size, size)),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(borderRadius: AppRadii.mediumRadius),
          ),
        ),
        child: Icon(icon, size: 22, color: _iconColor(context)),
      ),
    );

    if (tooltip == null || tooltip!.trim().isEmpty) return btn;
    return Tooltip(message: tooltip!, child: btn);
  }

  Color _iconColor(BuildContext context) {
    // Берём цвет из стиля кнопки, чтобы не хардкодить
    final fg = style.foregroundColor?.resolve(<WidgetState>{});
    if (fg != null) return fg;
    return AppStyles.text(isDark);
  }
}

