import 'package:flutter/material.dart';
import '../../../domain/models/character/character_model.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/character_calculations.dart';
import '../../../core/widgets/fantasy_decorations.dart';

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
                    child: Icon(Icons.auto_awesome,
                        color: AppStyles.primary, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    AppStrings.magic,
                    style: AppStyles.titleMedium(isDark).copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: ability != null
                            ? [
                                (isDark ? Colors.white : Colors.black)
                                    .withOpacity(0.12),
                                (isDark ? Colors.white : Colors.black)
                                    .withOpacity(0.06),
                              ]
                            : [
                                AppStyles.steel.withOpacity(isDark ? 0.3 : 0.2),
                                AppStyles.steel.withOpacity(isDark ? 0.2 : 0.12),
                              ],
                      ),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: ability != null
                            ? (isDark ? Colors.white : Colors.black)
                                .withOpacity(0.18)
                            : AppStyles.steel.withOpacity(0.3),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: ability != null
                              ? (isDark ? Colors.black : Colors.white)
                                  .withOpacity(0.05)
                              : AppStyles.steel.withOpacity(0.15),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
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
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        isDense: false,
                        filled: false,
                        fillColor: Colors.transparent,
                        labelText: AppStrings.spellcastingAbility,
                        labelStyle: AppStyles.bodySmall(isDark).copyWith(
                          fontSize: 12,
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
                        padding: const EdgeInsets.only(right: 8),
                        child: Icon(
                          Icons.arrow_drop_down,
                          color: ability != null
                              ? AppStyles.primary
                              : AppStyles.steel.withOpacity(0.7),
                        ),
                      ),
                      style: AppStyles.body(isDark).copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: ability != null
                            ? AppStyles.text(isDark)
                            : AppStyles.steel.withOpacity(0.7),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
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
                    const SizedBox(width: 8),
                    Expanded(
                      child: _StatTile(
                        label: 'DC',
                        value: dc,
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: 8),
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
                    child: Icon(Icons.auto_awesome,
                        color: AppStyles.primary, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Ячейки заклинаний',
                    style: AppStyles.titleMedium(isDark).copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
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
    return Container(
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
          Text(
            value,
            style: AppStyles.body(isDark).copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              height: 1.0,
              color: AppStyles.text(isDark),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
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
                    'Ячейка $lvl',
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
                    '$used / $max',
                    style: AppStyles.body(isDark).copyWith(
                      fontSize: 16,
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
      final crossAxisCount = 3;
      final itemCount = tiles.length;
      final rowCount = (itemCount / crossAxisCount).ceil();
      final crossAxisSpacing = 6.0;
      final mainAxisSpacing = 6.0;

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
