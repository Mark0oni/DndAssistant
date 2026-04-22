import 'package:flutter/material.dart';
import '../../../domain/models/character/character_model.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/character_calculations.dart';
import '../../../core/widgets/app_surface.dart';

/// Виджет таба заклинаний персонажа
class CharacterSpellsTab extends StatelessWidget {
  final Character character;
  final bool isDark;
  final bool readOnly;
  final Function(String?) onSpellcastingAbilityChanged;
  final Function(int) onEditSpellSlot;

  const CharacterSpellsTab({
    super.key,
    required this.character,
    required this.isDark,
    required this.readOnly,
    required this.onSpellcastingAbilityChanged,
    required this.onEditSpellSlot,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final secondary = AppStyles.textSecondary(isDark);
    final ability = character.spellcastingAbility;
    final mod = CharacterCalculations.spellModifier(character);
    final dc = (ability == null)
        ? AppStrings.dash
        : '${CharacterCalculations.spellSaveDc(character)}';
    final atk = (ability == null)
        ? AppStrings.dash
        : CharacterCalculations.formatModifier(
            CharacterCalculations.spellAttackBonus(character),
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
                    child: Icon(Icons.auto_awesome,
                        color: AppStyles.sectionLeadIconTint(isDark), size: 22),
                  ),
                  AppSpacing.w12,
                  Text(
                    AppStrings.magic,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppStyles.text(isDark),
                    ),
                  ),
                ],
              ),
                AppSpacing.gap12,
                ClipRRect(
                  borderRadius: AppRadii.smallRadius,
                  child: Container(
                    decoration: BoxDecoration(
                      color: (ability != null
                              ? (isDark ? Colors.white : Colors.black)
                                  .withOpacity(0.08)
                              : AppStyles.steel.withOpacity(isDark ? 0.18 : 0.12)),
                      borderRadius: AppRadii.smallRadius,
                      border: Border.all(
                        color: ability != null
                            ? (isDark ? Colors.white : Colors.black)
                                .withOpacity(0.18)
                            : AppStyles.steel.withOpacity(0.3),
                        width: 1,
                      ),
                      
                    ),
                    child: DropdownButtonFormField<String?>(
                      value: ability,
                      isExpanded: true,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        focusedErrorBorder: InputBorder.none,
                        contentPadding: AppSpacing.dropdownFieldContent,
                        isDense: false,
                        filled: false,
                        fillColor: Colors.transparent,
                        labelText: AppStrings.spellcastingAbility,
                        labelStyle: textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppStyles.textSecondary(isDark),
                          letterSpacing: 0.5,
                        ),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: null,
                          child: Text(AppStrings.dash),
                        ),
                        DropdownMenuItem(
                          value: 'int',
                          child: Text(AppStrings.intelligence),
                        ),
                        DropdownMenuItem(
                          value: 'wis',
                          child: Text(AppStrings.wisdom),
                        ),
                        DropdownMenuItem(
                          value: 'cha',
                          child: Text(AppStrings.charisma),
                        ),
                      ],
                      onChanged: readOnly ? null : onSpellcastingAbilityChanged,
                      dropdownColor: AppStyles.card(isDark),
                      icon: Padding(
                        padding: AppSpacing.trailingIconInset,
                        child: Icon(
                          Icons.arrow_drop_down,
                          color: ability != null
                              ? secondary
                              : AppStyles.steel.withOpacity(0.7),
                        ),
                      ),
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: ability != null
                            ? AppStyles.text(isDark)
                            : AppStyles.steel.withOpacity(0.7),
                      ),
                    ),
                  ),
                ),
                AppSpacing.gap12,
                Row(
                  children: [
                    Expanded(
                      child: _StatTile(
                        label: AppStrings.spellModifier,
                        value: ability == null
                            ? AppStrings.dash
                            : CharacterCalculations.formatModifier(mod),
                        isDark: isDark,
                      ),
                    ),
                    AppSpacing.w8,
                    Expanded(
                      child: _StatTile(
                        label: 'DC',
                        value: dc,
                        isDark: isDark,
                      ),
                    ),
                    AppSpacing.w8,
                    Expanded(
                      child: _StatTile(
                        label: AppStrings.spellAttack,
                        value: atk,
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
                    child: Icon(Icons.auto_awesome,
                        color: AppStyles.sectionLeadIconTint(isDark), size: 22),
                  ),
                  AppSpacing.w12,
                  Text(
                    'Ячейки заклинаний',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppStyles.text(isDark),
                    ),
                  ),
                ],
              ),
              AppSpacing.gap12,
              _SlotsGrid(
                  character: character,
                  isDark: isDark,
                  readOnly: readOnly,
                  onEditSlot: onEditSpellSlot,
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
  final bool isDark;

  const _StatTile({
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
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
          Text(
            value,
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w900,
              height: 1.0,
              color: AppStyles.text(isDark),
            ),
            textAlign: TextAlign.center,
          ),
          AppSpacing.gap2,
          Text(
            label,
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
        ],
      ),
    );
  }
}

class _SlotsGrid extends StatelessWidget {
  final Character character;
  final bool isDark;
  final bool readOnly;
  final Function(int) onEditSlot;

  const _SlotsGrid({
    required this.character,
    required this.isDark,
    required this.readOnly,
    required this.onEditSlot,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final tiles = <Widget>[];
    for (int lvl = 1; lvl <= 9; lvl++) {
      final key = '$lvl';
      final slot = character.spellSlots[key] ?? {'max': 0, 'used': 0};
      final max = (slot['max'] ?? 0).clamp(0, 99);
      final used = (slot['used'] ?? 0).clamp(0, max);

      tiles.add(
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: readOnly ? null : () => onEditSlot(lvl),
            borderRadius: AppRadii.smallRadius,
            child: Container(
              padding: AppSpacing.levelStepperPanel,
              decoration: BoxDecoration(
                color: (isDark ? Colors.white : Colors.black).withOpacity(0.08),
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
                    'Ячейка $lvl',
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
                    '$used / $max',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      height: 1.0,
                      color: AppStyles.text(isDark),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(builder: (ctx, cst) {
      const crossAxisCount = 3;
      final itemCount = tiles.length;
      final rowCount = (itemCount / crossAxisCount).ceil();
      const crossAxisSpacing = AppSpacing.gridGap6;
      const mainAxisSpacing = AppSpacing.gridGap6;

      final availableWidth = (cst.maxWidth -
              (crossAxisSpacing * (crossAxisCount - 1))) /
          crossAxisCount;

      final childAspectRatio = 1.2;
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
          children: tiles,
        ),
      );
    });
  }
}
