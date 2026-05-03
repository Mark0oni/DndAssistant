import 'package:flutter/material.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/section_toolbar.dart';
import '../../../../core/widgets/app_surface.dart';
import '../../theory/character_creation_theory_help_button.dart';

/// Секция расы и класса
class RaceAndClassSection extends StatelessWidget {
  final String? selectedRace;
  final String? selectedClass;
  final String? selectedBackground;
  final String? selectedAlignment;
  final List<String> races;
  final List<String> classes;
  final List<String> backgrounds;
  final List<String> alignments;
  final ValueChanged<String?> onRaceChanged;
  final ValueChanged<String?> onClassChanged;
  final ValueChanged<String?> onBackgroundChanged;
  final ValueChanged<String?> onAlignmentChanged;
  final bool isDark;

  /// Открывает лист теории про расу класс прошлое и мировоззрение
  final VoidCallback? onTheoryHelp;

  const RaceAndClassSection({
    super.key,
    required this.selectedRace,
    required this.selectedClass,
    required this.selectedBackground,
    required this.selectedAlignment,
    required this.races,
    required this.classes,
    required this.backgrounds,
    required this.alignments,
    required this.onRaceChanged,
    required this.onClassChanged,
    required this.onBackgroundChanged,
    required this.onAlignmentChanged,
    required this.isDark,
    this.onTheoryHelp,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionToolbar(
          title: AppStrings.raceAndClass,
          subtitle: AppStrings.raceAndClassSubtitle,
          icon: Icons.people,
          isDark: isDark,
          headingAction: onTheoryHelp != null
              ? CharacterCreationTheoryHelpButton(
                  onPressed: onTheoryHelp!,
                  tooltipLabel:
                      AppStrings.characterCreationTheoryHelpTooltipRaceAndClass,
                  isDark: isDark,
                )
              : null,
        ),
        AppSpacing.gap12,
        AppSurface(
          isDark: isDark,
          variant: AppSurfaceVariant.card,
          padding: AppStyles.paddingLarge,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ruDropdown(
                context: context,
                label: AppStrings.race,
                icon: Icons.nature_people,
                value: selectedRace,
                items: races,
                onChanged: onRaceChanged,
                validator: (v) => v == null ? AppStrings.selectRace : null,
                isDark: isDark,
              ),
              AppSpacing.gap16,
              _ruDropdown(
                context: context,
                label: AppStrings.characterClass,
                icon: Icons.shield,
                value: selectedClass,
                items: classes,
                onChanged: onClassChanged,
                validator: (v) => v == null ? AppStrings.selectClass : null,
                isDark: isDark,
              ),
              AppSpacing.gap16,
              _ruDropdown(
                context: context,
                label: AppStrings.backgroundFull,
                icon: Icons.book,
                value: selectedBackground,
                items: backgrounds,
                onChanged: onBackgroundChanged,
                isDark: isDark,
              ),
              AppSpacing.gap16,
              _ruDropdown(
                context: context,
                label: AppStrings.alignmentFull,
                icon: Icons.balance,
                value: selectedAlignment,
                items: alignments,
                onChanged: onAlignmentChanged,
                isDark: isDark,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _ruDropdown({
    required BuildContext context,
    required String label,
    required IconData icon,
    required String? value,
    required List<String> items,
    required void Function(String?) onChanged,
    String? Function(String?)? validator,
    required bool isDark,
  }) {
    final isSelected = value != null && value != '—';
    final textTheme = Theme.of(context).textTheme;

    return ClipRRect(
      borderRadius: AppRadii.smallRadius,
      child: Container(
        decoration: BoxDecoration(
          color: isSelected
              ? AppStyles.nestedTileFill(isDark)
              : AppStyles.steel.withOpacity(isDark ? 0.18 : 0.12),
          borderRadius: AppRadii.smallRadius,
          border: Border.all(
            color: isSelected
                ? AppStyles.nestedTileBorderColor(isDark)
                : AppStyles.steel.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: DropdownButtonFormField<String>(
          value: value,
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
            labelText: label,
            labelStyle: textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppStyles.textSecondary(isDark),
              letterSpacing: 0.5,
            ),
            prefixIcon: Padding(
              padding: AppSpacing.symmetricH8,
              child: Icon(
                icon,
                color: isSelected
                    ? AppStyles.primaryAccent(isDark)
                    : AppStyles.steel.withOpacity(0.7),
                size: 20,
              ),
            ),
          ),
          dropdownColor: AppStyles.card(isDark),
          selectedItemBuilder: (ctx) {
            final tt = Theme.of(ctx).textTheme;
            return items.map((it) {
              final itemIsSelected = it == value && it != '—';
              return Row(
                children: [
                  Expanded(
                    child: Text(
                      it,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tt.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: itemIsSelected
                            ? AppStyles.text(isDark)
                            : AppStyles.steel.withOpacity(0.7),
                      ),
                    ),
                  ),
                ],
              );
            }).toList();
          },
          items: items.map((it) {
            final itemIsSelected = it == value;
            return DropdownMenuItem(
              value: it,
              child: Container(
                padding: AppSpacing.dropdownMenuItemVertical,
                child: Text(
                  it,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight:
                        itemIsSelected ? FontWeight.w800 : FontWeight.w600,
                    color: itemIsSelected
                        ? AppStyles.primaryAccent(isDark)
                        : AppStyles.text(isDark),
                  ),
                ),
              ),
            );
          }).toList(),
          onChanged: onChanged,
          validator: validator,
          menuMaxHeight: 420,
          icon: Padding(
            padding: AppSpacing.trailingIconInset,
            child: Icon(
              Icons.arrow_drop_down,
              color: isSelected
                  ? AppStyles.primaryAccent(isDark)
                  : AppStyles.steel.withOpacity(0.7),
            ),
          ),
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w900,
            color: isSelected
                ? AppStyles.text(isDark)
                : AppStyles.steel.withOpacity(0.7),
          ),
        ),
      ),
    );
  }
}
