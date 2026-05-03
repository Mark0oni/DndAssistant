import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/reference_constants.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/widgets/section_toolbar.dart';
import '../../../../domain/models/reference/reference_item_model.dart';
import 'reference_detail_shared.dart';

class ReferenceDetailEquipment {
  ReferenceDetailEquipment._();

  static List<Widget> build(
      BuildContext context, ReferenceItem item, bool isDark) {
    final accent = ReferenceDetailShared.categoryStyle(
      ReferenceConstants.categoryEquipment,
      isDark,
    ).accent;
    final info = <String, String>{};
    if (ReferenceDetailShared.hasData(item.data, 'type')) {
      info[AppStrings.typeShort] = item.data['type'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'cost')) {
      info[AppStrings.referenceCost] = item.data['cost'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'weight')) {
      info[AppStrings.referenceWeight] = item.data['weight'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'damage')) {
      info[AppStrings.damageLabel] = item.data['damage'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'armorClass')) {
      info[AppStrings.armorClassFull] = item.data['armorClass'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'damageType')) {
      info[AppStrings.damageTypeLabel] = item.data['damageType'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'acString')) {
      info[AppStrings.referenceArmorFormula] = item.data['acString'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'strengthRequirement')) {
      info[AppStrings.referenceStrengthRequirement] =
          item.data['strengthRequirement'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'stealthDisadvantage')) {
      info[AppStrings.referenceStealthDisadvantage] =
          item.data['stealthDisadvantage'].toString();
    }

    return [
      SectionToolbar(
        title: AppStrings.referenceEquipmentStatsTitle,
        subtitle: AppStrings.referenceEquipmentStatsSubtitle,
        icon: Icons.shield,
        isDark: isDark,
        accentColor: accent,
      ),
      AppStyles.spacingSmall,
      ReferenceDetailShared.buildInfoGrid(context, info, isDark),
      if (ReferenceDetailShared.hasData(item.data, 'properties') &&
          item.data['properties'] is List) ...[
        AppStyles.spacingMedium,
        SectionToolbar(
          title: AppStrings.referenceProperties,
          subtitle: AppStrings.referenceCategoryAdvancedSubtitle,
          icon: Icons.stars,
          isDark: isDark,
          accentColor: accent,
        ),
        AppStyles.spacingSmall,
        ReferenceDetailShared.buildPropertiesList(
          context,
          (item.data['properties'] as List).map((e) => e.toString()).toList(),
          isDark,
        ),
      ],
    ];
  }
}
