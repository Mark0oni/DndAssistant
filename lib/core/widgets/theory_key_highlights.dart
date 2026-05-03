import 'package:flutter/material.dart';

import '../theme/app_radii.dart';
import '../theme/app_spacing.dart';
import '../theme/app_styles.dart';

/// Одна строка акцента подсказки: крупное значение + короткая подпись для новичка
class TheoryKeyHighlightFact {
  final String badgeLabel;
  final String headline;
  final String subline;

  const TheoryKeyHighlightFact({
    required this.badgeLabel,
    required this.headline,
    required this.subline,
  });
}

/// Визуальная полоса «самое главное» перед списками и длинным текстом теории
class TheoryKeyHighlightsBlock extends StatelessWidget {
  /// Заголовок секции над карточками (коротко, без точки в конце)
  final String sectionLabel;
  final List<TheoryKeyHighlightFact> facts;
  final bool isDark;
  final Color accent;

  const TheoryKeyHighlightsBlock({
    super.key,
    required this.sectionLabel,
    required this.facts,
    required this.isDark,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    if (facts.isEmpty) return const SizedBox.shrink();

    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: isDark ? 0.22 : 0.14),
              borderRadius: AppRadii.pillRadius,
              border: Border.all(
                color: accent.withValues(alpha: isDark ? 0.45 : 0.35),
              ),
            ),
            child: Text(
              sectionLabel,
              style: textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: accent,
                letterSpacing: 0.4,
                height: 1.05,
              ),
            ),
          ),
        ),
        AppSpacing.gap10,
        ...facts.asMap().entries.map((e) {
          final i = e.key;
          final f = e.value;
          return Padding(
            padding: EdgeInsets.only(bottom: i < facts.length - 1 ? 10 : 0),
            child: _FactCard(fact: f, isDark: isDark, accent: accent),
          );
        }),
      ],
    );
  }
}

class _FactCard extends StatelessWidget {
  final TheoryKeyHighlightFact fact;
  final bool isDark;
  final Color accent;

  const _FactCard({
    required this.fact,
    required this.isDark,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final fill = isDark ? accent.withValues(alpha: 0.10) : AppStyles.card(false);
    final stroke = accent.withValues(alpha: isDark ? 0.38 : 0.30);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: AppRadii.mediumRadius,
        border: Border.all(color: stroke, width: 1.25),
      ),
      child: Padding(
        padding: AppSpacing.medium,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: _FactBadge(
                label: fact.badgeLabel,
                isDark: isDark,
                accent: accent,
                textTheme: textTheme,
              ),
            ),
            AppSpacing.gap8,
            Text(
              fact.headline,
              textAlign: TextAlign.start,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w900,
                height: 1.25,
                color: AppStyles.text(isDark),
              ),
            ),
            AppSpacing.gap6,
            Text(
              fact.subline,
              textAlign: TextAlign.start,
              style: textTheme.bodySmall?.copyWith(
                height: 1.4,
                fontWeight: FontWeight.w600,
                color: AppStyles.textSecondary(isDark),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Плашка в первой строке карточки; описание ниже не сдвигается вправо от широкой плашки
class _FactBadge extends StatelessWidget {
  final String label;
  final bool isDark;
  final Color accent;
  final TextTheme textTheme;

  const _FactBadge({
    required this.label,
    required this.isDark,
    required this.accent,
    required this.textTheme,
  });

  @override
  Widget build(BuildContext context) {
    // В светлой теме делаем плашку более «присутствующей», иначе текст плохо читается
    final badgeFill = accent.withValues(alpha: isDark ? 0.28 : 0.92);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: badgeFill,
        borderRadius: AppRadii.smallRadius,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.center,
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: textTheme.titleSmall?.copyWith(
              height: 1.05,
              fontWeight: FontWeight.w900,
              color: AppStyles.white,
            ),
          ),
        ),
      ),
    );
  }
}
