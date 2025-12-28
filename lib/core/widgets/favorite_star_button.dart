import 'package:flutter/material.dart';
import '../theme/app_styles.dart';

/// Унифицированная кнопка "в избранное" (звёздочка) в стиле справочника.
///
/// Важно: стиль намеренно совпадает с кнопкой на экране деталей справочника.
class FavoriteStarButton extends StatelessWidget {
  final bool isFavorite;
  final GestureTapCallback? onTap;

  /// Размер квадратной кнопки (по умолчанию 40x40 как в справочнике).
  final double size;

  const FavoriteStarButton({
    super.key,
    required this.isFavorite,
    required this.onTap,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(size / 2),
        child: Container(
          width: size,
          height: size,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isFavorite
                  ? [
                      AppStyles.gold,
                      AppStyles.gold.withOpacity(0.8),
                    ]
                  : [
                      Colors.white.withOpacity(0.20),
                      Colors.white.withOpacity(0.10),
                    ],
            ),
            borderRadius: BorderRadius.circular(size / 2),
            border: Border.all(
              color: isFavorite
                  ? AppStyles.gold.withOpacity(0.6)
                  : Colors.white.withOpacity(0.28),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: isFavorite
                    ? AppStyles.gold.withOpacity(0.4)
                    : Colors.black.withOpacity(0.18),
                blurRadius: isFavorite ? 8 : 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            isFavorite ? Icons.star : Icons.star_border,
            color: isFavorite ? Colors.white : Colors.white.withOpacity(0.95),
            size: 22,
          ),
        ),
      ),
    );
  }
}
