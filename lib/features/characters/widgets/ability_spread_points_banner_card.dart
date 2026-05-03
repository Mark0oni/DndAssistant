import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../core/theme/app_styles.dart';

/// Данные счётчика очков между заголовком секции и сеткой характеристик
class AbilitySpreadPointsBanner {
  final String caption;
  final int value;
  final int? denominator;

  const AbilitySpreadPointsBanner({
    required this.caption,
    required this.value,
    this.denominator,
  });
}

/// Карточка счётчика в стиле листа (как на экране создания персонажа)
class AbilitySpreadPointsBannerCard extends StatelessWidget {
  final AbilitySpreadPointsBanner banner;
  final bool isDark;

  const AbilitySpreadPointsBannerCard({
    super.key,
    required this.banner,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSpacing.gap8,
        AppSurface(
          isDark: isDark,
          variant: AppSurfaceVariant.card,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                banner.caption,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  color: AppStyles.textSecondary(isDark),
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
              ),
              AppSpacing.gap6,
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '${banner.value}',
                    textAlign: TextAlign.center,
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                      height: 1.0,
                      color: AppStyles.text(isDark),
                    ),
                  ),
                  if (banner.denominator != null) ...[
                    const SizedBox(width: 8),
                    Text(
                      'из ${banner.denominator}',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppStyles.textTertiary(isDark),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
