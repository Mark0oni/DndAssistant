import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../../domain/models/character/character_model.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/character_constants.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/theme/character_creation_sheet_styles.dart';
import '../../../core/utils/character_calculations.dart';
import '../../../core/utils/character_class_icon.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../core/widgets/section_toolbar.dart';
import '../../profile/widgets/avatar_widget.dart';
import '../../profile/widgets/profile_role_pill.dart';
import '../theory/character_creation_theory_help_button.dart';
import 'ability_spread_points_banner_card.dart';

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

  final AbilitySpreadPointsBanner? abilitySpreadBanner;
  final VoidCallback onTheoryAbilities;
  final VoidCallback onTheoryBattleStats;
  final VoidCallback onTheorySavingThrows;
  final VoidCallback onTheoryConditions;
  final VoidCallback onTheoryProficiencyPassive;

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
    required this.abilitySpreadBanner,
    required this.onTheoryAbilities,
    required this.onTheoryBattleStats,
    required this.onTheorySavingThrows,
    required this.onTheoryConditions,
    required this.onTheoryProficiencyPassive,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final skillBonus = CharacterCalculations.skillBonus(
      character,
      AppStrings.perceptionSkill,
      CharacterConstants.skillAbility[AppStrings.perceptionSkill] ?? 'wis',
    );
    final passivePerception = CharacterCalculations.passivePerception(
      character,
      skillBonus,
    );
    final hpColor = _getHpColor(character.currentHp, character.maxHp, isDark);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _CharacterInfoCard(
          character: character,
          isDark: isDark,
          passivePerception: passivePerception,
          onTheoryProficiencyPassive: onTheoryProficiencyPassive,
        ),
        AppSpacing.gap12,
        SectionToolbar(
          isDark: isDark,
          title: AppStrings.statsSectionTitle,
          subtitle:
              '${AppStrings.armorClass} • ${AppStrings.speed} • ${AppStrings.hitPoints} • ${AppStrings.hitDice}',
          icon: Icons.monitor_heart_outlined,
          headingAction: CharacterCreationTheoryHelpButton(
            onPressed: onTheoryBattleStats,
            tooltipLabel:
                AppStrings.characterCreationTheoryHelpSemanticsHint,
            isDark: isDark,
          ),
        ),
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
                      value: '${character.speed} ${AppStrings.speedFeetShort}',
                      onTap: readOnly ? null : onEditSpeed,
                      icon: Icons.directions_run,
                      isDark: isDark,
                      accentColor: AppStyles.info,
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
                      accentColor: hpColor,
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
        SectionToolbar(
          isDark: isDark,
          title: AppStrings.abilities,
          subtitle: AppStrings.abilitiesSheetSubtitle,
          icon: Icons.fitness_center,
          headingAction: CharacterCreationTheoryHelpButton(
            onPressed: onTheoryAbilities,
            tooltipLabel:
                AppStrings.characterCreationTheoryHelpTooltipAbilities,
            isDark: isDark,
          ),
        ),
        if (abilitySpreadBanner != null)
          AbilitySpreadPointsBannerCard(
            banner: abilitySpreadBanner!,
            isDark: isDark,
          ),
        if (abilitySpreadBanner != null) AppSpacing.gap12,
        AppSurface(
          isDark: isDark,
          variant: AppSurfaceVariant.card,
          padding: AppSpacing.large,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LayoutBuilder(builder: (ctx, cst) {
                const crossAxisCount = 3;
                const itemCount = 6;
                final rowCount = (itemCount / crossAxisCount).ceil();
                const crossAxisSpacing = AppSpacing.gridGap6;
                const mainAxisSpacing = AppSpacing.gridGap6;
                const childAspectRatio = 0.95;

                double maxInnerW = cst.maxWidth;
                if (!maxInnerW.isFinite) {
                  maxInnerW = MediaQuery.sizeOf(ctx).width;
                }
                maxInnerW = maxInnerW.clamp(1.0, 1e6);
                final rowGapsWidth =
                    crossAxisSpacing * (crossAxisCount - 1);
                final availableWidth = math.max(
                  1.0,
                  (maxInnerW - rowGapsWidth) / crossAxisCount,
                );
                final itemHeight = math.max(
                  1.0,
                  availableWidth / childAspectRatio,
                );
                final totalHeight = math.max(
                  1.0,
                  itemHeight * rowCount +
                      mainAxisSpacing * (rowCount - 1),
                );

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
                          onTap:
                              readOnly ? null : () => onEditAbility(abilityKey),
                          borderRadius: AppRadii.smallRadius,
                          child: Container(
                            padding: AppSpacing.gridCellTight,
                            decoration: AppStyles.nestedTileDecoration(isDark),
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
                                  maxLines: 2,
                                  softWrap: true,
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
                                            ? AppStyles.success(isDark)
                                            : AppStyles.gameHighlightRed(
                                                isDark))
                                        .withOpacity(0.18),
                                    borderRadius: AppRadii.smallRadius,
                                    border: Border.all(
                                      color: mod >= 0
                                          ? AppStyles.success(isDark)
                                              .withOpacity(0.3)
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
                                          ? AppStyles.success(isDark)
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
        SectionToolbar(
          isDark: isDark,
          title: AppStrings.savingThrows,
          subtitle: AppStrings.savingThrowsSheetSubtitle,
          icon: Icons.save,
          headingAction: CharacterCreationTheoryHelpButton(
            onPressed: onTheorySavingThrows,
            tooltipLabel:
                AppStrings.characterCreationTheoryHelpSemanticsHint,
            isDark: isDark,
          ),
        ),
        AppSurface(
          isDark: isDark,
          variant: AppSurfaceVariant.card,
          padding: AppSpacing.large,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                  final modifierText =
                      CharacterCalculations.formatModifier(bonus);
                  final saveAccent = hpColor;

                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap:
                          readOnly ? null : () => onToggleSaveProf(abilityKey),
                      borderRadius: AppRadii.pillRadius,
                      child: Container(
                        padding: AppSpacing.horizontalSmall,
                        decoration: BoxDecoration(
                          color: (prof ? saveAccent : AppStyles.steel)
                              .withOpacity(isDark ? 0.18 : 0.12),
                          borderRadius: AppRadii.pillRadius,
                          border: Border.all(
                            color: prof
                                ? saveAccent.withOpacity(0.3)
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
                                color:
                                    prof ? saveAccent : AppStyles.text(isDark),
                              ),
                            ),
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
        SectionToolbar(
          isDark: isDark,
          title: AppStrings.conditions,
          subtitle: AppStrings.conditionsSheetSubtitle,
          icon: Icons.medical_services,
          headingAction: CharacterCreationTheoryHelpButton(
            onPressed: onTheoryConditions,
            tooltipLabel:
                AppStrings.characterCreationTheoryHelpSemanticsHint,
            isDark: isDark,
          ),
        ),
        AppSurface(
          isDark: isDark,
          variant: AppSurfaceVariant.card,
          padding: AppSpacing.large,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: CharacterConstants.conditionsAll.map((condition) {
                  final selected = character.conditions.contains(condition);
                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap:
                          readOnly ? null : () => onToggleCondition(condition),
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

  Color _getHpColor(int current, int max, bool isDarkTheme) {
    final percentage = max <= 0 ? 0.0 : current / max;
    if (percentage > 0.5) return AppStyles.success(isDarkTheme);
    if (percentage > 0.25) return AppStyles.warning(isDarkTheme);
    return AppStyles.gameHighlightRed(isDarkTheme);
  }
}

class _CharacterInfoCard extends StatelessWidget {
  final Character character;
  final bool isDark;
  final int passivePerception;
  final VoidCallback onTheoryProficiencyPassive;

  const _CharacterInfoCard({
    required this.character,
    required this.isDark,
    required this.passivePerception,
    required this.onTheoryProficiencyPassive,
  });

  @override
  Widget build(BuildContext context) {
    final ringColor = AppStyles.textSecondary(isDark);
    final proficiency = CharacterCalculations.formatModifier(
      CharacterCalculations.proficiencyBonus(character),
    );

    return AppSurface(
      isDark: isDark,
      variant: AppSurfaceVariant.card,
      padding: AppSpacing.large,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: AppSpacing.inkIconInsetMedium,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: ringColor.withOpacity(isDark ? 0.2 : 0.14),
            ),
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppStyles.sectionLeadIconBorder(isDark),
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: AvatarWidget(
                avatarUrl: character.portraitUrl,
                username: character.name,
                radius: 30,
                isDark: isDark,
                placeholderIcon: character.characterClass.trim().isNotEmpty
                    ? characterClassIcon(character.characterClass)
                    : null,
              ),
            ),
          ),
          AppSpacing.gap8,
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              ProfileRolePill(
                isDark: isDark,
                text: character.characterClass,
                icon: characterClassIcon(character.characterClass),
                color: AppStyles.primaryAccent(isDark),
              ),
              ProfileRolePill(
                isDark: isDark,
                text: character.race,
                icon: Icons.face_outlined,
                color: AppStyles.bronze,
              ),
              ProfileRolePill(
                isDark: isDark,
                text: AppStrings.characterCardLevelShort(character.level),
                icon: Icons.military_tech,
                color: AppStyles.gold(isDark),
              ),
            ],
          ),
          AppSpacing.gap12,
          Container(
            padding: AppSpacing.symmetricH14V12,
            decoration: BoxDecoration(
              color: AppStyles.textSecondary(isDark)
                  .withOpacity(isDark ? 0.10 : 0.06),
              borderRadius: AppRadii.mediumRadius,
              border: Border.all(
                color: AppStyles.textSecondary(isDark).withOpacity(0.18),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                _CharacterInfoRow(
                  isDark: isDark,
                  icon: Icons.menu_book_outlined,
                  label: AppStrings.background,
                  value: character.background,
                ),
                AppSpacing.gap8,
                Container(
                  height: 1,
                  color: AppStyles.textSecondary(isDark).withOpacity(0.18),
                ),
                AppSpacing.gap8,
                _CharacterInfoRow(
                  isDark: isDark,
                  icon: Icons.balance_outlined,
                  label: AppStrings.alignment,
                  value: character.alignment,
                ),
              ],
            ),
          ),
          AppSpacing.gap10,
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  label: AppStrings.proficiencyBonus,
                  value: proficiency,
                  icon: Icons.military_tech_outlined,
                  isDark: isDark,
                  accentColor: AppStyles.primaryAccent(isDark),
                  onTheoryHelp: onTheoryProficiencyPassive,
                ),
              ),
              AppSpacing.w10,
              Expanded(
                child: _StatTile(
                  label: AppStrings.passivePerception,
                  value: '$passivePerception',
                  icon: Icons.remove_red_eye_outlined,
                  isDark: isDark,
                  accentColor: AppStyles.info,
                  onTheoryHelp: onTheoryProficiencyPassive,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CharacterInfoRow extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final String label;
  final String value;

  const _CharacterInfoRow({
    required this.isDark,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          icon,
          size: 18,
          color: AppStyles.sectionLeadIconTint(isDark),
        ),
        AppSpacing.w8,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                label,
                style: textTheme.labelMedium?.copyWith(
                  color: AppStyles.textSecondary(isDark),
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
              AppSpacing.gap2,
              Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppStyles.text(isDark),
                  fontWeight: FontWeight.w800,
                ),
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
  final Color? accentColor;
  final VoidCallback? onTheoryHelp;

  const _StatTile({
    required this.label,
    required this.value,
    this.onTap,
    this.icon,
    required this.isDark,
    this.accentColor,
    this.onTheoryHelp,
  });

  @override
  Widget build(BuildContext context) {
    final accent = accentColor;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.smallRadius,
        child: Container(
          padding: AppSpacing.levelStepperPanel,
          decoration:
              AppStyles.nestedTileDecoration(isDark, accent: accent),
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      Icon(
                        icon,
                        size: 20,
                        color: accent ?? AppStyles.primaryAccent(isDark),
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
                            color: accent ?? AppStyles.text(isDark),
                          ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (onTheoryHelp != null)
                Positioned(
                  top: -4,
                  right: -4,
                  child: Tooltip(
                    message:
                        AppStrings.characterCreationTheoryHelpSemanticsHint,
                    child: Semantics(
                      button: true,
                      label: AppStrings.characterCreationTheoryHelpSemanticsHint,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints.tightFor(
                          width: 36,
                          height: 36,
                        ),
                        onPressed: onTheoryHelp,
                        style:
                            CharacterCreationSheetStyles.helpIconButtonStyle(
                                isDark),
                        iconSize: CharacterCreationSheetStyles.helpIconSize,
                        icon: Icon(
                          Icons.help_outline_rounded,
                          color: CharacterCreationSheetStyles
                              .mutedHelpIconColor(isDark),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
