import 'package:flutter/material.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/constants/reference_filter_data.dart';
import '../../../core/constants/reference_constants.dart';
import 'reference_filter_dropdown.dart';

/// Виджет фильтров для справочника
class ReferenceFiltersWidget extends StatefulWidget {
  final bool isDark;
  final String searchQuery;
  final Map<String, dynamic> filters;
  final Function(String) onSearchChanged;
  final Function(Map<String, dynamic>) onFiltersChanged;
  final String categoryId;
  final TextEditingController? searchController;

  const ReferenceFiltersWidget({
    super.key,
    required this.isDark,
    required this.searchQuery,
    required this.filters,
    required this.onSearchChanged,
    required this.onFiltersChanged,
    required this.categoryId,
    this.searchController,
  });

  @override
  State<ReferenceFiltersWidget> createState() => _ReferenceFiltersWidgetState();
}

class _ReferenceFiltersWidgetState extends State<ReferenceFiltersWidget> {
  late TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = widget.searchController ??
        TextEditingController(text: widget.searchQuery);
  }

  @override
  void dispose() {
    if (widget.searchController == null) {
      _searchController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppTextField(
          controller: _searchController,
          hint: 'Поиск...',
          prefixIcon: Icons.search,
          isDark: widget.isDark,
          onChanged: widget.onSearchChanged,
          suffixIcon: _searchController.text.isNotEmpty ? Icons.clear : null,
          onSuffixTap: _searchController.text.isNotEmpty
              ? () {
                  _searchController.clear();
                  widget.onSearchChanged('');
                }
              : null,
        ),
        if (_hasFilters()) ...[
          AppSpacing.gap12,
          _buildFilters(),
        ],
      ],
    );
  }

  bool _hasFilters() {
    return widget.categoryId == ReferenceConstants.categorySpells ||
        widget.categoryId == ReferenceConstants.categoryMonsters ||
        widget.categoryId == ReferenceConstants.categoryEquipment;
  }

  Widget _buildFilters() {
    switch (widget.categoryId) {
      case ReferenceConstants.categorySpells:
        return _buildSpellFilters();
      case ReferenceConstants.categoryMonsters:
        return _buildMonsterFilters();
      case ReferenceConstants.categoryEquipment:
        return _buildEquipmentFilters();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildSpellFilters() {
    final currentLevel = widget.filters['level'];
    final currentSchool = widget.filters['school'] ?? '';

    final validLevel = ReferenceFilterData.isValidSpellLevel(currentLevel)
        ? currentLevel as int
        : null;
    final validSchool = ReferenceFilterData.isValidSpellSchool(currentSchool)
        ? currentSchool
        : null;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ReferenceFilterDropdown<int?>(
          value: validLevel,
          hint: 'Уровень',
          items: [
            const DropdownMenuItem<int?>(
                value: null, child: Text('Все уровни')),
            ...ReferenceFilterData.spellLevels.map(
              (level) => DropdownMenuItem<int>(
                value: level,
                child: Text('$level уровень'),
              ),
            ),
          ],
          onChanged: (value) => _updateFilter('level', value),
          isDark: widget.isDark,
        ),
        ReferenceFilterDropdown<String?>(
          value: validSchool,
          hint: 'Школа',
          items: [
            const DropdownMenuItem<String?>(
                value: null, child: Text('Все школы')),
            ...ReferenceFilterData.spellSchoolNamesRu.map(
              (school) => DropdownMenuItem<String>(
                value: school,
                child: Text(school),
              ),
            ),
          ],
          onChanged: (value) => _updateFilter('school', value),
          isDark: widget.isDark,
        ),
      ],
    );
  }

  Widget _buildMonsterFilters() {
    final currentCR = widget.filters['challenge_rating'] ?? '';
    final currentType = widget.filters['type'] ?? '';

    final validCR = ReferenceFilterData.isValidChallengeRating(currentCR)
        ? currentCR
        : null;
    final validType = ReferenceFilterData.isValidMonsterType(currentType)
        ? currentType
        : null;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ReferenceFilterDropdown<String?>(
          value: validCR,
          hint: 'Рейтинг опасности',
          items: [
            const DropdownMenuItem<String?>(value: null, child: Text('Все CR')),
            ...ReferenceFilterData.challengeRatings.map(
              (cr) => DropdownMenuItem<String>(
                value: cr,
                child: Text('CR $cr'),
              ),
            ),
          ],
          onChanged: (value) => _updateFilter('challenge_rating', value),
          isDark: widget.isDark,
        ),
        ReferenceFilterDropdown<String?>(
          value: validType,
          hint: 'Тип',
          items: [
            const DropdownMenuItem<String?>(
                value: null, child: Text('Все типы')),
            ...ReferenceFilterData.monsterTypesEn.asMap().entries.map(
                  (entry) => DropdownMenuItem<String>(
                    value: entry.value,
                    child: Text(ReferenceFilterData.monsterTypesRu[entry.key]),
                  ),
                ),
          ],
          onChanged: (value) => _updateFilter('type', value),
          isDark: widget.isDark,
        ),
      ],
    );
  }

  Widget _buildEquipmentFilters() {
    final currentType =
        widget.filters['category'] ?? widget.filters['type'] ?? '';
    final validType = ReferenceFilterData.isValidEquipmentType(currentType)
        ? currentType
        : null;

    return ReferenceFilterDropdown<String?>(
      value: validType,
      hint: 'Тип',
      items: [
        const DropdownMenuItem<String?>(value: null, child: Text('Все типы')),
        ...ReferenceFilterData.equipmentTypes.map(
          (type) => DropdownMenuItem<String>(
            value: type,
            child: Text(ReferenceFilterData.getEquipmentTypeRu(type) ?? type),
          ),
        ),
      ],
      onChanged: (value) => _updateFilter(
          'category', value), // Используем 'category' для weapons API
      isDark: widget.isDark,
    );
  }

  void _updateFilter(String key, dynamic value) {
    final newFilters = Map<String, dynamic>.from(widget.filters);
    if (value == null || value == '') {
      newFilters.remove(key);
    } else {
      newFilters[key] = value;
    }
    widget.onFiltersChanged(newFilters);
  }
}
