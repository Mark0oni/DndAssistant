import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/theme_provider.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/character_calculations.dart';
import '../../../../core/constants/character_constants.dart';
import '../../../../domain/models/character/character_model.dart';
import 'styled_dialog.dart';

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

    await StyledDialog.show<void>(
      context: context,
      title: skill,
      body: StatefulBuilder(
        builder: (ctx, setLocal) {
          final isDark = Provider.of<ThemeProvider>(ctx, listen: false).isDark;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppStyles.primary.withOpacity(isDark ? 0.25 : 0.2),
                      AppStyles.primary.withOpacity(isDark ? 0.15 : 0.12),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppStyles.primary.withOpacity(0.3),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppStyles.primary.withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.trending_up,
                        color: AppStyles.primary, size: 20),
                    const SizedBox(width: 10),
                    Text(
                      '${AppStrings.bonus}: ${CharacterCalculations.formatModifier(CharacterCalculations.skillBonus(character, skill, CharacterConstants.skillAbility[skill] ?? 'wis'))}',
                      style: AppStyles.body(isDark).copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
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
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppStyles.text(Provider.of<ThemeProvider>(context, listen: false).isDark),
            side: BorderSide(
              color: AppStyles.primary.withOpacity(0.5),
              width: 2,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: AppStyles.borderRadiusRoundValue,
            ),
          ),
          child: Text(
            AppStrings.cancel,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
        ),
        const SizedBox(width: 12),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppStyles.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: AppStyles.borderRadiusRoundValue,
            ),
            elevation: 4,
            shadowColor: AppStyles.primary.withOpacity(0.4),
          ),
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
          child: Text(
            AppStrings.save,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
        ),
      ],
    );
  }
}
