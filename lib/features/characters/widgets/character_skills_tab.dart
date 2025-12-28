import 'package:flutter/material.dart';
import '../../../domain/models/character/character_model.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/character_constants.dart';
import '../../../core/utils/character_calculations.dart';
import '../../../core/widgets/fantasy_decorations.dart';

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
    return FantasyCard(
      isDark: isDark,
      padding: const EdgeInsets.all(20),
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
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: readOnly ? null : () => onEditSkill(skill),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          (isDark ? Colors.white : Colors.black)
                              .withOpacity(0.12),
                          (isDark ? Colors.white : Colors.black)
                              .withOpacity(0.06),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: (isDark ? Colors.white : Colors.black)
                            .withOpacity(0.18),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: (isDark ? Colors.black : Colors.white)
                              .withOpacity(0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                skill,
                                style: AppStyles.body(isDark).copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${AppStrings.ability}: $abilityName',
                                style: AppStyles.bodySmall(isDark).copyWith(
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: bonus >= 0
                                      ? [
                                          AppStyles.success
                                              .withOpacity(0.25),
                                          AppStyles.success
                                              .withOpacity(0.15),
                                        ]
                                      : [
                                          AppStyles.error.withOpacity(0.25),
                                          AppStyles.error.withOpacity(0.15),
                                        ],
                                ),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: bonus >= 0
                                      ? AppStyles.success.withOpacity(0.3)
                                      : AppStyles.error.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                modifierText,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  color: bonus >= 0
                                      ? AppStyles.success
                                      : AppStyles.error,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (exp)
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      AppStyles.gold.withOpacity(0.3),
                                      AppStyles.gold.withOpacity(0.2),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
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
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      AppStyles.success.withOpacity(0.3),
                                      AppStyles.success.withOpacity(0.2),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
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
