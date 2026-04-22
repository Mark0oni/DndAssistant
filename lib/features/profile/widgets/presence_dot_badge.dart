import 'package:flutter/material.dart';

import '../../../core/theme/app_styles.dart';

/// Индикатор «в сети» на аватаре в стиле Telegram: белое кольцо + цветная точка.
class PresenceDotBadge extends StatelessWidget {
  final Color presenceColor;
  final String tooltip;
  /// Внешний диаметр (включая белую обводку).
  final double outerDiameter;

  /// Карточка друга / шапка профиля.
  static const double large = 17;

  /// Строка в списке друзей.
  static const double small = 11;

  const PresenceDotBadge({
    super.key,
    required this.presenceColor,
    required this.tooltip,
    this.outerDiameter = large,
  });

  @override
  Widget build(BuildContext context) {
    final ring = outerDiameter * 0.2;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        label: tooltip,
        child: Container(
          width: outerDiameter,
          height: outerDiameter,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppStyles.white,
            boxShadow: [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 3,
                offset: Offset(0, 1),
              ),
            ],
          ),
          padding: EdgeInsets.all(ring),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: presenceColor,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}
