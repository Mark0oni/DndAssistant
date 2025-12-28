import 'reference_filter_data.dart';

/// Маппинг русских названий фильтров на значения для Open5e API
class ReferenceFiltersMapping {
  ReferenceFiltersMapping._();

  /// Маппинг школ заклинаний (русский -> английский для API)
  static Map<String, String> get _spellSchoolsMap {
    final map = <String, String>{};
    for (var i = 0; i < ReferenceFilterData.spellSchoolNamesRu.length; i++) {
      map[ReferenceFilterData.spellSchoolNamesRu[i]] =
          ReferenceFilterData.spellSchoolNamesEn[i];
    }
    return map;
  }

  /// Конвертирует русское название школы в английское для API
  static String? mapSpellSchoolToApi(String? russianName) {
    if (russianName == null || russianName.isEmpty) return null;
    return _spellSchoolsMap[russianName] ?? russianName;
  }

  /// Конвертирует английское название школы из API в русское для отображения
  static String? mapSpellSchoolFromApi(String? englishName) {
    if (englishName == null || englishName.isEmpty) return null;
    final reversed = Map.fromEntries(
      _spellSchoolsMap.entries.map((e) => MapEntry(e.value, e.key)),
    );
    return reversed[englishName] ?? englishName;
  }
}
