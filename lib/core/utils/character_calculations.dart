import '../../domain/models/character/character_model.dart';

/// Утилитный класс для расчетов характеристик персонажа
class CharacterCalculations {
  CharacterCalculations._();

  /// Модификатор характеристики
  /// В D&D модификатор = floor((score - 10) / 2)
  static int abilityModifier(int score) {
    final diff = score - 10;
    return (diff / 2).floor();
  }

  /// Получить значение характеристики
  static int abilityScore(Character character, String ability) {
    return (character.abilityScores[ability] ?? 10).clamp(1, 20);
  }

  /// Бонус мастерства
  static int proficiencyBonus(Character character) =>
      character.proficiencyBonus;

  /// Форматирование модификатора
  static String formatModifier(int value) => value >= 0 ? '+$value' : '$value';

  /// Бонус спасброска
  static int savingThrowBonus(Character character, String ability) {
    final base = abilityModifier(abilityScore(character, ability));
    final prof = (character.savingThrows[ability] == true)
        ? proficiencyBonus(character)
        : 0;
    return base + prof;
  }

  /// Бонус навыка
  static int skillBonus(
    Character character,
    String skill,
    String abilityKey,
  ) {
    final base = abilityModifier(abilityScore(character, abilityKey));
    final prof =
        (character.skills[skill] == true) ? proficiencyBonus(character) : 0;
    final exp = (character.expertiseSkills[skill] == true)
        ? proficiencyBonus(character)
        : 0;
    return base + prof + exp;
  }

  /// Пассивная внимательность
  static int passivePerception(Character character, int skillBonus) {
    return 10 + skillBonus;
  }

  /// Модификатор заклинаний
  static int spellModifier(Character character) {
    final ability = character.spellcastingAbility;
    if (ability == null) return 0;
    return abilityModifier(abilityScore(character, ability));
  }

  /// Класс сложности спасброска от заклинаний
  static int spellSaveDc(Character character) {
    return 8 + proficiencyBonus(character) + spellModifier(character);
  }

  /// Бонус атаки заклинаниями
  static int spellAttackBonus(Character character) {
    return proficiencyBonus(character) + spellModifier(character);
  }
}
