import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/reference_constants.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/widgets/section_toolbar.dart';
import '../../../../domain/models/reference/reference_item_model.dart';
import 'reference_detail_shared.dart';

class ReferenceDetailCondition {
  ReferenceDetailCondition._();

  static List<Widget> build(
      BuildContext context, ReferenceItem item, bool isDark) {
    final accent = ReferenceDetailShared.categoryStyle(
      ReferenceConstants.categoryConditions,
      isDark,
    ).accent;
    if (!ReferenceDetailShared.hasData(item.data, 'effects') ||
        item.data['effects'] is! List) {
      return [];
    }

    final effects = (item.data['effects'] as List)
        .map((e) => _sanitizeEffectText(e.toString()))
        .where((e) => e.trim().isNotEmpty)
        .toList();
    return [
      SectionToolbar(
        title: AppStrings.referenceEffectsTitle,
        subtitle: AppStrings.referenceEffectsSubtitle,
        icon: Icons.warning,
        isDark: isDark,
        accentColor: accent,
      ),
      AppStyles.spacingSmall,
      ReferenceDetailShared.buildListCard(
        context,
        effects,
        isDark,
        accentColor: accent,
      ),
    ];
  }

  static String _sanitizeEffectText(String text) {
    var out = text.trim();
    if (out.isEmpty) return out;

    // Удаляем висячие ссылки из автоперевода:
    // "см. условие", "см. улосвие" (частая опечатка)
    out = out.replaceAll(
      RegExp(r'\(\s*см\.\s*услови[ея]\s*\)', caseSensitive: false),
      '',
    );
    out = out.replaceAll(
      RegExp(r'\(\s*см\.\s*улосви[ея]\s*\)', caseSensitive: false),
      '',
    );
    out = out.replaceAll(
      RegExp(r'\bсм\.\s*услови[ея]\b', caseSensitive: false),
      '',
    );
    out = out.replaceAll(
      RegExp(r'\bсм\.\s*улосви[ея]\b', caseSensitive: false),
      '',
    );

    // Чистим артефакты после удаления
    out = out.replaceAll(RegExp(r'\s{2,}'), ' ');
    out = out.replaceAll(RegExp(r'\s+([,.;:!?])'), r'$1');
    return out.trim();
  }
}
