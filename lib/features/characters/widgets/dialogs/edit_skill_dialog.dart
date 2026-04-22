import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/theme_provider.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/character_calculations.dart';
import '../../../../core/constants/character_constants.dart';
import '../../../../domain/models/character/character_model.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialog.dart';

/// Диалог редактирования навыка
class EditSkillDialog {
  static Future<void> show({
    required BuildContext context,
    required Character character,
    required String skill,
    required Function(Character) onSave,
  }) async {
    bool p = character.skills[skill] == true;
    bool e = character.expertiseSkills[skill] == true;

    await AppDialog.show<void>(
      context,
      title: skill,
      content: StatefulBuilder(
        builder: (ctx, setLocal) {
          final isDark = Provider.of<ThemeProvider>(ctx, listen: false).isDark;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: AppSpacing.small,
                decoration: BoxDecoration(
                  color: AppStyles.sectionLeadIconBackground(isDark),
                  borderRadius: AppRadii.largeRadius,
                  border: Border.all(
                    color: AppStyles.sectionLeadIconBorder(isDark),
                    width: 1,
                  ),
                  
                ),
                child: Row(
                  children: [
                    Icon(Icons.trending_up,
                        color: AppStyles.sectionLeadIconTint(isDark), size: 20),
                    AppSpacing.w10,
                    Text(
                      '${AppStrings.bonus}: ${CharacterCalculations.formatModifier(CharacterCalculations.skillBonus(character, skill, CharacterConstants.skillAbility[skill] ?? 'wis'))}',
                      style: AppStyles.body(isDark).copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              AppSpacing.gap12,
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(AppStrings.proficiency),
                value: p,
                onChanged: (v) => setLocal(() {
                  p = v;
                  if (!p) e = false;
                }),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(AppStrings.expertise),
                value: e,
                onChanged: p ? (v) => setLocal(() => e = v) : null,
              ),
            ],
          );
        },
      ),
      actions: [
        AppButton(
          label: AppStrings.cancel,
          onPressed: () => Navigator.pop(context),
          type: AppButtonType.secondaryOutlined,
          size: AppButtonSize.compact,
        ),
        AppSpacing.w12,
        AppButton(
          label: AppStrings.save,
          size: AppButtonSize.compact,
          onPressed: () async {
            final skillsMap = Map<String, bool>.from(character.skills);
            final expMap = Map<String, bool>.from(character.expertiseSkills);
            skillsMap[skill] = p;
            expMap[skill] = e;
            final updated = character.copyWith(
              skills: skillsMap,
              expertiseSkills: expMap,
            );
            await onSave(updated);
            if (context.mounted) Navigator.pop(context);
          },
        ),
      ],
    );
  }
}
