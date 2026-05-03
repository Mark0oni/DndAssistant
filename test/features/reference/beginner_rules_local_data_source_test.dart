import 'package:dnd_assistant/features/reference/data/beginner/beginner_rules_local_data_source.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BeginnerRulesLocalDataSource', () {
    final dataSource = const BeginnerRulesLocalDataSource();

    test('содержит обязательный объём карточек и словарь', () {
      final entries = dataSource.loadRules();
      expect(entries.length, greaterThanOrEqualTo(30));

      final glossary = entries.where((e) => e.category == 'terms').toList();
      expect(glossary.length, greaterThanOrEqualTo(30));
    });

    test('содержит базовые обязательные разделы', () {
      final entries = dataSource.loadRules();
      final ids = entries.map((e) => e.id).toSet();
      expect(ids.contains('intro-what-is-dnd'), isTrue);
      expect(ids.contains('dice-basics'), isTrue);
      expect(ids.contains('combat-turn-structure'), isTrue);
      expect(ids.contains('concentration'), isTrue);
      expect(ids.contains('first-session-checklist'), isTrue);
    });
  });
}
