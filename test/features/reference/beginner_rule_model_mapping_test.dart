import 'package:dnd_assistant/features/reference/data/beginner/beginner_rule_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('BeginnerRuleEntry корректно маппится в ReferenceItem', () {
    const entry = BeginnerRuleEntry(
      id: 'sample',
      title: 'Тестовая карточка',
      summary: 'Краткое описание',
      category: 'basics',
      learningOrder: 5,
      sections: [
        BeginnerRuleSection(
          title: 'Раздел',
          body: 'Текст',
          whyItMatters: 'Зачем',
          examples: ['Пример 1'],
        ),
      ],
      tags: ['tag'],
      aliases: ['alias'],
      relatedIds: ['next'],
      source: 'local',
    );

    final item = entry.toReferenceItem();
    expect(item.id, 'sample');
    expect(item.name, 'Тестовая карточка');
    expect(item.data['category'], 'basics');
    expect(item.data['learningOrder'], 5);
    expect(item.data['sections'], isA<List<dynamic>>());
    expect(item.data['aliases'], isA<List<dynamic>>());
  });
}
