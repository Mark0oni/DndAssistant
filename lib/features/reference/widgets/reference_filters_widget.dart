import 'package:flutter/material.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/reference_filter_data.dart';
import '../../../core/constants/reference_constants.dart';
import 'detail/reference_detail_shared.dart';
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
  static const double _filtersTopGap = 8;
  static const double _filterLabelBottomGap = 6;
  static const double _filterItemGap = 10;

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
          hint: _searchHintByCategory(),
          prefixIcon: Icons.search,
          accentColor: _controlsAccent(),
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
          SizedBox(height: _filtersTopGap),
          _buildFilters(),
        ],
      ],
    );
  }

  bool _hasFilters() {
    return widget.categoryId == ReferenceConstants.categorySpells ||
        widget.categoryId == ReferenceConstants.categoryMonsters ||
        widget.categoryId == ReferenceConstants.categoryEquipment ||
        widget.categoryId == ReferenceConstants.categoryFeats ||
        widget.categoryId == ReferenceConstants.categoryConditions ||
        widget.categoryId == ReferenceConstants.categoryBeginnerRules;
  }

  Widget _buildFilters() {
    switch (widget.categoryId) {
      case ReferenceConstants.categorySpells:
        return _buildSpellFilters();
      case ReferenceConstants.categoryMonsters:
        return _buildMonsterFilters();
      case ReferenceConstants.categoryEquipment:
        return _buildEquipmentFilters();
      case ReferenceConstants.categoryFeats:
      case ReferenceConstants.categoryConditions:
        return const SizedBox.shrink();
      case ReferenceConstants.categoryBeginnerRules:
        return _buildBeginnerFilters();
      default:
        return const SizedBox.shrink();
    }
  }

  String _searchHintByCategory() {
    switch (widget.categoryId) {
      case ReferenceConstants.categorySpells:
        return AppStrings.referenceSearchHintSpells;
      case ReferenceConstants.categoryMonsters:
        return AppStrings.referenceSearchHintMonsters;
      case ReferenceConstants.categoryEquipment:
        return AppStrings.referenceSearchHintEquipment;
      case ReferenceConstants.categoryFeats:
        return AppStrings.referenceSearchHintFeats;
      case ReferenceConstants.categoryConditions:
        return AppStrings.referenceSearchHintConditions;
      case ReferenceConstants.categoryFavorites:
        return AppStrings.referenceSearchHintFavorites;
      case ReferenceConstants.categoryBeginnerRules:
        return AppStrings.referenceSearchHintBeginnerRules;
      default:
        return AppStrings.referenceSearchHintDefault;
    }
  }

  Widget _buildBeginnerFilters() {
    final categoryAccent = _controlsAccent();
    final currentGroup = widget.filters['group']?.toString() ?? 'all';
    final validGroup = ReferenceFilterData.beginnerGroups.contains(currentGroup)
        ? currentGroup
        : 'all';
    final coreOnly = _flagValue(widget.filters['coreOnly']);
    final frequentlyUsed = _flagValue(widget.filters['frequentlyUsed']);
    final examplesOnly = _flagValue(widget.filters['examplesOnly']);
    final fromOpen5eOnly = _flagValue(widget.filters['fromOpen5eOnly']);
    final offlineOnly = _flagValue(widget.filters['offlineOnly']);

    return _buildHorizontalFilters([
      _buildLabeledFilter(
        label: 'Раздел',
        child: ReferenceFilterDropdown<String>(
          value: validGroup,
          hint: 'Раздел',
          items: ReferenceFilterData.beginnerGroups
              .map(
                (group) => DropdownMenuItem<String>(
                  value: group,
                  child: Text(ReferenceFilterData.beginnerGroupLabel(group)),
                ),
              )
              .toList(growable: false),
          onChanged: (value) => _updateFilter(
            'group',
            (value == null || value == 'all') ? null : value,
          ),
          isDark: widget.isDark,
          accentColor: categoryAccent,
        ),
      ),
      _buildLabeledFilter(
        label: 'Только базовое',
        child: _buildBooleanDropdown(
          value: coreOnly,
          onChanged: (value) => _updateBooleanFilter('coreOnly', value),
          accentColor: categoryAccent,
        ),
      ),
      _buildLabeledFilter(
        label: 'Часто используется',
        child: _buildBooleanDropdown(
          value: frequentlyUsed,
          onChanged: (value) => _updateBooleanFilter('frequentlyUsed', value),
          accentColor: categoryAccent,
        ),
      ),
      _buildLabeledFilter(
        label: 'Есть примеры',
        child: _buildBooleanDropdown(
          value: examplesOnly,
          onChanged: (value) => _updateBooleanFilter('examplesOnly', value),
          accentColor: categoryAccent,
        ),
      ),
      _buildLabeledFilter(
        label: 'Из Open5e',
        child: _buildBooleanDropdown(
          value: fromOpen5eOnly,
          onChanged: (value) => _updateBooleanFilter('fromOpen5eOnly', value),
          accentColor: categoryAccent,
        ),
      ),
      _buildLabeledFilter(
        label: 'Оффлайн',
        child: _buildBooleanDropdown(
          value: offlineOnly,
          onChanged: (value) => _updateBooleanFilter('offlineOnly', value),
          accentColor: categoryAccent,
        ),
      ),
    ]);
  }

  String _flagValue(dynamic value) {
    if (value == true) return 'yes';
    if (value == false) return 'no';
    return 'any';
  }

  Widget _buildBooleanDropdown({
    required String value,
    required ValueChanged<String?> onChanged,
    required Color accentColor,
  }) {
    return ReferenceFilterDropdown<String>(
      value: value,
      hint: AppStrings.referenceFiltersAll,
      items: const [
        DropdownMenuItem<String>(
          value: 'any',
          child: Text('Все'),
        ),
        DropdownMenuItem<String>(
          value: 'yes',
          child: Text('Да'),
        ),
        DropdownMenuItem<String>(
          value: 'no',
          child: Text('Нет'),
        ),
      ],
      onChanged: onChanged,
      isDark: widget.isDark,
      accentColor: accentColor,
    );
  }

  Widget _buildSpellFilters() {
    final categoryAccent = _controlsAccent();
    final currentLevel = widget.filters['level'];
    final currentSchool = widget.filters['school'] ?? '';
    final currentClass = widget.filters['class'] ?? '';
    final currentRitual = widget.filters['ritual'] ?? '';
    final currentConcentration = widget.filters['concentration'] ?? '';

    final validLevel = ReferenceFilterData.isValidSpellLevel(currentLevel)
        ? currentLevel as int
        : null;
    final validSchool = ReferenceFilterData.isValidSpellSchool(currentSchool)
        ? currentSchool
        : null;
    final validClass = ReferenceFilterData.spellClasses.contains(currentClass)
        ? currentClass
        : null;
    final validRitual = (currentRitual == 'yes' || currentRitual == 'no')
        ? currentRitual
        : null;
    final validConcentration =
        (currentConcentration == 'yes' || currentConcentration == 'no')
            ? currentConcentration
            : null;

    return _buildHorizontalFilters([
      _buildLabeledFilter(
        label: AppStrings.level,
        child: ReferenceFilterDropdown<int?>(
          value: validLevel,
          hint: AppStrings.level,
          items: [
            DropdownMenuItem<int?>(
              value: null,
              child: Text(
                '${AppStrings.referenceFiltersAll} ${AppStrings.levelsSuffix}',
              ),
            ),
            ...ReferenceFilterData.spellLevels.map(
              (level) => DropdownMenuItem<int>(
                value: level,
                child: Text('$level ${AppStrings.levelSuffix}'),
              ),
            ),
          ],
          onChanged: (value) => _updateFilter('level', value),
          isDark: widget.isDark,
          accentColor: categoryAccent,
        ),
      ),
      _buildLabeledFilter(
        label: AppStrings.referenceFiltersSpellSchool,
        child: ReferenceFilterDropdown<String?>(
          value: validSchool,
          hint: AppStrings.referenceFiltersSpellSchool,
          items: [
            DropdownMenuItem<String?>(
              value: null,
              child: Text(
                '${AppStrings.referenceFiltersAll} ${AppStrings.schoolsSuffix}',
              ),
            ),
            ...ReferenceFilterData.spellSchoolNamesRu.map(
              (school) => DropdownMenuItem<String>(
                value: school,
                child: Text(school),
              ),
            ),
          ],
          onChanged: (value) => _updateFilter('school', value),
          isDark: widget.isDark,
          accentColor: categoryAccent,
        ),
      ),
      _buildLabeledFilter(
        label: AppStrings.referenceFiltersSpellClass,
        child: ReferenceFilterDropdown<String?>(
          value: validClass,
          hint: AppStrings.referenceFiltersSpellClass,
          items: [
            DropdownMenuItem<String?>(
              value: null,
              child: Text(
                '${AppStrings.referenceFiltersAll} ${AppStrings.classesSuffix}',
              ),
            ),
            ...ReferenceFilterData.spellClasses.map(
              (itemClass) => DropdownMenuItem<String>(
                value: itemClass,
                child: Text(
                  ReferenceFilterData.getSpellClassRu(itemClass) ?? itemClass,
                ),
              ),
            ),
          ],
          onChanged: (value) => _updateFilter('class', value),
          isDark: widget.isDark,
          accentColor: categoryAccent,
        ),
      ),
      _buildLabeledFilter(
        label: AppStrings.referenceFiltersSpellConcentration,
        child: ReferenceFilterDropdown<String?>(
          value: validConcentration,
          hint: AppStrings.referenceFiltersSpellConcentration,
          items: [
            DropdownMenuItem<String?>(
              value: null,
              child: Text(AppStrings.referenceFiltersAll),
            ),
            DropdownMenuItem<String>(
              value: 'yes',
              child: Text(AppStrings.referenceFiltersYes),
            ),
            DropdownMenuItem<String>(
              value: 'no',
              child: Text(AppStrings.referenceFiltersNo),
            ),
          ],
          onChanged: (value) => _updateFilter('concentration', value),
          isDark: widget.isDark,
          accentColor: categoryAccent,
        ),
      ),
      _buildLabeledFilter(
        label: AppStrings.referenceFiltersSpellRitual,
        child: ReferenceFilterDropdown<String?>(
          value: validRitual,
          hint: AppStrings.referenceFiltersSpellRitual,
          items: [
            DropdownMenuItem<String?>(
              value: null,
              child: Text(AppStrings.referenceFiltersAll),
            ),
            DropdownMenuItem<String>(
              value: 'yes',
              child: Text(AppStrings.referenceFiltersYes),
            ),
            DropdownMenuItem<String>(
              value: 'no',
              child: Text(AppStrings.referenceFiltersNo),
            ),
          ],
          onChanged: (value) => _updateFilter('ritual', value),
          isDark: widget.isDark,
          accentColor: categoryAccent,
        ),
      ),
    ]);
  }

  Widget _buildMonsterFilters() {
    final categoryAccent = _controlsAccent();
    final currentCR = widget.filters['challenge_rating'] ?? '';
    final currentType = widget.filters['type'] ?? '';
    final currentSize = widget.filters['size'] ?? '';

    final validCR = ReferenceFilterData.isValidChallengeRating(currentCR)
        ? currentCR
        : null;
    final validType = ReferenceFilterData.isValidMonsterType(currentType)
        ? currentType
        : null;
    final validSize = ReferenceFilterData.isValidMonsterSize(currentSize)
        ? currentSize
        : null;

    return _buildHorizontalFilters([
      _buildLabeledFilter(
        label: AppStrings.referenceFiltersChallengeRating,
        child: ReferenceFilterDropdown<String?>(
          value: validCR,
          hint: AppStrings.referenceFiltersChallengeRating,
          items: [
            DropdownMenuItem<String?>(
              value: null,
              child: Text('${AppStrings.referenceFiltersAll} CR'),
            ),
            ...ReferenceFilterData.challengeRatings.map(
              (cr) => DropdownMenuItem<String>(
                value: cr,
                child: Text('CR $cr'),
              ),
            ),
          ],
          onChanged: (value) => _updateFilter('challenge_rating', value),
          isDark: widget.isDark,
          accentColor: categoryAccent,
        ),
      ),
      _buildLabeledFilter(
        label: AppStrings.referenceFiltersType,
        child: ReferenceFilterDropdown<String?>(
          value: validType,
          hint: AppStrings.referenceFiltersType,
          items: [
            DropdownMenuItem<String?>(
              value: null,
              child: Text(
                '${AppStrings.referenceFiltersAll} ${AppStrings.typesSuffix}',
              ),
            ),
            ...ReferenceFilterData.monsterTypesEn.asMap().entries.map(
                  (entry) => DropdownMenuItem<String>(
                    value: entry.value,
                    child: Text(ReferenceFilterData.monsterTypesRu[entry.key]),
                  ),
                ),
          ],
          onChanged: (value) => _updateFilter('type', value),
          isDark: widget.isDark,
          accentColor: categoryAccent,
        ),
      ),
      _buildLabeledFilter(
        label: AppStrings.referenceFiltersMonsterSize,
        child: ReferenceFilterDropdown<String?>(
          value: validSize,
          hint: AppStrings.referenceFiltersMonsterSize,
          items: [
            DropdownMenuItem<String?>(
              value: null,
              child: Text(
                '${AppStrings.referenceFiltersAll} ${AppStrings.sizesSuffix}',
              ),
            ),
            ...ReferenceFilterData.monsterSizes.map(
              (size) => DropdownMenuItem<String>(
                value: size,
                child: Text(ReferenceFilterData.getMonsterSizeRu(size) ?? size),
              ),
            ),
          ],
          onChanged: (value) => _updateFilter('size', value),
          isDark: widget.isDark,
          accentColor: categoryAccent,
        ),
      ),
    ]);
  }

  Widget _buildEquipmentFilters() {
    final categoryAccent = _controlsAccent();
    final currentType =
        widget.filters['category'] ?? widget.filters['type'] ?? '';
    final validType = ReferenceFilterData.isValidEquipmentType(currentType)
        ? currentType
        : null;

    return _buildHorizontalFilters([
      _buildLabeledFilter(
        label: AppStrings.referenceFiltersType,
        child: ReferenceFilterDropdown<String?>(
          value: validType,
          hint: AppStrings.referenceFiltersType,
          items: [
            DropdownMenuItem<String?>(
              value: null,
              child: Text(
                '${AppStrings.referenceFiltersAll} ${AppStrings.typesSuffix}',
              ),
            ),
            ...ReferenceFilterData.equipmentTypes.map(
              (type) => DropdownMenuItem<String>(
                value: type,
                child:
                    Text(ReferenceFilterData.getEquipmentTypeRu(type) ?? type),
              ),
            ),
          ],
          onChanged: (value) => _updateFilter(
              'category', value), // Use 'category' key for weapons API.
          isDark: widget.isDark,
          accentColor: categoryAccent,
        ),
      ),
    ]);
  }

  Widget _buildLabeledFilter({
    required String label,
    required Widget child,
  }) {
    final labelStyle = Theme.of(context).textTheme.labelSmall?.copyWith(
          color: _controlsAccent().withOpacity(0.9),
          fontWeight: FontWeight.w700,
        );
    final labelWidth = _measureLabelWidth(label, labelStyle) + 8;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: _filterLabelBottomGap),
          child: Text(
            label,
            style: labelStyle,
          ),
        ),
        ConstrainedBox(
          constraints: BoxConstraints(minWidth: labelWidth),
          child: child,
        ),
      ],
    );
  }

  double _measureLabelWidth(String text, TextStyle? style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      maxLines: 1,
    )..layout();
    return painter.width;
  }

  Widget _buildHorizontalFilters(List<Widget> filters) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.asMap().entries.map((entry) {
          final index = entry.key;
          final widgetItem = entry.value;
          return Padding(
            padding: EdgeInsets.only(
              right: index < filters.length - 1 ? _filterItemGap : 0,
            ),
            child: widgetItem,
          );
        }).toList(),
      ),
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

  void _updateBooleanFilter(String key, String? value) {
    final newFilters = Map<String, dynamic>.from(widget.filters);
    if (value == null || value == 'any') {
      newFilters.remove(key);
    } else if (value == 'yes') {
      newFilters[key] = true;
    } else if (value == 'no') {
      newFilters[key] = false;
    }
    widget.onFiltersChanged(newFilters);
  }

  Color _categoryAccent() {
    return ReferenceDetailShared.categoryStyle(
      widget.categoryId,
      widget.isDark,
    ).accent;
  }

  Color _controlsAccent() {
    if (!widget.isDark) {
      // В светлой теме синхронизируем цвет контролов с акцентом AppBar
      return AppStyles.primary;
    }
    return _categoryAccent();
  }
}
