import 'package:flutter/material.dart';
import '../../../domain/models/character/character_model.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/character_constants.dart';
import '../../../core/utils/character_calculations.dart';
import '../../../core/widgets/app_surface.dart';

/// Виджет таба навыков персонажа
class CharacterSkillsTab extends StatelessWidget {
  final Character character;
  final bool isDark;
  final bool readOnly;
  final Function(String) onEditSkill;

  const CharacterSkillsTab({
    super.key,
    required this.character,
    required this.isDark,
    required this.readOnly,
    required this.onEditSkill,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppSurface(
      isDark: isDark,
      variant: AppSurfaceVariant.card,
      padding: AppSpacing.large,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...CharacterConstants.skills.map((skill) {
            final abilityKey =
                CharacterConstants.skillAbility[skill] ?? 'wis';
            final bonus = CharacterCalculations.skillBonus(
              character,
              skill,
              abilityKey,
            );
            final prof = character.skills[skill] == true;
            final exp = character.expertiseSkills[skill] == true;
            final abilityName =
                CharacterConstants.abilityNames[abilityKey] ?? '';
            final modifierText = CharacterCalculations.formatModifier(bonus);

            return Padding(
              padding: AppSpacing.padBottom8,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: readOnly ? null : () => onEditSkill(skill),
                  borderRadius: AppRadii.smallRadius,
                  child: Container(
                    padding: AppSpacing.dropdownFieldContent,
                    decoration: BoxDecoration(
                      color: (isDark ? Colors.white : Colors.black)
                          .withOpacity(0.08),
                      borderRadius: AppRadii.smallRadius,
                      border: Border.all(
                        color: (isDark ? Colors.white : Colors.black)
                            .withOpacity(0.18),
                        width: 1,
                      ),
                      
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                skill,
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppStyles.text(isDark),
                                ),
                              ),
                              AppSpacing.gap2,
                              Text(
                                '${AppStrings.ability}: $abilityName',
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppStyles.textSecondary(isDark),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: AppSpacing.symmetricH10V6,
                              decoration: BoxDecoration(
                                color: (bonus >= 0
                                        ? AppStyles.success
                                        : AppStyles.gameHighlightRed(isDark))
                                    .withOpacity(0.18),
                                borderRadius: AppRadii.smallRadius,
                                border: Border.all(
                                  color: bonus >= 0
                                      ? AppStyles.success.withOpacity(0.3)
                                      : AppStyles.gameHighlightRed(isDark)
                                          .withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                modifierText,
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  color: bonus >= 0
                                      ? AppStyles.success
                                      : AppStyles.gameHighlightRed(isDark),
                                ),
                              ),
                            ),
                            AppSpacing.w8,
                            if (exp)
                              Container(
                                padding: AppSpacing.inkIconInsetMedium,
                                decoration: BoxDecoration(
                                  color: AppStyles.gold.withOpacity(0.18),
                                  borderRadius: AppRadii.smallRadius,
                                  border: Border.all(
                                    color: AppStyles.gold.withOpacity(0.4),
                                    width: 1,
                                  ),
                                ),
                                child: Icon(
                                  Icons.star,
                                  color: AppStyles.gold,
                                  size: 18,
                                ),
                              ),
                            if (prof && !exp)
                              Container(
                                padding: AppSpacing.inkIconInsetMedium,
                                decoration: BoxDecoration(
                                  color: AppStyles.success.withOpacity(0.18),
                                  borderRadius: AppRadii.smallRadius,
                                  border: Border.all(
                                    color: AppStyles.success.withOpacity(0.4),
                                    width: 1,
                                  ),
                                ),
                                child: Icon(
                                  Icons.check_circle,
                                  color: AppStyles.success,
                                  size: 18,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
