/// Данные для фильтров справочника
class ReferenceFilterData {
  ReferenceFilterData._();

  // ЗАКЛИНАНИЯ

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
  static const List<String> spellClasses = [
    'wizard',
    'sorcerer',
    'warlock',
    'cleric',
    'druid',
    'paladin',
    'ranger',
    'bard',
    'artificer',
  ];
  static const Map<String, String> spellClassesRu = {
    'wizard': 'Волшебник',
    'sorcerer': 'Чародей',
    'warlock': 'Колдун',
    'cleric': 'Жрец',
    'druid': 'Друид',
    'paladin': 'Паладин',
    'ranger': 'Следопыт',
    'bard': 'Бард',
    'artificer': 'Изобретатель',
  };

  // МОНСТРЫ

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
  static const List<String> monsterSizes = [
    'Tiny',
    'Small',
    'Medium',
    'Large',
    'Huge',
    'Gargantuan',
  ];
  static const Map<String, String> monsterSizesRu = {
    'Tiny': 'Крошечный',
    'Small': 'Маленький',
    'Medium': 'Средний',
    'Large': 'Большой',
    'Huge': 'Огромный',
    'Gargantuan': 'Громадный',
  };

  // СНАРЯЖЕНИЕ
  // Типы оружия из Open5e API (weapons endpoint)
  static const List<String> equipmentTypes = [
    'Simple Melee Weapons',
    'Simple Ranged Weapons',
    'Martial Melee Weapons',
    'Martial Ranged Weapons',
    'Light Armor',
    'Medium Armor',
    'Heavy Armor',
    'Shield',
  ];

  /// Русские названия типов оружия
  static const Map<String, String> equipmentTypesRu = {
    'Simple Melee Weapons': 'Простое рукопашное',
    'Simple Ranged Weapons': 'Простое дальнобойное',
    'Martial Melee Weapons': 'Воинское рукопашное',
    'Martial Ranged Weapons': 'Воинское дальнобойное',
    'Light Armor': 'Легкая броня',
    'Medium Armor': 'Средняя броня',
    'Heavy Armor': 'Тяжелая броня',
    'Shield': 'Щит',
  };

  /// Получить русское название типа оружия
  static String? getEquipmentTypeRu(String? enType) {
    if (enType == null || enType.isEmpty) return null;
    return equipmentTypesRu[enType] ?? enType;
  }

  // УТИЛИТЫ

  /// Получить русское название типа монстра
  static String? getMonsterTypeRu(String? enType) {
    if (enType == null || enType.isEmpty) return null;
    final index = monsterTypesEn.indexOf(enType);
    return index >= 0 ? monsterTypesRu[index] : enType;
  }

  static String? getMonsterSizeRu(String? enSize) {
    if (enSize == null || enSize.isEmpty) return null;
    return monsterSizesRu[enSize] ?? enSize;
  }

  static String? getSpellClassRu(String? enClass) {
    if (enClass == null || enClass.isEmpty) return null;
    return spellClassesRu[enClass] ?? enClass;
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

  static bool isValidMonsterSize(String? size) {
    return size != null && size.isNotEmpty && monsterSizes.contains(size);
  }

  // ПРАВИЛА ДЛЯ НОВИЧКА
  static const List<String> beginnerGroups = [
    'all',
    'basics',
    'dice',
    'abilities',
    'checks',
    'combat',
    'hp',
    'magic',
    'concentration',
    'conditions',
    'first_session',
    'terms',
    'faq',
  ];

  static const Map<String, String> beginnerGroupLabelsRu = {
    'all': 'Все',
    'basics': 'Основы',
    'dice': 'Кубики',
    'abilities': 'Характеристики',
    'checks': 'Проверки / атаки / спасброски',
    'combat': 'Бой',
    'hp': 'HP и лечение',
    'magic': 'Магия',
    'concentration': 'Concentration',
    'conditions': 'Состояния',
    'first_session': 'Первая сессия',
    'terms': 'Термины',
    'faq': 'FAQ / советы новичку',
  };

  static String beginnerGroupLabel(String key) {
    return beginnerGroupLabelsRu[key] ?? key;
  }
}
