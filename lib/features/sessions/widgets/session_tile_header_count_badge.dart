import 'package:flutter/material.dart';

import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_styles.dart';

/// Компактный счётчик «N/max …» в шапке карточки кампании в списке и в лобби
class SessionTileHeaderCountBadge extends StatelessWidget {
  final bool isDark;
  final String text;

  const SessionTileHeaderCountBadge({
    super.key,
    required this.isDark,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final frame = AppStyles.textSecondary(isDark);

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: maxWidth.isFinite && maxWidth > 0
                ? maxWidth
                : double.infinity,
            minHeight: 40,
            maxHeight: 40,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: frame.withValues(alpha: isDark ? 0.2 : 0.12),
              borderRadius: AppRadii.smallRadius,
              border: Border.all(
                color: frame.withValues(alpha: 0.42),
                width: 1,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Center(
                child: Text(
                  text,
                  style: AppStyles.bodySmallSemiBold(isDark).copyWith(
                    color: AppStyles.text(isDark),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
