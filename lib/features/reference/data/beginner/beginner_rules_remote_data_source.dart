import '../../../../domain/models/reference/reference_item_model.dart';
import '../../../../services/open5e_service.dart';
import '../../../../services/translate_service.dart';
import '../../content/reference_game_terms_localizer.dart';
import 'beginner_rule_models.dart';

/// Remote-обогащение beginner-раздела данными Open5e
class BeginnerRulesRemoteDataSource {
  BeginnerRulesRemoteDataSource({Open5eService? open5eService})
      : _open5eService = open5eService ?? Open5eService();

  final Open5eService _open5eService;
  final Map<String, String> _translationCache = {};

  static const Set<String> _priorityConditionSlugs = {
    'blinded',
    'charmed',
    'frightened',
    'grappled',
    'invisible',
    'paralyzed',
    'poisoned',
    'prone',
    'restrained',
    'stunned',
    'unconscious',
  };

  static const Map<String, String> _conditionNamesRu = {
    'blinded': 'Ослеплён',
    'charmed': 'Очарован',
    'frightened': 'Испуган',
    'grappled': 'Схвачен',
    'invisible': 'Невидим',
    'paralyzed': 'Парализован',
    'poisoned': 'Отравлен',
    'prone': 'Сбит с ног',
    'restrained': 'Опутан',
    'stunned': 'Оглушён',
    'unconscious': 'Без сознания',
  };

  Future<List<BeginnerRuleEntry>> loadConditionEntries() async {
    final response = await _open5eService.getConditions();
    final prioritized = response.results.where((item) {
      return _priorityConditionSlugs.contains(item.id.toLowerCase());
    }).toList(growable: false);
    return Future.wait(
      prioritized.map(_mapConditionToEntry),
    );
  }

  Future<BeginnerRuleEntry> _mapConditionToEntry(ReferenceItem item) async {
    final slug = item.id.toLowerCase();
    final conditionNameRu = _conditionNamesRu[slug] ??
        await _translateToRu(
          ReferenceGameTermsLocalizer.localize(item.name).trim(),
        );
    final effects = item.getStringList('effects') ?? const [];
    final translatedEffects = (await Future.wait(
      effects.map((effect) async {
        final localized = ReferenceGameTermsLocalizer.localize(effect).trim();
        return _translateToRu(localized);
      }),
    ))
        .where((effect) => effect.trim().isNotEmpty)
        .toList(growable: false);
    final conciseEffects = translatedEffects.take(3).toList(growable: false);
    final summary = item.description.trim().isNotEmpty
        ? await _translateToRu(
            ReferenceGameTermsLocalizer.localize(item.description).trim(),
          )
        : 'Ключевое состояние, которое часто влияет на решения в бою и проверках';

    return BeginnerRuleEntry(
      id: 'condition-${item.id}',
      title: 'Состояние: $conditionNameRu',
      summary: summary,
      category: 'conditions',
      learningOrder: 120,
      sections: [
        BeginnerRuleSection(
          title: 'Как работает',
          body: conciseEffects.isNotEmpty
              ? conciseEffects.join('\n')
              : 'Подробности доступны в полном описании состояния.',
          whyItMatters: 'Эти ограничения часто меняют тактику в бою.',
          examples: conciseEffects.take(2).toList(growable: false),
        ),
      ],
      tags: [
        'состояние',
        'эффект',
        slug,
        conditionNameRu.toLowerCase(),
      ],
      aliases: [
        slug,
        conditionNameRu.toLowerCase(),
      ],
      relatedIds: const ['concentration', 'combat-turn-structure'],
      source: 'open5e',
      sourceSlug: item.id,
      originalTitle: item.name,
      isCore: true,
      hasExamples: conciseEffects.isNotEmpty,
      isFrequentlyUsed: true,
      isOfflineReady: false,
    );
  }

  Future<String> _translateToRu(String text) async {
    final source = text.trim();
    if (source.isEmpty) return source;

    final cached = _translationCache[source];
    if (cached != null && cached.isNotEmpty) {
      return cached;
    }

    if (!_looksMostlyEnglish(source)) {
      _translationCache[source] = source;
      return source;
    }

    try {
      final translated = (await TranslateService.translate(source)).trim();
      if (translated.isNotEmpty) {
        _translationCache[source] = translated;
        return translated;
      }
    } catch (_) {
      // Если перевод недоступен, оставляем локализованный словарём вариант
    }

    _translationCache[source] = source;
    return source;
  }

  bool _looksMostlyEnglish(String text) {
    final hasCyrillic = RegExp(r'[\u0400-\u04FF]').hasMatch(text);
    if (hasCyrillic) return false;
    return RegExp(r'[A-Za-z]{3,}').hasMatch(text);
  }
}
