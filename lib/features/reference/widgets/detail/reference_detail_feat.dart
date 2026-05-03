import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/reference_constants.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/widgets/section_toolbar.dart';
import '../../../../domain/models/reference/reference_item_model.dart';
import 'reference_detail_shared.dart';

class ReferenceDetailFeat {
  ReferenceDetailFeat._();

  static List<Widget> build(
      BuildContext context, ReferenceItem item, bool isDark) {
    final accent = ReferenceDetailShared.categoryStyle(
      ReferenceConstants.categoryFeats,
      isDark,
    ).accent;
    if (!ReferenceDetailShared.hasData(item.data, 'prerequisite')) {
      if (!ReferenceDetailShared.hasData(item.data, 'effectsDesc')) {
        return [];
      }
    }

    final effectLines = ReferenceDetailShared.toStringList(item.data['effectsDesc']);

    return [
      if (ReferenceDetailShared.hasData(item.data, 'prerequisite')) ...[
        SectionToolbar(
          title: AppStrings.referencePrerequisitesTitle,
          subtitle: AppStrings.referencePrerequisitesSubtitle,
          icon: Icons.verified_user,
          isDark: isDark,
          accentColor: accent,
        ),
        AppStyles.spacingSmall,
        ReferenceDetailShared.buildTextCard(
          context,
          item.data['prerequisite'].toString(),
          isDark,
          accentColor: accent,
        ),
      ],
      if (effectLines.isNotEmpty) ...[
        AppStyles.spacingMedium,
        SectionToolbar(
          title: AppStrings.referenceEffectsTitle,
          subtitle: AppStrings.referenceCategoryAdvancedSubtitle,
          icon: Icons.psychology_alt_outlined,
          isDark: isDark,
          accentColor: accent,
        ),
        AppStyles.spacingSmall,
        ReferenceDetailShared.buildListCard(
          context,
          effectLines,
          isDark,
          accentColor: accent,
        ),
      ],
    ];
  }
}
