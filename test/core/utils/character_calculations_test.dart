import 'package:dnd_assistant/core/utils/character_calculations.dart';
import 'package:dnd_assistant/domain/models/character/character_constants.dart';
import 'package:dnd_assistant/domain/models/character/character_model.dart';
import 'package:flutter_test/flutter_test.dart';

Character _minimalCharacter({
  int level = 3,
  Map<String, int>? abilityScores,
  Map<String, bool>? savingThrows,
  Map<String, bool>? skills,
  Map<String, bool>? expertiseSkills,
  String? spellcastingAbility,
}) {
  return Character(
    name: 'Tester',
    level: level,
    race: 'Human',
    characterClass: 'Wizard',
    background: 'Sage',
    alignment: 'N',
    abilityScores: abilityScores ?? CharacterConstants.defaultAbilityScores,
    savingThrows: savingThrows,
    skills: skills,
    expertiseSkills: expertiseSkills,
    spellcastingAbility: spellcastingAbility,
  );
}

void main() {
  group('CharacterCalculations', () {
    test('abilityModifier uses floor((score-10)/2)', () {
      expect(CharacterCalculations.abilityModifier(10), 0);
      expect(CharacterCalculations.abilityModifier(8), -1);
      expect(CharacterCalculations.abilityModifier(20), 5);
    });

    test('formatModifier signs', () {
      expect(CharacterCalculations.formatModifier(3), '+3');
      expect(CharacterCalculations.formatModifier(-2), '-2');
    });

    test('proficiencyBonus from level getter', () {
      expect(_minimalCharacter(level: 1).proficiencyBonus, 2);
      expect(_minimalCharacter(level: 5).proficiencyBonus, 3);
      expect(_minimalCharacter(level: 9).proficiencyBonus, 4);
    });

    test('savingThrowBonus adds proficiency when proficient', () {
      final c = _minimalCharacter(
        abilityScores: {'str': 14, 'dex': 10, 'con': 10, 'int': 10, 'wis': 10, 'cha': 10},
        savingThrows: {'str': true},
      );
      expect(
        CharacterCalculations.savingThrowBonus(c, 'str'),
        CharacterCalculations.abilityModifier(14) + c.proficiencyBonus,
      );
    });

    test('spellSaveDc and spellAttackBonus', () {
      final c = _minimalCharacter(
        level: 5,
        abilityScores: {'str': 10, 'dex': 10, 'con': 10, 'int': 16, 'wis': 10, 'cha': 10},
        spellcastingAbility: 'int',
      );
      expect(CharacterCalculations.spellModifier(c), 3);
      expect(
        CharacterCalculations.spellSaveDc(c),
        8 + c.proficiencyBonus + 3,
      );
      expect(
        CharacterCalculations.spellAttackBonus(c),
        c.proficiencyBonus + 3,
      );
    });
  });
}
