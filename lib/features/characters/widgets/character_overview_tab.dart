import 'package:flutter/material.dart';
import '../../../domain/models/character/character_model.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/character_constants.dart';
import '../../../core/utils/character_calculations.dart';
import '../../../core/widgets/fantasy_decorations.dart';

/// Виджет таба обзора персонажа
class CharacterOverviewTab extends StatelessWidget {
  final Character character;
  final bool isDark;
  final bool readOnly;
  final Function(String) onEditAbility;
  final VoidCallback onEditArmorClass;
  final VoidCallback onEditSpeed;
  final VoidCallback onEditHp;
  final VoidCallback onEditHitDice;
  final Function(String) onToggleSaveProf;
  final Function(String) onToggleCondition;

  const CharacterOverviewTab({
    super.key,
    required this.character,
    required this.isDark,
    required this.readOnly,
    required this.onEditAbility,
    required this.onEditArmorClass,
    required this.onEditSpeed,
    required this.onEditHp,
    required this.onEditHitDice,
    required this.onToggleSaveProf,
    required this.onToggleCondition,
  });

  @override
  Widget build(BuildContext context) {
    final secondary = AppStyles.textSecondary(isDark);
    final skillBonus = CharacterCalculations.skillBonus(
      character,
      'Внимательность',
      CharacterConstants.skillAbility['Внимательность'] ?? 'wis',
    );
    final passivePerception = CharacterCalculations.passivePerception(
      character,
      skillBonus,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FantasyCard(
          isDark: isDark,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppStyles.primary.withOpacity(isDark ? 0.3 : 0.2),
                          AppStyles.primary.withOpacity(isDark ? 0.2 : 0.12),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppStyles.primary.withOpacity(0.3),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppStyles.primary.withOpacity(0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(Icons.info_outline,
                        color: AppStyles.primary, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      AppStrings.characterInfo,
                      style: AppStyles.titleMedium(isDark).copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                '${character.race} • ${character.characterClass}',
                style: AppStyles.body(isDark).copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${AppStrings.level} ${character.level} • ${AppStrings.proficiencyBonus} ${CharacterCalculations.formatModifier(CharacterCalculations.proficiencyBonus(character))}',
                style: TextStyle(color: secondary),
              ),
              const SizedBox(height: 6),
              Text(
                '${AppStrings.background}: ${character.background} • ${AppStrings.alignment}: ${character.alignment}',
                style: TextStyle(color: secondary),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppStyles.primary.withOpacity(isDark ? 0.25 : 0.18),
                      AppStyles.primary.withOpacity(isDark ? 0.15 : 0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppStyles.primary.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.remove_red_eye,
                      color: AppStyles.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${AppStrings.passivePerception}: $passivePerception',
                        style: AppStyles.body(isDark).copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        FantasyCard(
          isDark: isDark,
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _StatTile(
                      label: AppStrings.armorClass,
                      value: '${character.armorClass}',
                      onTap: readOnly ? null : onEditArmorClass,
                      icon: Icons.shield_outlined,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatTile(
                      label: AppStrings.speed,
                      value: '${character.speed} фт',
                      onTap: readOnly ? null : onEditSpeed,
                      icon: Icons.directions_run,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _StatTile(
                      label: AppStrings.hitPoints,
                      value: '${character.currentHp}/${character.maxHp}',
                      onTap: readOnly ? null : onEditHp,
                      icon: Icons.favorite_border,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatTile(
                      label: AppStrings.hitDice,
                      value:
                          '${character.hitDiceUsed}/${character.level} ${character.hitDiceType}',
                      onTap: readOnly ? null : onEditHitDice,
                      icon: Icons.casino_outlined,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        FantasyCard(
          isDark: isDark,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppStyles.primary.withOpacity(isDark ? 0.3 : 0.2),
                          AppStyles.primary.withOpacity(isDark ? 0.2 : 0.12),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppStyles.primary.withOpacity(0.3),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppStyles.primary.withOpacity(0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(Icons.fitness_center,
                        color: AppStyles.primary, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    AppStrings.abilities,
                    style: AppStyles.titleMedium(isDark).copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              LayoutBuilder(builder: (ctx, cst) {
                final crossAxisCount = 3;
                final itemCount = 6;
                final rowCount = (itemCount / crossAxisCount).ceil();
                final crossAxisSpacing = 6.0;
                final mainAxisSpacing = 6.0;

                final availableWidth = (cst.maxWidth -
                        (crossAxisSpacing * (crossAxisCount - 1))) /
                    crossAxisCount;

                final childAspectRatio = 0.95;
                final itemHeight = availableWidth / childAspectRatio;

                final totalHeight = (itemHeight * rowCount) +
                    (mainAxisSpacing * (rowCount - 1));

                return SizedBox(
                  height: totalHeight,
                  child: GridView.count(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: crossAxisSpacing,
                    mainAxisSpacing: mainAxisSpacing,
                    childAspectRatio: childAspectRatio,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    children: ['str', 'dex', 'con', 'int', 'wis', 'cha']
                        .map((abilityKey) {
                      final score = CharacterCalculations.abilityScore(
                        character,
                        abilityKey,
                      );
                      final mod = CharacterCalculations.abilityModifier(score);
                      final modifierText = mod >= 0 ? '+$mod' : '$mod';
                      final abilityName =
                          CharacterConstants.abilityNames[abilityKey] ?? '';

                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: readOnly ? null : () => onEditAbility(abilityKey),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 6,
                              horizontal: 4,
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
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  abilityName,
                                  style: AppStyles.bodySmall(isDark).copyWith(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: AppStyles.textSecondary(isDark),
                                    height: 1.0,
                                    letterSpacing: 0.5,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '$score',
                                  style: AppStyles.body(isDark).copyWith(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    height: 1.0,
                                    color: AppStyles.text(isDark),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 1),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: mod >= 0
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
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: mod >= 0
                                          ? AppStyles.success.withOpacity(0.3)
                                          : AppStyles.error.withOpacity(0.3),
                                      width: 1,
                                    ),
                                  ),
                                  child: Text(
                                    modifierText,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: mod >= 0
                                          ? AppStyles.success
                                          : AppStyles.error,
                                      height: 1.0,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 12),
        FantasyCard(
          isDark: isDark,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppStyles.primary.withOpacity(isDark ? 0.3 : 0.2),
                          AppStyles.primary.withOpacity(isDark ? 0.2 : 0.12),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppStyles.primary.withOpacity(0.3),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppStyles.primary.withOpacity(0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(Icons.save, color: AppStyles.primary, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    AppStrings.savingThrows,
                    style: AppStyles.titleMedium(isDark).copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ['str', 'dex', 'con', 'int', 'wis', 'cha']
                    .map((abilityKey) {
                  final bonus = CharacterCalculations.savingThrowBonus(
                    character,
                    abilityKey,
                  );
                  final prof = character.savingThrows[abilityKey] == true;
                  final abilityName =
                      CharacterConstants.abilityNames[abilityKey] ?? '';
                  final modifierText = CharacterCalculations.formatModifier(bonus);

                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: readOnly ? null : () => onToggleSaveProf(abilityKey),
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          gradient: prof
                              ? LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppStyles.primary
                                        .withOpacity(isDark ? 0.25 : 0.18),
                                    AppStyles.primary
                                        .withOpacity(isDark ? 0.15 : 0.1),
                                  ],
                                )
                              : LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppStyles.steel
                                        .withOpacity(isDark ? 0.3 : 0.2),
                                    AppStyles.steel
                                        .withOpacity(isDark ? 0.2 : 0.12),
                                  ],
                                ),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: prof
                                ? AppStyles.primary.withOpacity(0.3)
                                : AppStyles.steel.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$abilityName $modifierText',
                              style: AppStyles.bodySmall(isDark).copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: prof
                                    ? AppStyles.primary
                                    : AppStyles.text(isDark),
                              ),
                            ),
                            if (prof) ...[
                              const SizedBox(width: 6),
                              Icon(
                                Icons.check_circle,
                                size: 16,
                                color: AppStyles.primary,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        FantasyCard(
          isDark: isDark,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppStyles.primary.withOpacity(isDark ? 0.3 : 0.2),
                          AppStyles.primary.withOpacity(isDark ? 0.2 : 0.12),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppStyles.primary.withOpacity(0.3),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppStyles.primary.withOpacity(0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(Icons.medical_services,
                        color: AppStyles.primary, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    AppStrings.conditions,
                    style: AppStyles.titleMedium(isDark).copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: CharacterConstants.conditionsAll.map((condition) {
                  final selected = character.conditions.contains(condition);
                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: readOnly ? null : () => onToggleCondition(condition),
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          gradient: selected
                              ? LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppStyles.error
                                        .withOpacity(isDark ? 0.25 : 0.18),
                                    AppStyles.error
                                        .withOpacity(isDark ? 0.15 : 0.1),
                                  ],
                                )
                              : LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppStyles.steel
                                        .withOpacity(isDark ? 0.3 : 0.2),
                                    AppStyles.steel
                                        .withOpacity(isDark ? 0.2 : 0.12),
                                  ],
                                ),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: selected
                                ? AppStyles.error.withOpacity(0.3)
                                : AppStyles.steel.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          condition,
                          style: AppStyles.bodySmall(isDark).copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: selected
                                ? AppStyles.error
                                : AppStyles.text(isDark),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool isDark;

  const _StatTile({
    required this.label,
    required this.value,
    this.onTap,
    this.icon,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: 8,
            horizontal: 6,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                (isDark ? Colors.white : Colors.black).withOpacity(0.12),
                (isDark ? Colors.white : Colors.black).withOpacity(0.06),
              ],
            ),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: (isDark ? Colors.white : Colors.black).withOpacity(0.18),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: (isDark ? Colors.black : Colors.white).withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 20,
                  color: AppStyles.primary,
                ),
                const SizedBox(height: 4),
              ],
              Text(
                label,
                style: AppStyles.bodySmall(isDark).copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppStyles.textSecondary(isDark),
                  height: 1.0,
                  letterSpacing: 0.5,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppStyles.body(isDark).copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  height: 1.0,
                  color: AppStyles.text(isDark),
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
