import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/reference_constants.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/widgets/section_toolbar.dart';
import '../../../../domain/models/reference/reference_item_model.dart';
import 'reference_detail_shared.dart';

class ReferenceDetailSpell {
  ReferenceDetailSpell._();

  static List<Widget> build(
      BuildContext context, ReferenceItem item, bool isDark) {
    final accent = ReferenceDetailShared.categoryStyle(
      ReferenceConstants.categorySpells,
      isDark,
    ).accent;
    final info = <String, String>{};
    if (ReferenceDetailShared.hasData(item.data, 'level')) {
      info[AppStrings.levelShort] = item.data['level'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'school')) {
      info[AppStrings.schoolShort] = item.data['school'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'castingTime')) {
      info[AppStrings.castingTime] = item.data['castingTime'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'range')) {
      info[AppStrings.range] = item.data['range'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'components')) {
      info[AppStrings.components] = item.data['components'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'duration')) {
      info[AppStrings.duration] = item.data['duration'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'dndClass')) {
      info[AppStrings.referenceClass] = item.data['dndClass'].toString();
    }
    if (item.data['concentration']?.toString().toLowerCase() == 'yes') {
      info[AppStrings.requiresConcentration] = AppStrings.referenceFiltersYes;
    }
    if (item.data['ritual']?.toString().toLowerCase() == 'yes') {
      info[AppStrings.ritual] = AppStrings.referenceFiltersYes;
    }

    final textBlocks = <String>[
      if (ReferenceDetailShared.hasData(item.data, 'desc'))
        item.data['desc'].toString(),
      if (ReferenceDetailShared.hasData(item.data, 'higherLevel'))
        item.data['higherLevel'].toString(),
    ].where((itemText) => itemText.trim().isNotEmpty).toList(growable: false);

    return [
      SectionToolbar(
        title: AppStrings.referenceSpellMetaTitle,
        subtitle: AppStrings.referenceSpellMetaSubtitle,
        icon: Icons.auto_awesome,
        isDark: isDark,
        accentColor: accent,
      ),
      AppStyles.spacingSmall,
      ReferenceDetailShared.buildInfoGrid(context, info, isDark),
      if (textBlocks.isNotEmpty) ...[
        AppStyles.spacingMedium,
        SectionToolbar(
          title: AppStrings.referenceSpellTextsTitle,
          subtitle: AppStrings.referenceSpellTextsSubtitle,
          icon: Icons.description_outlined,
          isDark: isDark,
          accentColor: accent,
        ),
        AppStyles.spacingSmall,
        ReferenceDetailShared.buildListCard(
          context,
          textBlocks,
          isDark,
          accentColor: accent,
        ),
      ],
    ];
  }
}
