import '../../../../domain/models/reference/reference_item_model.dart';

/// Модель секции внутри карточки правила для новичка
class BeginnerRuleSection {
  const BeginnerRuleSection({
    required this.title,
    required this.body,
    this.whyItMatters = '',
    this.examples = const [],
  });

  final String title;
  final String body;
  final String whyItMatters;
  final List<String> examples;

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'body': body,
      'whyItMatters': whyItMatters,
      'examples': examples,
    };
  }
}

/// Доменная сущность карточки beginner-справочника
class BeginnerRuleEntry {
  const BeginnerRuleEntry({
    required this.id,
    required this.title,
    required this.summary,
    required this.category,
    required this.learningOrder,
    required this.sections,
    this.tags = const [],
    this.aliases = const [],
    this.relatedIds = const [],
    this.isCore = true,
    this.isFrequentlyUsed = true,
    this.hasExamples = true,
    this.isOfflineReady = true,
    this.source = 'local',
    this.sourceSlug,
    this.originalTitle,
  });

  final String id;
  final String title;
  final String summary;
  final String category;
  final int learningOrder;
  final List<BeginnerRuleSection> sections;
  final List<String> tags;
  final List<String> aliases;
  final List<String> relatedIds;
  final bool isCore;
  final bool isFrequentlyUsed;
  final bool hasExamples;
  final bool isOfflineReady;
  final String source;
  final String? sourceSlug;
  final String? originalTitle;

  ReferenceItem toReferenceItem() {
    final firstBody = sections.isNotEmpty ? sections.first.body : summary;
    return ReferenceItem(
      id: id,
      name: title,
      description: summary,
      data: {
        'type': 'beginner_rule',
        'category': category,
        'learningOrder': learningOrder,
        'sections': sections.map((e) => e.toJson()).toList(growable: false),
        'tags': tags,
        'aliases': aliases,
        'relatedIds': relatedIds,
        'isCore': isCore,
        'isFrequentlyUsed': isFrequentlyUsed,
        'hasExamples': hasExamples,
        'isOfflineReady': isOfflineReady,
        'source': source,
        'sourceSlug': sourceSlug,
        'name_en': originalTitle ?? title,
        'bodyPreview': firstBody,
      },
    );
  }
}
