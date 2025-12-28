import 'package:flutter/material.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/fantasy_decorations.dart';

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
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: AppStrings.raceAndClass,
          subtitle: AppStrings.raceAndClassSubtitle,
          icon: Icons.people,
          isDark: isDark,
        ),
        const SizedBox(height: 12),
        FantasyCard(
          isDark: isDark,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ruDropdown(
                label: AppStrings.race,
                icon: Icons.nature_people,
                value: selectedRace,
                items: races,
                onChanged: onRaceChanged,
                validator: (v) => v == null ? AppStrings.selectRace : null,
                isDark: isDark,
              ),
              const SizedBox(height: 16),
              _ruDropdown(
                label: AppStrings.characterClass,
                icon: Icons.shield,
                value: selectedClass,
                items: classes,
                onChanged: onClassChanged,
                validator: (v) => v == null ? AppStrings.selectClass : null,
                isDark: isDark,
              ),
              const SizedBox(height: 16),
              _ruDropdown(
                label: AppStrings.backgroundFull,
                icon: Icons.book,
                value: selectedBackground,
                items: backgrounds,
                onChanged: onBackgroundChanged,
                isDark: isDark,
              ),
              const SizedBox(height: 16),
              _ruDropdown(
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
    required String label,
    required IconData icon,
    required String? value,
    required List<String> items,
    required void Function(String?) onChanged,
    String? Function(String?)? validator,
    required bool isDark,
  }) {
    final isSelected = value != null && value != '—';

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isSelected
                ? [
                    (isDark ? Colors.white : Colors.black).withOpacity(0.12),
                    (isDark ? Colors.white : Colors.black).withOpacity(0.06),
                  ]
                : [
                    AppStyles.steel.withOpacity(isDark ? 0.3 : 0.2),
                    AppStyles.steel.withOpacity(isDark ? 0.2 : 0.12),
                  ],
          ),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? (isDark ? Colors.white : Colors.black).withOpacity(0.18)
                : AppStyles.steel.withOpacity(0.3),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? (isDark ? Colors.black : Colors.white).withOpacity(0.05)
                  : AppStyles.steel.withOpacity(0.15),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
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
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            isDense: false,
            filled: false,
            fillColor: Colors.transparent,
            labelText: label,
            labelStyle: AppStyles.bodySmall(isDark).copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppStyles.textSecondary(isDark),
              letterSpacing: 0.5,
            ),
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 8, right: 8),
              child: Icon(
                icon,
                color: isSelected
                    ? AppStyles.primary
                    : AppStyles.steel.withOpacity(0.7),
                size: 20,
              ),
            ),
          ),
          dropdownColor: AppStyles.card(isDark),
          selectedItemBuilder: (context) {
            return items.map((it) {
              final itemIsSelected = it == value && it != '—';
              return Row(
                children: [
                  Expanded(
                    child: Text(
                      it,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppStyles.body(isDark).copyWith(
                        fontSize: 18,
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
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  it,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppStyles.body(isDark).copyWith(
                    fontWeight:
                        itemIsSelected ? FontWeight.w800 : FontWeight.w600,
                    color: itemIsSelected
                        ? AppStyles.primary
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
            padding: const EdgeInsets.only(right: 8),
            child: Icon(
              Icons.arrow_drop_down,
              color: isSelected
                  ? AppStyles.primary
                  : AppStyles.steel.withOpacity(0.7),
            ),
          ),
          style: AppStyles.body(isDark).copyWith(
            fontSize: 18,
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
