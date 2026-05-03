import 'package:flutter/material.dart';

import '../../../../core/constants/reference_constants.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/widgets/section_toolbar.dart';
import '../../../../domain/models/reference/reference_item_model.dart';
import 'reference_detail_shared.dart';

class ReferenceDetailBeginnerRule {
  ReferenceDetailBeginnerRule._();

  static List<Widget> build(
    BuildContext context,
    ReferenceItem item,
    bool isDark,
  ) {
    final accent = ReferenceDetailShared.categoryStyle(
      ReferenceConstants.categoryBeginnerRules,
      isDark,
    ).accent;
    final sectionsRaw = item.data['sections'];
    final sections = sectionsRaw is List
        ? sectionsRaw.whereType<Map>().map((e) {
            return Map<String, dynamic>.from(e);
          }).toList(growable: false)
        : const <Map<String, dynamic>>[];

    final widgets = <Widget>[];
    for (final section in sections) {
      final title = section['title']?.toString().trim() ?? '';
      final body = section['body']?.toString().trim() ?? '';
      final why = _normalizeHeaderSubtitle(
        section['whyItMatters']?.toString().trim() ?? '',
      );
      final examplesRaw = section['examples'];
      final examples = examplesRaw is List
          ? examplesRaw
              .map((e) => e.toString().trim())
              .where((e) => e.isNotEmpty)
              .toList(growable: false)
          : const <String>[];

      if (title.isEmpty && body.isEmpty && why.isEmpty && examples.isEmpty) {
        continue;
      }

      widgets.add(
        SectionToolbar(
          title: title.isNotEmpty ? title : 'Раздел',
          subtitle: why.isNotEmpty ? why : 'Краткое объяснение для новичка',
          icon: Icons.menu_book_outlined,
          isDark: isDark,
          accentColor: accent,
        ),
      );
      widgets.add(AppStyles.spacingSmall);
      if (body.isNotEmpty) {
        widgets.add(
          ReferenceDetailShared.buildTextCard(
            context,
            body,
            isDark,
            accentColor: accent,
          ),
        );
      }
      if (examples.isNotEmpty) {
        widgets.add(AppStyles.spacingSmall);
        widgets.add(
          ReferenceDetailShared.buildListCard(
            context,
            examples.map((e) => 'Пример: $e').toList(growable: false),
            isDark,
            accentColor: accent,
          ),
        );
      }
      widgets.add(AppStyles.spacingMedium);
    }

    final related = item.getStringList('relatedIds') ?? const [];
    if (related.isNotEmpty) {
      widgets.add(
        SectionToolbar(
          title: 'Связанные темы',
          subtitle: 'Что открыть дальше',
          icon: Icons.link_rounded,
          isDark: isDark,
          accentColor: accent,
        ),
      );
      widgets.add(AppStyles.spacingSmall);
      widgets.add(
        ReferenceDetailShared.buildListCard(
          context,
          related,
          isDark,
          accentColor: accent,
        ),
      );
    }

    return widgets;
  }

  static String _normalizeHeaderSubtitle(String value) {
    var normalized = value.trim();
    while (normalized.endsWith('.')) {
      normalized = normalized.substring(0, normalized.length - 1).trimRight();
    }
    return normalized;
  }
}
