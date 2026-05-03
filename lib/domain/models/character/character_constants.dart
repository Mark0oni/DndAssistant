import '../../../core/constants/app_strings.dart';

/// Константы для модели Character
class CharacterConstants {
  CharacterConstants._();

  // Способности (ability scores)
  static const List<String> abilityScoreKeys = [
    'str',
    'dex',
    'con',
    'int',
    'wis',
    'cha',
  ];

  static const Map<String, int> defaultAbilityScores = {
    'str': 10,
    'dex': 10,
    'con': 10,
    'int': 10,
    'wis': 10,
    'cha': 10,
  };

  // Валюта
  static const List<String> currencyKeys = ['cp', 'sp', 'ep', 'gp', 'pp'];

  static const Map<String, int> defaultCurrency = {
    'cp': 0,
    'sp': 0,
    'ep': 0,
    'gp': 0,
    'pp': 0,
  };

  // Лимиты
  static const int minLevel = 1;
  static const int maxLevel = 20;
  static const int minAbilityScore = 1;
  static const int maxAbilityScore = 20;
  static const int minHp = 1;
  static const int maxHp = 999;
  static const int minArmorClass = 1;
  static const int maxArmorClass = 50;
  static const int minSpeed = 0;
  static const int maxSpeed = 200;
  static const int minExperience = 0;
  static const int maxExperience = 999999;
  static const int minCurrency = 0;
  static const int maxCurrency = 999999;
  static const int minDeathSaves = 0;
  static const int maxDeathSaves = 3;

  // Значения по умолчанию
  static const int defaultLevel = 1;
  static const int defaultExperience = 0;
  static const int defaultMaxHp = 10;
  static const int defaultArmorClass = 10;
  static const int defaultSpeed = 30;
  static const int defaultDeathSaveSuccess = 0;
  static const int defaultDeathSaveFail = 0;
  static const String defaultHitDiceType = 'd8';
  static const int defaultHitDiceUsed = 0;
  static const bool defaultInspiration = false;

  // Значения по умолчанию для строк
  static const String defaultRace = AppStrings.humanRaceDefault;
  static const String defaultCharacterClass = AppStrings.fighterClassDefault;
  static const String defaultBackground = AppStrings.dash;
  static const String defaultAlignment = AppStrings.dash;
}
