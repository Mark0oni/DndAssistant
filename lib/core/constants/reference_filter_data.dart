/// Данные для фильтров справочника
class ReferenceFilterData {
  ReferenceFilterData._();

  // === ЗАКЛИНАНИЯ ===

  /// Уровни заклинаний (0-9)
  static const List<int> spellLevels = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9];

  /// Школы магии (русские названия для UI)
  static const List<String> spellSchoolNamesRu = [
    'Воплощение',
    'Вызов',
    'Ограждение',
    'Преобразование',
    'Очарование',
    'Прорицание',
    'Некромантия',
    'Иллюзия',
  ];

  /// Школы магии (английские названия для API)
  static const List<String> spellSchoolNamesEn = [
    'Evocation',
    'Conjuration',
    'Abjuration',
    'Transmutation',
    'Enchantment',
    'Divination',
    'Necromancy',
    'Illusion',
  ];

  // === МОНСТРЫ ===

  /// Рейтинги опасности (Challenge Rating)
  static const List<String> challengeRatings = [
    '0',
    '1/8',
    '1/4',
    '1/2',
    '1',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    '10',
    '11',
    '12',
    '13',
    '14',
    '15',
    '16',
    '17',
    '18',
    '19',
    '20',
    '21',
    '22',
    '23',
    '24',
    '25',
    '26',
    '27',
    '28',
    '29',
    '30',
  ];

  /// Типы монстров (английские для API)
  static const List<String> monsterTypesEn = [
    'Aberration',
    'Beast',
    'Celestial',
    'Construct',
    'Dragon',
    'Elemental',
    'Fey',
    'Fiend',
    'Giant',
    'Humanoid',
    'Monstrosity',
    'Ooze',
    'Plant',
    'Undead',
  ];

  /// Типы монстров (русские для UI)
  static const List<String> monsterTypesRu = [
    'Аберрация',
    'Зверь',
    'Небожитель',
    'Конструкт',
    'Дракон',
    'Элементаль',
    'Фей',
    'Исчадие',
    'Великан',
    'Гуманоид',
    'Монстр',
    'Слизь',
    'Растение',
    'Нежить',
  ];

  // === СНАРЯЖЕНИЕ ===
  // Типы оружия из Open5e API (weapons endpoint)
  static const List<String> equipmentTypes = [
    'Simple Melee Weapons',
    'Simple Ranged Weapons',
    'Martial Melee Weapons',
    'Martial Ranged Weapons',
  ];

  /// Русские названия типов оружия
  static const Map<String, String> equipmentTypesRu = {
    'Simple Melee Weapons': 'Простое рукопашное',
    'Simple Ranged Weapons': 'Простое дальнобойное',
    'Martial Melee Weapons': 'Воинское рукопашное',
    'Martial Ranged Weapons': 'Воинское дальнобойное',
  };

  /// Получить русское название типа оружия
  static String? getEquipmentTypeRu(String? enType) {
    if (enType == null || enType.isEmpty) return null;
    return equipmentTypesRu[enType] ?? enType;
  }

  // === УТИЛИТЫ ===

  /// Получить русское название типа монстра
  static String? getMonsterTypeRu(String? enType) {
    if (enType == null || enType.isEmpty) return null;
    final index = monsterTypesEn.indexOf(enType);
    return index >= 0 ? monsterTypesRu[index] : enType;
  }

  /// Получить английское название типа монстра
  static String? getMonsterTypeEn(String? ruType) {
    if (ruType == null || ruType.isEmpty) return null;
    final index = monsterTypesRu.indexOf(ruType);
    return index >= 0 ? monsterTypesEn[index] : ruType;
  }

  /// Проверить валидность уровня заклинания
  static bool isValidSpellLevel(dynamic level) {
    return level is int && level >= 0 && level <= 9;
  }

  /// Проверить валидность школы магии
  static bool isValidSpellSchool(String? school) {
    return school != null &&
        school.isNotEmpty &&
        spellSchoolNamesRu.contains(school);
  }

  /// Проверить валидность CR
  static bool isValidChallengeRating(String? cr) {
    return cr != null && cr.isNotEmpty && challengeRatings.contains(cr);
  }

  /// Проверить валидность типа монстра
  static bool isValidMonsterType(String? type) {
    return type != null && type.isNotEmpty && monsterTypesEn.contains(type);
  }

  /// Проверить валидность типа снаряжения
  static bool isValidEquipmentType(String? type) {
    return type != null && type.isNotEmpty && equipmentTypes.contains(type);
  }
}
