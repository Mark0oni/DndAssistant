import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/reference_filter_data.dart';
import '../../../../core/constants/reference_constants.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/widgets/section_toolbar.dart';
import '../../../../domain/models/reference/reference_item_model.dart';
import 'reference_detail_shared.dart';

class ReferenceDetailMonster {
  ReferenceDetailMonster._();

  static List<String> _uniqueNormalized(List<String> items) {
    final seen = <String>{};
    final out = <String>[];
    for (final item in items) {
      final normalized = item.trim();
      if (normalized.isEmpty) continue;
      final key = normalized.toLowerCase();
      if (seen.contains(key)) continue;
      seen.add(key);
      out.add(normalized);
    }
    return out;
  }

  static List<Widget> build(
      BuildContext context, ReferenceItem item, bool isDark) {
    final accent = ReferenceDetailShared.categoryStyle(
      ReferenceConstants.categoryMonsters,
      isDark,
    ).accent;
    final basicInfo = <String, String>{};
    if (ReferenceDetailShared.hasData(item.data, 'size')) {
      basicInfo[AppStrings.referenceSize] = item.data['size'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'type')) {
      final type = item.data['type'].toString();
      basicInfo[AppStrings.typeShort] =
          ReferenceFilterData.getMonsterTypeRu(type) ?? type;
    }
    if (ReferenceDetailShared.hasData(item.data, 'alignment')) {
      basicInfo[AppStrings.referenceAlignment] = item.data['alignment'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'armorClass')) {
      basicInfo[AppStrings.armorClassFull] = item.data['armorClass'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'hitPoints')) {
      basicInfo[AppStrings.referenceHitPoints] = item.data['hitPoints'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'hitDice')) {
      basicInfo[AppStrings.referenceHitDice] = item.data['hitDice'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'speed')) {
      basicInfo[AppStrings.referenceSpeed] =
          ReferenceDetailShared.formatSpeed(item.data['speed']);
    }
    if (ReferenceDetailShared.hasData(item.data, 'challengeRating')) {
      basicInfo[AppStrings.referenceChallengeRating] =
          item.data['challengeRating'].toString();
    }

    final sensesLanguagesInfo = <String, String>{};
    final secondaryInfo = <String, String>{};
    if (ReferenceDetailShared.hasData(item.data, 'senses')) {
      sensesLanguagesInfo[AppStrings.referenceSenses] =
          item.data['senses'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'languages')) {
      sensesLanguagesInfo[AppStrings.referenceLanguages] =
          item.data['languages'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'savingThrows')) {
      secondaryInfo[AppStrings.savingThrows] =
          item.data['savingThrows'].toString();
    }
    final skills = ReferenceDetailShared.parseSkills(item.data['skills']);

    if (ReferenceDetailShared.hasData(item.data, 'damageResistances')) {
      secondaryInfo[AppStrings.referenceDamageResistances] =
          item.data['damageResistances'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'damageImmunities')) {
      secondaryInfo[AppStrings.referenceDamageImmunities] =
          item.data['damageImmunities'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'conditionImmunities')) {
      secondaryInfo[AppStrings.referenceConditionImmunities] =
          item.data['conditionImmunities'].toString();
    }

    final abilities = ReferenceDetailShared.buildAbilitiesList(item.data);
    final actions = _uniqueNormalized(<String>[
      ...ReferenceDetailShared.toStringList(item.data['actions']),
      ...ReferenceDetailShared.toStringList(item.data['bonusActions']),
      ...ReferenceDetailShared.toStringList(item.data['reactions']),
      ...ReferenceDetailShared.toStringList(item.data['legendaryActions']),
    ]);
    final traits = _uniqueNormalized(<String>[
      ...ReferenceDetailShared.toStringList(item.data['specialAbilities']),
      if (ReferenceDetailShared.hasData(item.data, 'desc'))
        item.data['desc'].toString(),
    ]);
    return [
      SectionToolbar(
        title: AppStrings.referenceCombatRulesTitle,
        subtitle: AppStrings.referenceCombatRulesSubtitle,
        icon: Icons.info_outline,
        isDark: isDark,
        accentColor: accent,
      ),
      AppStyles.spacingSmall,
      ReferenceDetailShared.buildInfoGrid(
        context,
        basicInfo,
        isDark,
        forceSingleColumn: true,
      ),
      if (sensesLanguagesInfo.isNotEmpty) ...[
        AppStyles.spacingMedium,
        SectionToolbar(
          title: AppStrings.referencePerceptionCommunicationTitle,
          subtitle: AppStrings.referencePerceptionCommunicationSubtitle,
          icon: Icons.visibility_outlined,
          isDark: isDark,
          accentColor: accent,
        ),
        AppStyles.spacingSmall,
        ReferenceDetailShared.buildInfoGrid(
          context,
          sensesLanguagesInfo,
          isDark,
          forceSingleColumn: true,
        ),
      ],
      if (secondaryInfo.isNotEmpty) ...[
        AppStyles.spacingMedium,
        SectionToolbar(
          title: AppStrings.savingThrows,
          subtitle: AppStrings.referenceCombatRulesSubtitle,
          icon: Icons.security_rounded,
          isDark: isDark,
          accentColor: accent,
        ),
        AppStyles.spacingSmall,
        ReferenceDetailShared.buildInfoGrid(
          context,
          secondaryInfo,
          isDark,
          forceSingleColumn: true,
        ),
      ],
      if (skills.isNotEmpty) ...[
        AppStyles.spacingMedium,
        SectionToolbar(
          title: AppStrings.skills,
          subtitle: AppStrings.referenceCombatRulesSubtitle,
          icon: Icons.psychology_alt_outlined,
          isDark: isDark,
          accentColor: accent,
        ),
        AppStyles.spacingSmall,
        ReferenceDetailShared.buildSkillsCard(
          context,
          skills,
          isDark,
        ),
      ],
      if (abilities.isNotEmpty) ...[
        AppStyles.spacingMedium,
        SectionToolbar(
          title: AppStrings.abilitiesTitle,
          subtitle: AppStrings.referenceAbilities,
          icon: Icons.fitness_center,
          isDark: isDark,
          accentColor: accent,
        ),
        AppStyles.spacingSmall,
        ReferenceDetailShared.buildAbilitiesCard(context, abilities, isDark),
      ],
      if (traits.isNotEmpty) ...[
        AppStyles.spacingMedium,
        SectionToolbar(
          title: AppStrings.referenceMonsterTraitsTitle,
          subtitle: AppStrings.referenceMonsterTraitsSubtitle,
          icon: Icons.policy_outlined,
          isDark: isDark,
          accentColor: accent,
        ),
        AppStyles.spacingSmall,
        ReferenceDetailShared.buildListCard(
          context,
          traits,
          isDark,
          accentColor: accent,
        ),
      ],
      if (actions.isNotEmpty) ...[
        AppStyles.spacingMedium,
        SectionToolbar(
          title: AppStrings.referenceMonsterActionsTitle,
          subtitle: AppStrings.referenceMonsterActionsSubtitle,
          icon: Icons.sports_mma_outlined,
          isDark: isDark,
          accentColor: accent,
        ),
        AppStyles.spacingSmall,
        ReferenceDetailShared.buildListCard(
          context,
          actions,
          isDark,
          accentColor: accent,
        ),
      ],
    ];
  }
}
