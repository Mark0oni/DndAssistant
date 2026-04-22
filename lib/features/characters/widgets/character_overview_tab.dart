import 'package:flutter/material.dart';
import '../../../domain/models/character/character_model.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/character_constants.dart';
import '../../../core/utils/character_calculations.dart';
import '../../../core/widgets/app_surface.dart';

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
    final textTheme = Theme.of(context).textTheme;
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
        AppSurface(
          isDark: isDark,
          variant: AppSurfaceVariant.card,
          padding: AppSpacing.large,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: AppSpacing.all10,
                    decoration: BoxDecoration(
                      color: AppStyles.sectionLeadIconBackground(isDark),
                      borderRadius: AppRadii.smallRadius,
                      border: Border.all(
                        color: AppStyles.sectionLeadIconBorder(isDark),
                        width: 1.5,
                      ),
                      
                    ),
                    child: Icon(Icons.info_outline,
                        color: AppStyles.sectionLeadIconTint(isDark), size: 22),
                  ),
                  AppSpacing.w12,
                  Expanded(
                    child: Text(
                      AppStrings.characterInfo,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppStyles.text(isDark),
                      ),
                    ),
                  ),
                ],
              ),
              AppSpacing.gap16,
              Text(
                '${character.race} • ${character.characterClass}',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppStyles.text(isDark),
                ),
              ),
              AppSpacing.gap6,
              Text(
                '${AppStrings.level} ${character.level} • ${AppStrings.proficiencyBonus} ${CharacterCalculations.formatModifier(CharacterCalculations.proficiencyBonus(character))}',
                style: textTheme.bodySmall?.copyWith(color: secondary),
              ),
              AppSpacing.gap6,
              Text(
                '${AppStrings.background}: ${character.background} • ${AppStrings.alignment}: ${character.alignment}',
                style: textTheme.bodySmall?.copyWith(color: secondary),
              ),
              AppSpacing.gap10,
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
                    Icon(
                      Icons.remove_red_eye,
                      color: AppStyles.sectionLeadIconTint(isDark),
                      size: 20,
                    ),
                    AppSpacing.w10,
                    Expanded(
                      child: Text(
                        '${AppStrings.passivePerception}: $passivePerception',
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppStyles.text(isDark),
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
        AppSpacing.gap12,
        AppSurface(
          isDark: isDark,
          variant: AppSurfaceVariant.card,
          padding: AppSpacing.large,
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
                  AppSpacing.w10,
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
              AppSpacing.gap10,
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
                  AppSpacing.w10,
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
        AppSpacing.gap12,
        AppSurface(
          isDark: isDark,
          variant: AppSurfaceVariant.card,
          padding: AppSpacing.large,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: AppSpacing.all10,
                    decoration: BoxDecoration(
                      color: AppStyles.sectionLeadIconBackground(isDark),
                      borderRadius: AppRadii.smallRadius,
                      border: Border.all(
                        color: AppStyles.sectionLeadIconBorder(isDark),
                        width: 1.5,
                      ),
                      
                    ),
                    child: Icon(Icons.fitness_center,
                        color: AppStyles.sectionLeadIconTint(isDark), size: 22),
                  ),
                  AppSpacing.w12,
                  Text(
                    AppStrings.abilities,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppStyles.text(isDark),
                    ),
                  ),
                ],
              ),
              AppSpacing.gap16,
              LayoutBuilder(builder: (ctx, cst) {
                const crossAxisCount = 3;
                const itemCount = 6;
                final rowCount = (itemCount / crossAxisCount).ceil();
                const crossAxisSpacing = AppSpacing.gridGap6;
                const mainAxisSpacing = AppSpacing.gridGap6;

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
                          borderRadius: AppRadii.smallRadius,
                          child: Container(
                            padding: AppSpacing.gridCellTight,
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
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  abilityName,
                                  style: textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: AppStyles.textSecondary(isDark),
                                    height: 1.0,
                                    letterSpacing: 0.5,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                AppSpacing.gap2,
                                Text(
                                  '$score',
                                  style: textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    height: 1.0,
                                    color: AppStyles.text(isDark),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                AppSpacing.gap1,
                                Container(
                                  padding: AppSpacing.modifierPill,
                                  decoration: BoxDecoration(
                                    color: (mod >= 0
                                            ? AppStyles.success
                                            : AppStyles.gameHighlightRed(isDark))
                                        .withOpacity(0.18),
                                    borderRadius: AppRadii.smallRadius,
                                    border: Border.all(
                                      color: mod >= 0
                                          ? AppStyles.success.withOpacity(0.3)
                                          : AppStyles.gameHighlightRed(isDark)
                                              .withOpacity(0.3),
                                      width: 1,
                                    ),
                                  ),
                                  child: Text(
                                    modifierText,
                                    style: textTheme.labelSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: mod >= 0
                                          ? AppStyles.success
                                          : AppStyles.gameHighlightRed(isDark),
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
        AppSpacing.gap12,
        AppSurface(
          isDark: isDark,
          variant: AppSurfaceVariant.card,
          padding: AppSpacing.large,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: AppSpacing.all10,
                    decoration: BoxDecoration(
                      color: AppStyles.sectionLeadIconBackground(isDark),
                      borderRadius: AppRadii.smallRadius,
                      border: Border.all(
                        color: AppStyles.sectionLeadIconBorder(isDark),
                        width: 1.5,
                      ),
                      
                    ),
                    child: Icon(Icons.save,
                        color: AppStyles.sectionLeadIconTint(isDark), size: 22),
                  ),
                  AppSpacing.w12,
                  Text(
                    AppStrings.savingThrows,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppStyles.text(isDark),
                    ),
                  ),
                ],
              ),
              AppSpacing.gap10,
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
                      borderRadius: AppRadii.pillRadius,
                      child: Container(
                        padding: AppSpacing.horizontalSmall,
                        decoration: BoxDecoration(
                          color: (prof
                                  ? AppStyles.primaryAccent(isDark)
                                  : AppStyles.steel)
                              .withOpacity(isDark ? 0.18 : 0.12),
                          borderRadius: AppRadii.pillRadius,
                          border: Border.all(
                            color: prof
                                ? AppStyles.primaryAccent(isDark).withOpacity(0.3)
                                : AppStyles.steel.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$abilityName $modifierText',
                              style: textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: prof
                                    ? AppStyles.primaryAccent(isDark)
                                    : AppStyles.text(isDark),
                              ),
                            ),
                            if (prof) ...[
                              AppSpacing.w6,
                              Icon(
                                Icons.check_circle,
                                size: 16,
                                color: AppStyles.primaryAccent(isDark),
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
        AppSpacing.gap12,
        AppSurface(
          isDark: isDark,
          variant: AppSurfaceVariant.card,
          padding: AppSpacing.large,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: AppSpacing.all10,
                    decoration: BoxDecoration(
                      color: AppStyles.sectionLeadIconBackground(isDark),
                      borderRadius: AppRadii.smallRadius,
                      border: Border.all(
                        color: AppStyles.sectionLeadIconBorder(isDark),
                        width: 1.5,
                      ),
                      
                    ),
                    child: Icon(Icons.medical_services,
                        color: AppStyles.sectionLeadIconTint(isDark), size: 22),
                  ),
                  AppSpacing.w12,
                  Text(
                    AppStrings.conditions,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppStyles.text(isDark),
                    ),
                  ),
                ],
              ),
              AppSpacing.gap10,
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: CharacterConstants.conditionsAll.map((condition) {
                  final selected = character.conditions.contains(condition);
                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: readOnly ? null : () => onToggleCondition(condition),
                      borderRadius: AppRadii.pillRadius,
                      child: Container(
                        padding: AppSpacing.horizontalSmall,
                        decoration: BoxDecoration(
                          color: (selected
                                  ? AppStyles.primaryAccent(isDark)
                                  : AppStyles.steel)
                              .withOpacity(isDark ? 0.18 : 0.12),
                          borderRadius: AppRadii.pillRadius,
                          border: Border.all(
                            color: selected
                                ? AppStyles.primaryAccent(isDark)
                                    .withOpacity(0.3)
                                : AppStyles.steel.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          condition,
                          style: textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: selected
                                ? AppStyles.primaryAccent(isDark)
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
        borderRadius: AppRadii.smallRadius,
        child: Container(
          padding: AppSpacing.levelStepperPanel,
          decoration: BoxDecoration(
            color: (isDark ? Colors.white : Colors.black).withOpacity(0.08),
            borderRadius: AppRadii.smallRadius,
            border: Border.all(
              color: (isDark ? Colors.white : Colors.black).withOpacity(0.18),
              width: 1,
            ),
            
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
                  color: AppStyles.primaryAccent(isDark),
                ),
                AppSpacing.gap4,
              ],
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppStyles.textSecondary(isDark),
                  height: 1.0,
                  letterSpacing: 0.5,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              AppSpacing.gap2,
              Text(
                value,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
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
