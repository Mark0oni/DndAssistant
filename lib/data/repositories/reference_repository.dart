import 'dart:io';
import '../../domain/models/reference/reference_category_model.dart';
import '../../domain/models/reference/reference_item_model.dart';
import '../../domain/models/reference/api_response_model.dart';
import '../../services/open5e_service.dart';
import '../../services/translate_service.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/reference_constants.dart';
import '../../core/constants/reference_filters_mapping.dart';
import '../../core/constants/reference_category_data.dart';
import '../../domain/reference/search/reference_search_ranker.dart';
import '../db/db_helper.dart';
import '../../features/reference/data/beginner/beginner_rule_models.dart';
import '../../features/reference/data/beginner/beginner_rules_local_data_source.dart';
import '../../features/reference/data/beginner/beginner_rules_remote_data_source.dart';

/// Репозиторий для работы со справочником через Open5e API с кэшированием и переводом
class ReferenceRepository {
  final Open5eService _open5eService = Open5eService();
  final DBHelper _dbHelper = DBHelper.instance;
  final BeginnerRulesLocalDataSource _beginnerLocalDataSource =
      const BeginnerRulesLocalDataSource();
  final BeginnerRulesRemoteDataSource _beginnerRemoteDataSource =
      BeginnerRulesRemoteDataSource();
  static const Duration _translationCacheTtl = Duration(days: 30);
  bool _monsterCacheSanitized = false;
  bool _referenceImageCacheSanitized = false;

  bool _isRuQuery(String? query) {
    if (query == null || query.trim().isEmpty) return false;
    return RegExp(r'[\u0400-\u04FF]').hasMatch(query);
  }

  bool _hasMeaningfulValue(dynamic value) {
    if (value == null) return false;
    if (value is String) return value.trim().isNotEmpty;
    if (value is List) return value.isNotEmpty;
    if (value is Map) return value.isNotEmpty;
    return true;
  }

  Future<String> _translateOrOriginal(String text) async {
    final source = text.trim();
    if (source.isEmpty) return source;
    try {
      final translated = await _translatePrimary(source);
      if (translated.trim().isEmpty) {
        return source;
      }

      // Если перевод вернул почти исходный английский текст, пробуем
      // более надёжный режим: разбиваем на короткие сегменты и переводим по частям
      if (_looksUntranslated(source, translated)) {
        final segmented = await _translateBySegments(source);
        if (segmented.trim().isNotEmpty &&
            !_looksUntranslated(source, segmented)) {
          return segmented;
        }
      }

      return translated;
    } catch (_) {
      return source;
    }
  }

  Future<String> _translatePrimary(String source) async {
    return _sanitizeTranslatedText(
      await TranslateService.translate(source),
    );
  }

  bool _looksUntranslated(String source, String translated) {
    final s = source.trim();
    final t = translated.trim();
    if (t.isEmpty) return true;
    final sourceHasLatin = RegExp(r'[A-Za-z]{3,}').hasMatch(s);
    final translatedHasLatin = RegExp(r'[A-Za-z]{3,}').hasMatch(t);
    final normalizedSource = s.toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    final normalizedTranslated =
        t.toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    return sourceHasLatin &&
        translatedHasLatin &&
        normalizedSource == normalizedTranslated;
  }

  Future<String> _translateBySegments(String source) async {
    final lines =
        source.split('\n').map((e) => e.trimRight()).toList(growable: false);
    final out = <String>[];

    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) {
        out.add('');
        continue;
      }

      final segments = _splitForFallbackTranslation(trimmed);
      final translatedSegments = <String>[];
      for (final segment in segments) {
        final seg = segment.trim();
        if (seg.isEmpty) continue;
        try {
          final translated = await _translatePrimary(seg);
          translatedSegments.add(translated.isNotEmpty ? translated : seg);
        } catch (_) {
          translatedSegments.add(seg);
        }
      }
      out.add(translatedSegments.join(' '));
    }

    return out.join('\n').trim();
  }

  List<String> _splitForFallbackTranslation(String text) {
    // Разбиваем длинный абзац на короткие сегменты по точкам/;/:, чтобы снизить
    // вероятность частичного не-перевода в одном большом запросе
    final parts = text
        .split(RegExp(r'(?<=[\.\!\?;:])\s+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList(growable: false);
    if (parts.isEmpty) return [text];
    return parts;
  }

  String _sanitizeTranslatedText(String input) {
    var text = input.trim();
    if (text.isEmpty) return text;
    text = text.replaceAll(RegExp(r'\$\d+\s*:\s*'), '');
    text = text.replaceAll(RegExp(r'\$\d+'), '');
    text = text.replaceAll(RegExp(r'^\s*[*+-]\s+', multiLine: true), '');
    text = text.replaceAll(RegExp(r'^\s*\d+\.\s+', multiLine: true), '');
    return text.trim();
  }

  Map<String, dynamic> _mergePreferMeaningful(
    Map<String, dynamic> baseData,
    Map<String, dynamic> overrideData,
  ) {
    final merged = <String, dynamic>{...baseData};
    for (final entry in overrideData.entries) {
      if (_hasMeaningfulValue(entry.value)) {
        merged[entry.key] = entry.value;
      }
    }
    return merged;
  }

  String _formatRichListEntry(dynamic value) {
    if (value == null) return '';
    if (value is Map) {
      final name = value['name']?.toString().trim();
      final desc = value['desc']?.toString().trim() ??
          value['description']?.toString().trim();
      final text = value['text']?.toString().trim();

      final lines = <String>[];
      if (name != null && name.isNotEmpty) lines.add(name);
      if (desc != null && desc.isNotEmpty) {
        lines.add(desc);
      } else if (text != null && text.isNotEmpty) {
        lines.add(text);
      }
      if (lines.isNotEmpty) return lines.join('\n');

      final generic = <String>[];
      for (final entry in value.entries) {
        final key = entry.key.toString().trim();
        final val = entry.value?.toString().trim() ?? '';
        if (key.isEmpty || val.isEmpty) continue;
        generic.add('$key: $val');
      }
      return generic.join('\n');
    }
    return value.toString().trim();
  }

  bool _isCacheExpired(int? updatedAtMs) {
    if (updatedAtMs == null || updatedAtMs <= 0) return true;
    final updatedAt = DateTime.fromMillisecondsSinceEpoch(updatedAtMs);
    return DateTime.now().difference(updatedAt) > _translationCacheTtl;
  }

  bool _hasRequiredLocalizedFields(
    String categoryId,
    Map<String, dynamic> cachedJson,
  ) {
    bool hasTextField(String key) {
      final value = cachedJson[key];
      return value is String && value.trim().isNotEmpty;
    }

    bool hasLatinWords(String text) {
      return RegExp(r'[A-Za-z]{3,}').hasMatch(text);
    }

    switch (categoryId) {
      case ReferenceConstants.categorySpells:
        final hasCoreFields = hasTextField('name') &&
            hasTextField('desc_ru') &&
            hasTextField('school_ru') &&
            hasTextField('casting_time_ru') &&
            hasTextField('duration_ru');
        if (!hasCoreFields) return false;

        final descRu = (cachedJson['desc_ru'] as String?) ?? '';
        final higherLevelRu = (cachedJson['higher_level_ru'] as String?) ?? '';
        final dndClassRu = (cachedJson['dnd_class_ru'] as String?) ?? '';
        final hasUntranslated = hasLatinWords(descRu) ||
            (higherLevelRu.isNotEmpty && hasLatinWords(higherLevelRu)) ||
            (dndClassRu.isNotEmpty && hasLatinWords(dndClassRu));
        return !hasUntranslated;
      case ReferenceConstants.categoryMonsters:
        final hasCoreFields = hasTextField('name_ru') &&
            hasTextField('type_ru') &&
            hasTextField('alignment_ru') &&
            hasTextField('skills_ru') &&
            hasTextField('saving_throws_ru');
        if (!hasCoreFields) return false;

        // Старый кэш мог хранить в desc_ru только сводку
        // "size type, alignment". Для detail это даёт дублирование
        if (_isMonsterSummaryDescription(cachedJson)) {
          return false;
        }

        bool listHasLatin(String key, {String? dataKey}) {
          final rootValue = cachedJson[key];
          if (rootValue is List &&
              rootValue.any((e) => hasLatinWords(e.toString()))) {
            return true;
          }
          final nestedData = cachedJson['data'];
          if (nestedData is Map) {
            final nestedValue = nestedData[dataKey ?? key] ?? nestedData[key];
            if (nestedValue is List &&
                nestedValue.any((e) => hasLatinWords(e.toString()))) {
              return true;
            }
          }
          return false;
        }

        final skillsRu = (cachedJson['skills_ru'] as String?) ?? '';
        final savingThrowsRu =
            (cachedJson['saving_throws_ru'] as String?) ?? '';
        final hasUntranslated = hasLatinWords(skillsRu) ||
            hasLatinWords(savingThrowsRu) ||
            listHasLatin('actions', dataKey: 'actions') ||
            listHasLatin('bonus_actions', dataKey: 'bonusActions') ||
            listHasLatin('reactions', dataKey: 'reactions') ||
            listHasLatin('special_abilities', dataKey: 'specialAbilities') ||
            listHasLatin('legendary_actions', dataKey: 'legendaryActions');
        return !hasUntranslated;
      case ReferenceConstants.categoryEquipment:
        final data = cachedJson['data'];
        if (data is! Map) return false;
        final properties = data['properties'];
        return hasTextField('name') &&
            data['type'] != null &&
            (properties is List ? properties.isNotEmpty : true);
      case ReferenceConstants.categoryConditions:
        final data = cachedJson['data'];
        if (data is! Map) return false;
        final effects = data['effects'];
        return hasTextField('name') && effects is List && effects.isNotEmpty;
      case ReferenceConstants.categoryFeats:
        final data = cachedJson['data'];
        if (data is! Map) return false;
        final effects = data['effectsDesc'];
        final hasUntranslatedEffects =
            effects is List && effects.any((e) => hasLatinWords(e.toString()));
        final hasPlaceholderEffects = effects is List &&
            effects.any((e) => e.toString().contains(RegExp(r'\$\d+')));
        return hasTextField('name') &&
            data.containsKey('prerequisite') &&
            !hasUntranslatedEffects &&
            !hasPlaceholderEffects;
      case ReferenceConstants.categoryBeginnerRules:
        final data = cachedJson['data'];
        return hasTextField('name_ru') &&
            data is Map &&
            data['category'] != null &&
            data['sections'] is List;
      default:
        return hasTextField('name');
    }
  }

  bool _isMonsterSummaryDescription(Map<String, dynamic> cachedJson) {
    final desc =
        ((cachedJson['description_ru'] as String?)?.trim().isNotEmpty ?? false)
            ? (cachedJson['description_ru'] as String).trim()
            : ((cachedJson['desc_ru'] as String?)?.trim().isNotEmpty ?? false)
                ? (cachedJson['desc_ru'] as String).trim()
                : ((cachedJson['description'] as String?)?.trim().isNotEmpty ??
                        false)
                    ? (cachedJson['description'] as String).trim()
                    : ((cachedJson['desc'] as String?)?.trim() ?? '');
    if (desc.isEmpty) return false;

    final size = (cachedJson['size_ru'] as String?)?.trim().isNotEmpty == true
        ? (cachedJson['size_ru'] as String).trim()
        : ((cachedJson['size'] as String?)?.trim() ?? '');
    final type = (cachedJson['type_ru'] as String?)?.trim().isNotEmpty == true
        ? (cachedJson['type_ru'] as String).trim()
        : ((cachedJson['type'] as String?)?.trim() ?? '');
    final alignment =
        (cachedJson['alignment_ru'] as String?)?.trim().isNotEmpty == true
            ? (cachedJson['alignment_ru'] as String).trim()
            : ((cachedJson['alignment'] as String?)?.trim() ?? '');

    final summary = '$size $type, $alignment'.trim();
    if (summary.isEmpty) return false;
    return _normalizeComparable(desc) == _normalizeComparable(summary);
  }

  String _normalizeComparable(String value) {
    return value.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  Future<bool> _shouldRefreshCachedTranslation(
    String categoryId,
    String slug,
  ) async {
    final cached = await _dbHelper.getCachedReferenceItem(
      type: categoryId,
      slug: slug,
      lang: 'ru',
    );
    if (cached == null) return true;

    final cachedJson = cached['json'];
    if (cachedJson is! Map<String, dynamic>) return true;
    final updatedAtMs = cached['updated_at'] as int?;

    if (_isCacheExpired(updatedAtMs)) return true;
    return !_hasRequiredLocalizedFields(categoryId, cachedJson);
  }

  /// Загружает список всех категорий
  Future<List<ReferenceCategory>> getCategories() async {
    return ReferenceCategoryData.categories
        .map(
          (data) => ReferenceCategory(
            id: data.id,
            name: data.name,
            description: data.description,
            icon: data.icon,
          ),
        )
        .toList();
  }

  /// Загружает элементы категории с фильтрами и поиском
  Future<Open5eApiResponse> getCategoryItems({
    required String categoryId,
    String? search,
    Map<String, dynamic>? filters,
    String? url,
  }) async {
    await _sanitizeReferenceImageCacheOnce();

    if (categoryId == ReferenceConstants.categoryMonsters) {
      await _sanitizeMonsterCacheDescriptionsOnce();
    }

    if (_isRuQuery(search)) {
      return await _getCategoryItemsFromCache(
        categoryId: categoryId,
        search: search,
      );
    }

    Open5eApiResponse response;
    try {
      switch (categoryId) {
        case ReferenceConstants.categorySpells:
          final schoolFilter = filters?['school'] as String?;
          final mappedSchool =
              ReferenceFiltersMapping.mapSpellSchoolToApi(schoolFilter);

          response = await _open5eService.getSpells(
            search: search,
            level: filters?['level'] as int?,
            school: mappedSchool,
            dndClass: filters?['class'] as String?,
            url: url,
          );
          break;

        case ReferenceConstants.categoryMonsters:
          response = await _open5eService.getMonsters(
            search: search,
            challengeRating: filters?['challenge_rating'] as String?,
            type: filters?['type'] as String?,
            size: filters?['size'] as String?,
            url: url,
          );
          break;

        case ReferenceConstants.categoryEquipment:
          response = await _open5eService.getEquipment(
            search: search,
            category: filters?['category'] as String?,
            url: url,
          );
          break;

        case ReferenceConstants.categoryFeats:
          response = await _open5eService.getFeats(
            search: search,
            url: url,
          );
          break;

        case ReferenceConstants.categoryConditions:
          response = await _open5eService.getConditions(
            search: search,
            url: url,
          );
          break;
        case ReferenceConstants.categoryBeginnerRules:
          return await _getBeginnerRulesResponse(
            search: search,
            filters: filters,
          );

        default:
          throw Exception(
            AppStrings.unknownReferenceCategory
                .replaceAll('{categoryId}', categoryId),
          );
      }

      final enrichedResults = await Future.wait(
        response.results.map((item) => _enrichItemWithCache(item, categoryId)),
      );
      var filteredResults = _applyClientSideFilters(
        enrichedResults,
        categoryId,
        filters,
      );

      // Пост-ранжирование латинского запроса на клиенте (первая страница, без url пагинации)
      final q = search?.trim() ?? '';
      if (q.isNotEmpty && (url == null || url.isEmpty) && !_isRuQuery(search)) {
        final ranked = ReferenceSearchRanker.rankReferenceItems(
          filteredResults,
          categoryId,
          q,
          const {},
        );
        if (ranked.isNotEmpty) {
          filteredResults = ranked;
        }
      }

      return Open5eApiResponse(
        count: response.count,
        next: response.next,
        previous: response.previous,
        results: filteredResults,
      );
    } on SocketException {
      return await _getCategoryItemsFromCache(
        categoryId: categoryId,
        search: search,
      );
    } catch (e) {
      try {
        return await _getCategoryItemsFromCache(
          categoryId: categoryId,
          search: search,
        );
      } catch (_) {
        rethrow;
      }
    }
  }

  /// Загружает элементы из кэша (кириллический поиск — кандидаты из БД + ранжирование в Dart)
  Future<Open5eApiResponse> _getCategoryItemsFromCache({
    required String categoryId,
    String? search,
  }) async {
    final q = search?.trim() ?? '';

    if (q.isEmpty) {
      final cachedItems = await _dbHelper.getCachedReferenceItems(
        type: categoryId,
        search: null,
        lang: 'ru',
        limit: 100,
      );
      return _open5eResponseFromCacheRows(cachedItems, categoryId);
    }

    final tokens = ReferenceSearchRanker.queryTokenSet(q).toList();
    final rows = await _dbHelper.getCachedReferenceSearchCandidates(
      type: categoryId,
      tokens: tokens,
      lang: 'ru',
      limit: 450,
    );

    final jsonBySlug = <String, Map<String, dynamic>>{};
    for (final row in rows) {
      final slug = row['slug'] as String;
      final raw = row['json'];
      if (raw is Map<String, dynamic>) {
        jsonBySlug[slug] = raw;
      }
    }

    var items = rows.map((cached) {
      final json = cached['json'] as Map<String, dynamic>;
      return _cachedJsonToReferenceItem(
        json,
        categoryId,
        rowNameRu: cached['name_ru'] as String?,
      );
    }).toList();

    items = ReferenceSearchRanker.rankReferenceItems(
      items,
      categoryId,
      q,
      jsonBySlug,
    );

    const maxResults = 100;
    if (items.length > maxResults) {
      items = items.sublist(0, maxResults);
    }

    return Open5eApiResponse(
      count: items.length,
      next: null,
      previous: null,
      results: items,
    );
  }

  Future<Open5eApiResponse> _getBeginnerRulesResponse({
    String? search,
    Map<String, dynamic>? filters,
  }) async {
    final localEntries = _beginnerLocalDataSource.loadRules();
    final mergedById = <String, BeginnerRuleEntry>{
      for (final entry in localEntries) entry.id: entry,
    };

    try {
      final remoteEntries =
          await _beginnerRemoteDataSource.loadConditionEntries();
      for (final remote in remoteEntries) {
        mergedById[remote.id] = remote;
      }
    } catch (_) {
      // Если Open5e недоступен, продолжаем с локальным набором
    }

    var items =
        mergedById.values.map((entry) => entry.toReferenceItem()).toList(
              growable: false,
            );

    for (final item in items) {
      await _cacheBeginnerItem(item);
    }

    items = _applyClientSideFilters(
      items,
      ReferenceConstants.categoryBeginnerRules,
      filters,
    );

    final q = search?.trim() ?? '';
    if (q.isNotEmpty) {
      items = ReferenceSearchRanker.rankReferenceItems(
        items,
        ReferenceConstants.categoryBeginnerRules,
        q,
        const {},
      );
    }

    return Open5eApiResponse(
      count: items.length,
      next: null,
      previous: null,
      results: items,
    );
  }

  Future<void> _cacheBeginnerItem(ReferenceItem item) async {
    final data = Map<String, dynamic>.from(item.data);
    final jsonData = <String, dynamic>{
      'slug': item.id,
      'name': item.name,
      'name_ru': item.name,
      'name_en': item.data['name_en']?.toString() ?? item.name,
      'description_ru': item.description,
      'description': item.description,
      'desc_ru': item.description,
      'desc': item.description,
      'data': data,
    };
    await _dbHelper.cacheReferenceItem(
      type: ReferenceConstants.categoryBeginnerRules,
      slug: item.id,
      nameEn: item.data['name_en']?.toString() ?? item.name,
      nameRu: item.name,
      jsonData: jsonData,
      source: item.data['source']?.toString() ?? 'local',
      lang: 'ru',
    );
  }

  Open5eApiResponse _open5eResponseFromCacheRows(
    List<Map<String, dynamic>> cachedItems,
    String categoryId,
  ) {
    final results = cachedItems.map((cached) {
      final json = cached['json'] as Map<String, dynamic>;
      return _cachedJsonToReferenceItem(
        json,
        categoryId,
        rowNameRu: cached['name_ru'] as String?,
      );
    }).toList();

    return Open5eApiResponse(
      count: results.length,
      next: null,
      previous: null,
      results: results,
    );
  }

  List<ReferenceItem> _applyClientSideFilters(
    List<ReferenceItem> items,
    String categoryId,
    Map<String, dynamic>? filters,
  ) {
    if (filters == null || filters.isEmpty) return items;
    var filtered = items;

    if (categoryId == ReferenceConstants.categorySpells) {
      final dndClass = filters['class']?.toString().trim();
      final ritual = filters['ritual']?.toString().trim();
      final concentration = filters['concentration']?.toString().trim();

      if (dndClass != null && dndClass.isNotEmpty) {
        filtered = filtered.where((item) {
          final source = item.data['dndClass']?.toString().toLowerCase() ?? '';
          return source.contains(dndClass.toLowerCase());
        }).toList(growable: false);
      }
      if (ritual != null && ritual.isNotEmpty) {
        filtered = filtered.where((item) {
          final value = item.data['ritual']?.toString().toLowerCase() ?? '';
          return value == ritual.toLowerCase();
        }).toList(growable: false);
      }
      if (concentration != null && concentration.isNotEmpty) {
        filtered = filtered.where((item) {
          final value =
              item.data['concentration']?.toString().toLowerCase() ?? '';
          return value == concentration.toLowerCase();
        }).toList(growable: false);
      }
    }

    if (categoryId == ReferenceConstants.categoryMonsters) {
      final size = filters['size']?.toString().trim();
      if (size != null && size.isNotEmpty) {
        filtered = filtered.where((item) {
          final current = item.data['size']?.toString().toLowerCase() ?? '';
          return current == size.toLowerCase();
        }).toList(growable: false);
      }
    }

    if (categoryId == ReferenceConstants.categoryBeginnerRules) {
      final group = filters['group']?.toString().trim();
      final hasCoreFilter = filters.containsKey('coreOnly');
      final hasFrequentlyUsedFilter = filters.containsKey('frequentlyUsed');
      final hasExamplesFilter = filters.containsKey('examplesOnly');
      final hasSourceFilter = filters.containsKey('fromOpen5eOnly');
      final hasOfflineFilter = filters.containsKey('offlineOnly');

      final coreOnly = filters['coreOnly'] == true;
      final frequentlyUsed = filters['frequentlyUsed'] == true;
      final examplesOnly = filters['examplesOnly'] == true;
      final fromOpen5eOnly = filters['fromOpen5eOnly'] == true;
      final offlineOnly = filters['offlineOnly'] == true;

      if (group != null && group.isNotEmpty && group != 'all') {
        filtered = filtered.where((item) {
          final current = item.data['category']?.toString().trim() ?? '';
          return current == group;
        }).toList(growable: false);
      }
      if (hasCoreFilter) {
        filtered = filtered
            .where((item) => item.data['isCore'] == coreOnly)
            .toList(growable: false);
      }
      if (hasFrequentlyUsedFilter) {
        filtered = filtered
            .where((item) => item.data['isFrequentlyUsed'] == frequentlyUsed)
            .toList(growable: false);
      }
      if (hasExamplesFilter) {
        filtered = filtered
            .where((item) => item.data['hasExamples'] == examplesOnly)
            .toList(growable: false);
      }
      if (hasSourceFilter) {
        filtered = filtered.where((item) {
          final source = item.data['source']?.toString() ?? '';
          final isOpen5e = source == 'open5e' || source == 'mixed';
          return isOpen5e == fromOpen5eOnly;
        }).toList(growable: false);
      }
      if (hasOfflineFilter) {
        filtered = filtered
            .where((item) => item.data['isOfflineReady'] == offlineOnly)
            .toList(growable: false);
      }
    }

    return filtered;
  }

  /// Обогащает элемент данными из кэша (если есть RU версия)
  Future<ReferenceItem> _enrichItemWithCache(
    ReferenceItem item,
    String categoryId,
  ) async {
    final cached = await _dbHelper.getCachedReferenceItem(
      type: categoryId,
      slug: item.id,
      lang: 'ru',
    );

    if (cached == null) {
      return item;
    }

    final cachedJson = cached['json'] as Map<String, dynamic>;
    final cachedData = _getDataFromCachedJson(cachedJson, categoryId);
    final mergedData = Map<String, dynamic>.from(
        _mergePreferMeaningful(item.data, cachedData));
    final nameEn = (cachedJson['name_en'] as String?)?.trim();
    final namePlain = (cachedJson['name'] as String?)?.trim() ?? '';
    final originalName =
        (nameEn != null && nameEn.isNotEmpty) ? nameEn : namePlain;
    if (originalName.isNotEmpty) {
      mergedData['name_en'] = originalName;
    }
    final translatedDescription =
        _getDescriptionFromCachedJson(cachedJson, categoryId);
    final resolvedName = _displayNameFromCachedJson(
      cachedJson,
      cached['name_ru'] as String?,
    );
    final name =
        resolvedName.trim().isNotEmpty ? resolvedName.trim() : item.name;
    return ReferenceItem(
      id: item.id,
      name: name,
      description: translatedDescription.isNotEmpty
          ? translatedDescription
          : item.description,
      data: mergedData,
    );
  }

  /// Получает описание из кэшированного JSON
  String _getDescriptionFromCachedJson(
    Map<String, dynamic> json,
    String categoryId,
  ) {
    switch (categoryId) {
      case ReferenceConstants.categorySpells:
        return json['desc_ru'] as String? ?? json['desc'] as String? ?? '';
      case ReferenceConstants.categoryMonsters:
        final directRu = (json['description_ru'] as String?)?.trim() ??
            (json['desc_ru'] as String?)?.trim() ??
            '';
        if (directRu.isNotEmpty) {
          return directRu;
        }
        final direct = (json['description'] as String?)?.trim() ??
            (json['desc'] as String?)?.trim() ??
            '';
        if (direct.isNotEmpty) {
          return direct;
        }
        // Не используем size/type/alignment как описание: эти данные уже
        // отображаются в сводке и в секциях характеристик
        return '';
      default:
        return json['description_ru'] as String? ??
            json['desc_ru'] as String? ??
            json['description'] as String? ??
            json['desc'] as String? ??
            '';
    }
  }

  /// Получает данные из кэшированного JSON
  Map<String, dynamic> _getDataFromCachedJson(
    Map<String, dynamic> json,
    String categoryId,
  ) {
    switch (categoryId) {
      case ReferenceConstants.categorySpells:
        return {
          'level': json['level'],
          'school': json['school_ru'] as String? ?? json['school'] as String?,
          'castingTime': json['casting_time_ru'] as String? ??
              json['casting_time'] as String?,
          'range': json['range_ru'] as String? ?? json['range'] as String?,
          'components':
              json['components_ru'] as String? ?? json['components'] as String?,
          'material':
              json['material_ru'] as String? ?? json['material'] as String?,
          'duration':
              json['duration_ru'] as String? ?? json['duration'] as String?,
          'concentration': json['concentration_ru'] as String? ??
              json['concentration'] as String?,
          'ritual': json['ritual'],
          'higherLevel': json['higher_level_ru'] as String? ??
              json['higher_level'] as String?,
          'dndClass':
              json['dnd_class_ru'] as String? ?? json['dnd_class'] as String?,
        };
      case ReferenceConstants.categoryMonsters:
        return {
          'size': json['size_ru'] as String? ?? json['size'] as String?,
          'type': json['type_ru'] as String? ?? json['type'] as String?,
          'alignment':
              json['alignment_ru'] as String? ?? json['alignment'] as String?,
          'armorClass': json['armor_class'],
          'hitPoints': json['hit_points'],
          'hitDice': json['hit_dice'],
          'challengeRating': json['challenge_rating'],
          'speed': json['speed'],
          'strength': json['strength'],
          'dexterity': json['dexterity'],
          'constitution': json['constitution'],
          'intelligence': json['intelligence'],
          'wisdom': json['wisdom'],
          'charisma': json['charisma'],
          'subtype': json['subtype'],
          'group': json['group'],
          'armorDesc': json['armor_desc'],
          'senses': json['senses_ru'] as String? ?? json['senses'] as String?,
          'languages':
              json['languages_ru'] as String? ?? json['languages'] as String?,
          'damageVulnerabilities':
              json['damage_vulnerabilities_ru'] as String? ??
                  json['damage_vulnerabilities'] as String?,
          'damageResistances': json['damage_resistances_ru'] as String? ??
              json['damage_resistances'] as String?,
          'damageImmunities': json['damage_immunities_ru'] as String? ??
              json['damage_immunities'] as String?,
          'conditionImmunities': json['condition_immunities_ru'] as String? ??
              json['condition_immunities'] as String?,
          'skills': json['skills_ru'] as String? ?? json['skills'] as String?,
          'savingThrows': json['saving_throws_ru'] as String? ??
              json['saving_throws'] as String?,
          'perception':
              json['perception_ru'] as String? ?? json['perception'] as String?,
          'challengeXp': json['challenge_rating_xp'],
          'legendaryDesc': json['legendary_desc_ru'] as String? ??
              json['legendary_desc'] as String?,
          'spellList':
              json['spell_list_ru'] as String? ?? json['spell_list'] as String?,
          'environments': (json['environments_ru'] as List?)
                  ?.map((e) => e.toString())
                  .toList() ??
              (json['environments'] as List?)
                  ?.map((e) => e.toString())
                  .toList(),
          'actions':
              (json['actions'] as List?)?.map((e) => e.toString()).toList(),
          'bonusActions': (json['bonus_actions'] as List?)
              ?.map((e) => e.toString())
              .toList(),
          'reactions':
              (json['reactions'] as List?)?.map((e) => e.toString()).toList(),
          'specialAbilities': (json['special_abilities'] as List?)
              ?.map((e) => e.toString())
              .toList(),
          'legendaryActions': (json['legendary_actions'] as List?)
              ?.map((e) => e.toString())
              .toList(),
          'documentTitle': json['document__title'],
          'documentUrl': json['document__url'],
        };
      default:
        return json['data'] as Map<String, dynamic>? ?? {};
    }
  }

  /// Имя для UI: приоритет перевода из JSON/строки кэша, иначе EN из API
  String _displayNameFromCachedJson(
    Map<String, dynamic> json,
    String? rowNameRu,
  ) {
    final fromJson = json['name_ru'] as String?;
    if (fromJson != null && fromJson.trim().isNotEmpty) {
      return fromJson.trim();
    }
    if (rowNameRu != null && rowNameRu.trim().isNotEmpty) {
      return rowNameRu.trim();
    }
    return json['name'] as String? ?? json['name_en'] as String? ?? '';
  }

  /// Конвертирует кэшированный JSON в ReferenceItem
  ReferenceItem _cachedJsonToReferenceItem(
    Map<String, dynamic> json,
    String categoryId, {
    String? rowNameRu,
  }) {
    final displayName = _displayNameFromCachedJson(json, rowNameRu);
    final description = _getDescriptionFromCachedJson(json, categoryId);
    final data =
        Map<String, dynamic>.from(_getDataFromCachedJson(json, categoryId));
    final nameEn = (json['name_en'] as String?)?.trim();
    final namePlain = (json['name'] as String?)?.trim() ?? '';
    final originalName =
        (nameEn != null && nameEn.isNotEmpty) ? nameEn : namePlain;
    if (originalName.isNotEmpty) {
      data['name_en'] = originalName;
    }

    return ReferenceItem(
      id: json['slug'] as String? ?? '',
      name: displayName,
      description: description,
      data: data,
    );
  }

  /// Получает конкретный элемент по ID
  Future<ReferenceItem?> getItemById(
    String categoryId,
    String itemId, {
    ReferenceItem? seedItem,
  }) async {
    await _sanitizeReferenceImageCacheOnce();

    final cached = await _dbHelper.getCachedReferenceItem(
      type: categoryId,
      slug: itemId,
      lang: 'ru',
    );

    if (cached != null) {
      final cachedJson = cached['json'] as Map<String, dynamic>;
      final fromCache = _cachedJsonToReferenceItem(
        cachedJson,
        categoryId,
        rowNameRu: cached['name_ru'] as String?,
      );
      final seedMatches = seedItem != null && seedItem.id == itemId;
      final mergedWithSeed = seedMatches
          ? ReferenceItem(
              id: fromCache.id,
              name: fromCache.name,
              description: fromCache.description.trim().isNotEmpty
                  ? fromCache.description
                  : seedItem.description,
              data: _mergePreferMeaningful(seedItem.data, fromCache.data),
            )
          : fromCache;

      final cachedData = cachedJson['data'];
      final hasData = cachedData is Map && cachedData.isNotEmpty;
      final shouldRepairMissingData =
          categoryId == ReferenceConstants.categoryEquipment &&
              (!hasData && mergedWithSeed.data.isEmpty);
      final shouldRefreshTranslation =
          await _shouldRefreshCachedTranslation(categoryId, itemId);

      if (!shouldRepairMissingData && !shouldRefreshTranslation) {
        return mergedWithSeed;
      }
      ReferenceItem? sourceItem = seedMatches ? seedItem : null;
      if (sourceItem == null) {
        final response = await getCategoryItems(
          categoryId: categoryId,
          search: itemId,
        );
        try {
          sourceItem = response.results.firstWhere((i) => i.id == itemId);
        } catch (_) {
          sourceItem = null;
        }
      }

      if (sourceItem == null &&
          categoryId == ReferenceConstants.categorySpells) {
        sourceItem = await _open5eService.getSpellBySlug(itemId);
      }
      if (sourceItem == null &&
          categoryId == ReferenceConstants.categoryMonsters) {
        sourceItem = await _open5eService.getMonsterBySlug(itemId);
      }
      if (sourceItem == null &&
          categoryId == ReferenceConstants.categoryFeats) {
        sourceItem = await _open5eService.getFeatBySlug(itemId);
      }
      if (sourceItem == null &&
          categoryId == ReferenceConstants.categoryConditions) {
        sourceItem = await _open5eService.getConditionBySlug(itemId);
      }

      if (sourceItem == null) {
        return mergedWithSeed;
      }

      if (shouldRefreshTranslation) {
        await _translateAndCacheItem(sourceItem, categoryId);
        final refreshed = await _dbHelper.getCachedReferenceItem(
          type: categoryId,
          slug: itemId,
          lang: 'ru',
        );
        if (refreshed != null) {
          final refreshedJson = refreshed['json'] as Map<String, dynamic>;
          return _cachedJsonToReferenceItem(
            refreshedJson,
            categoryId,
            rowNameRu: refreshed['name_ru'] as String?,
          );
        }
      }

      final repairedJson = <String, dynamic>{...cachedJson};
      if (shouldRepairMissingData) {
        repairedJson['data'] = sourceItem.data;
      }
      await _dbHelper.cacheReferenceItem(
        type: categoryId,
        slug: itemId,
        nameEn: sourceItem.name,
        nameRu: (cached['name_ru'] as String?) ?? fromCache.name,
        jsonData: repairedJson,
      );
      return _cachedJsonToReferenceItem(
        repairedJson,
        categoryId,
        rowNameRu: cached['name_ru'] as String?,
      );
    }

    try {
      ReferenceItem? item;
      if (seedItem != null && seedItem.id == itemId) {
        item = seedItem;
      }

      if (item == null) {
        final response = await getCategoryItems(
          categoryId: categoryId,
          search: itemId,
        );

        try {
          item = response.results.firstWhere((i) => i.id == itemId);
        } catch (_) {
          if (response.hasNext) {
            String? nextUrl = response.next;
            while (nextUrl != null) {
              final nextResponse = await getCategoryItems(
                categoryId: categoryId,
                url: nextUrl,
              );
              try {
                item = nextResponse.results.firstWhere((i) => i.id == itemId);
                break;
              } catch (_) {
                nextUrl = nextResponse.next;
                if (nextUrl == null) break;
              }
            }
          }
        }
      }

      if (item == null) {
        if (categoryId == ReferenceConstants.categorySpells) {
          final humanSearch =
              itemId.replaceAll('-', ' ').replaceAll('_', ' ').trim();

          if (humanSearch.isNotEmpty && humanSearch != itemId) {
            final byNameResponse = await getCategoryItems(
              categoryId: categoryId,
              search: humanSearch,
            );
            try {
              item = byNameResponse.results.firstWhere((i) => i.id == itemId);
            } catch (_) {
              item = null;
            }
          }

          if (item == null) {
            item = await _open5eService.getSpellBySlug(itemId);
          }
        }

        if (item == null && categoryId == ReferenceConstants.categoryMonsters) {
          item = await _open5eService.getMonsterBySlug(itemId);
        }
        if (item == null && categoryId == ReferenceConstants.categoryFeats) {
          item = await _open5eService.getFeatBySlug(itemId);
        }
        if (item == null &&
            categoryId == ReferenceConstants.categoryConditions) {
          item = await _open5eService.getConditionBySlug(itemId);
        }

        if (item == null) {
          return null;
        }
      }

      await _translateAndCacheItem(item, categoryId);

      final cachedAfterTranslate = await _dbHelper.getCachedReferenceItem(
        type: categoryId,
        slug: itemId,
        lang: 'ru',
      );

      if (cachedAfterTranslate != null) {
        final cachedJson = cachedAfterTranslate['json'] as Map<String, dynamic>;
        return _cachedJsonToReferenceItem(
          cachedJson,
          categoryId,
          rowNameRu: cachedAfterTranslate['name_ru'] as String?,
        );
      }

      return item;
    } catch (e) {
      return null;
    }
  }

  /// Переводит элемент и сохраняет в кэш
  Future<void> _translateAndCacheItem(
    ReferenceItem item,
    String categoryId,
  ) async {
    try {
      if (categoryId == ReferenceConstants.categoryBeginnerRules) {
        await _cacheBeginnerItem(item);
        return;
      }
      final shouldRefresh = await _shouldRefreshCachedTranslation(
        categoryId,
        item.id,
      );
      if (!shouldRefresh) {
        return;
      }

      final translatedJson = <String, dynamic>{
        'slug': item.id,
        'name': item.name,
        'name_en': item.name,
        'data': item.data,
      };

      final nameRu = await _translateOrOriginal(item.name);
      translatedJson['name_ru'] = nameRu;
      String? descRu;
      if (item.description.isNotEmpty) {
        descRu = await _translateOrOriginal(item.description);
      }

      switch (categoryId) {
        case ReferenceConstants.categorySpells:
          await _translateSpellFields(item, translatedJson);
          break;
        case ReferenceConstants.categoryMonsters:
          await _translateMonsterFields(item, translatedJson);
          break;
        case ReferenceConstants.categoryFeats:
          await _translateFeatFields(item, translatedJson);
          break;
        case ReferenceConstants.categoryConditions:
          await _translateConditionFields(item, translatedJson);
          break;
        case ReferenceConstants.categoryEquipment:
          await _translateEquipmentFields(item, translatedJson);
          break;
      }

      if (descRu != null && descRu.trim().isNotEmpty) {
        if (categoryId == ReferenceConstants.categorySpells) {
          translatedJson['desc'] = item.description;
          translatedJson['desc_ru'] = descRu;
        } else if (categoryId == ReferenceConstants.categoryMonsters) {
          if (_shouldPersistMonsterDescription(
            sourceDescription: item.description,
            translatedDescription: descRu,
            translatedJson: translatedJson,
          )) {
            translatedJson['description'] = item.description;
            translatedJson['description_ru'] = descRu;
            translatedJson['desc'] = item.description;
            translatedJson['desc_ru'] = descRu;
          } else {
            // Для монстров не сохраняем дублирующее описание, чтобы не
            // показывать повтор текста секций "Черты и особенности"/"Действия"
            translatedJson.remove('description');
            translatedJson.remove('description_ru');
            translatedJson.remove('desc');
            translatedJson.remove('desc_ru');
          }
        } else {
          translatedJson['description'] = item.description;
          translatedJson['description_ru'] = descRu;
          translatedJson['desc'] = item.description;
          translatedJson['desc_ru'] = descRu;
        }
      }

      await _dbHelper.cacheReferenceItem(
        type: categoryId,
        slug: item.id,
        nameEn: item.name,
        nameRu: nameRu,
        jsonData: translatedJson,
      );
    } catch (e) {
      // Игнорируем ошибки перевода
    }
  }

  bool _shouldPersistMonsterDescription({
    required String sourceDescription,
    required String translatedDescription,
    required Map<String, dynamic> translatedJson,
  }) {
    final src = _normalizeComparable(sourceDescription);
    final ru = _normalizeComparable(translatedDescription);
    if (src.isEmpty && ru.isEmpty) return false;

    bool matchesAnyList(dynamic value) {
      if (value is! List) return false;
      for (final entry in value) {
        final normalized = _normalizeComparable(entry.toString());
        if (normalized.isEmpty) continue;
        if (src == normalized ||
            ru == normalized ||
            src.contains(normalized) ||
            ru.contains(normalized) ||
            normalized.contains(src) ||
            normalized.contains(ru)) {
          return true;
        }
      }
      return false;
    }

    if (matchesAnyList(translatedJson['special_abilities'])) return false;
    if (matchesAnyList(translatedJson['actions'])) return false;
    if (matchesAnyList(translatedJson['bonus_actions'])) return false;
    if (matchesAnyList(translatedJson['reactions'])) return false;
    if (matchesAnyList(translatedJson['legendary_actions'])) return false;

    final size = _normalizeComparable(
      ((translatedJson['size_ru'] as String?)?.trim().isNotEmpty ?? false)
          ? translatedJson['size_ru'].toString()
          : translatedJson['size']?.toString() ?? '',
    );
    final type = _normalizeComparable(
      ((translatedJson['type_ru'] as String?)?.trim().isNotEmpty ?? false)
          ? translatedJson['type_ru'].toString()
          : translatedJson['type']?.toString() ?? '',
    );
    final alignment = _normalizeComparable(
      ((translatedJson['alignment_ru'] as String?)?.trim().isNotEmpty ?? false)
          ? translatedJson['alignment_ru'].toString()
          : translatedJson['alignment']?.toString() ?? '',
    );
    final summary = _normalizeComparable('$size $type, $alignment');
    if (summary.isNotEmpty && (src == summary || ru == summary)) {
      return false;
    }

    return true;
  }

  Future<void> _sanitizeMonsterCacheDescriptionsOnce() async {
    if (_monsterCacheSanitized) return;
    _monsterCacheSanitized = true;
    try {
      final rows = await _dbHelper.getCachedReferenceItems(
        type: ReferenceConstants.categoryMonsters,
        lang: 'ru',
        limit: 1200,
      );

      for (final row in rows) {
        final rawJson = row['json'];
        if (rawJson is! Map<String, dynamic>) continue;
        final json = Map<String, dynamic>.from(rawJson);

        final sourceDescription =
            ((json['description'] as String?)?.trim().isNotEmpty ?? false)
                ? (json['description'] as String).trim()
                : ((json['desc'] as String?)?.trim() ?? '');
        final translatedDescription =
            ((json['description_ru'] as String?)?.trim().isNotEmpty ?? false)
                ? (json['description_ru'] as String).trim()
                : ((json['desc_ru'] as String?)?.trim() ?? '');

        final shouldKeep = _shouldPersistMonsterDescription(
          sourceDescription: sourceDescription,
          translatedDescription: translatedDescription,
          translatedJson: json,
        );
        if (shouldKeep) continue;

        json.remove('description');
        json.remove('description_ru');
        json.remove('desc');
        json.remove('desc_ru');

        await _dbHelper.cacheReferenceItem(
          type: ReferenceConstants.categoryMonsters,
          slug: row['slug'] as String,
          nameEn:
              (row['name_en'] as String?) ?? (json['name_en'] as String?) ?? '',
          nameRu:
              (row['name_ru'] as String?) ?? (json['name_ru'] as String?) ?? '',
          jsonData: json,
          lang: 'ru',
        );
      }
    } catch (_) {
      // Не мешаем экрану открыться, если фоновая очистка не удалась
    }
  }

  Future<void> _sanitizeReferenceImageCacheOnce() async {
    if (_referenceImageCacheSanitized) return;
    _referenceImageCacheSanitized = true;
    try {
      const categories = <String>[
        ReferenceConstants.categorySpells,
        ReferenceConstants.categoryMonsters,
        ReferenceConstants.categoryEquipment,
        ReferenceConstants.categoryFeats,
        ReferenceConstants.categoryConditions,
      ];

      for (final category in categories) {
        final rows = await _dbHelper.getCachedReferenceItems(
          type: category,
          lang: 'ru',
          limit: 2000,
        );
        for (final row in rows) {
          final rawJson = row['json'];
          if (rawJson is! Map<String, dynamic>) continue;
          final json = Map<String, dynamic>.from(rawJson);
          var changed = false;

          if (json.remove('img_main') != null) changed = true;
          if (json.remove('image_url') != null) changed = true;
          if (json.remove('imageUrl') != null) changed = true;

          final data = json['data'];
          if (data is Map<String, dynamic>) {
            final copy = Map<String, dynamic>.from(data);
            var dataChanged = false;
            if (copy.remove('imageUrl') != null) dataChanged = true;
            if (copy.remove('img_main') != null) dataChanged = true;
            if (copy.remove('image_url') != null) dataChanged = true;
            if (copy.remove('image') != null) dataChanged = true;
            if (copy.remove('thumbnail') != null) dataChanged = true;
            if (copy.remove('portrait') != null) dataChanged = true;
            if (copy.remove('tokenImage') != null) dataChanged = true;
            if (copy.remove('token_image') != null) dataChanged = true;
            if (dataChanged) {
              json['data'] = copy;
              changed = true;
            }
          }

          if (!changed) continue;

          await _dbHelper.cacheReferenceItem(
            type: category,
            slug: row['slug'] as String,
            nameEn: (row['name_en'] as String?) ??
                (json['name_en'] as String?) ??
                '',
            nameRu: (row['name_ru'] as String?) ??
                (json['name_ru'] as String?) ??
                '',
            jsonData: json,
            lang: 'ru',
          );
        }
      }
    } catch (_) {
      // Очистка не должна блокировать загрузку справочника
    }
  }

  /// Переводит поля заклинания
  Future<void> _translateSpellFields(
    ReferenceItem item,
    Map<String, dynamic> json,
  ) async {
    final data = item.data;

    if (data['school'] != null) {
      final schoolRu = await _translateOrOriginal(data['school'].toString());
      json['school'] = data['school'];
      json['school_ru'] = schoolRu;
    }

    if (data['castingTime'] != null) {
      final castingTimeRu =
          await _translateOrOriginal(data['castingTime'].toString());
      json['casting_time'] = data['castingTime'];
      json['casting_time_ru'] = castingTimeRu;
    }

    if (data['range'] != null) {
      final rangeRu = await _translateOrOriginal(data['range'].toString());
      json['range'] = data['range'];
      json['range_ru'] = rangeRu;
    }

    if (data['components'] != null) {
      final componentsRu =
          await _translateOrOriginal(data['components'].toString());
      json['components'] = data['components'];
      json['components_ru'] = componentsRu;
    }

    if (data['material'] != null) {
      final materialRu =
          await _translateOrOriginal(data['material'].toString());
      json['material'] = data['material'];
      json['material_ru'] = materialRu;
    }

    if (data['duration'] != null) {
      final durationRu =
          await _translateOrOriginal(data['duration'].toString());
      json['duration'] = data['duration'];
      json['duration_ru'] = durationRu;
    }

    if (data['concentration'] != null) {
      final concentrationRu =
          await _translateOrOriginal(data['concentration'].toString());
      json['concentration'] = data['concentration'];
      json['concentration_ru'] = concentrationRu;
    }

    if (data['higherLevel'] != null) {
      final higherLevelRu =
          await _translateOrOriginal(data['higherLevel'].toString());
      json['higher_level'] = data['higherLevel'];
      json['higher_level_ru'] = higherLevelRu;
    }

    if (data['dndClass'] != null) {
      final dndClassRu =
          await _translateOrOriginal(data['dndClass'].toString());
      json['dnd_class'] = data['dndClass'];
      json['dnd_class_ru'] = dndClassRu;
    }

    json['level'] = data['level'];
    json['ritual'] = data['ritual'];
  }

  /// Переводит поля монстра
  Future<void> _translateMonsterFields(
    ReferenceItem item,
    Map<String, dynamic> json,
  ) async {
    final data = item.data;

    if (data['size'] != null) {
      final sizeRu = await _translateOrOriginal(data['size'].toString());
      json['size'] = data['size'];
      json['size_ru'] = sizeRu;
    }

    if (data['type'] != null) {
      final typeRu = await _translateOrOriginal(data['type'].toString());
      json['type'] = data['type'];
      json['type_ru'] = typeRu;
    }

    if (data['alignment'] != null) {
      final alignmentRu =
          await _translateOrOriginal(data['alignment'].toString());
      json['alignment'] = data['alignment'];
      json['alignment_ru'] = alignmentRu;
    }

    if (data['senses'] != null) {
      json['senses'] = data['senses'];
      json['senses_ru'] = await _translateOrOriginal(data['senses'].toString());
    }
    if (data['languages'] != null) {
      json['languages'] = data['languages'];
      json['languages_ru'] =
          await _translateOrOriginal(data['languages'].toString());
    }
    if (data['damageVulnerabilities'] != null) {
      json['damage_vulnerabilities'] = data['damageVulnerabilities'];
      json['damage_vulnerabilities_ru'] = await _translateOrOriginal(
        data['damageVulnerabilities'].toString(),
      );
    }
    if (data['damageResistances'] != null) {
      json['damage_resistances'] = data['damageResistances'];
      json['damage_resistances_ru'] = await _translateOrOriginal(
        data['damageResistances'].toString(),
      );
    }
    if (data['damageImmunities'] != null) {
      json['damage_immunities'] = data['damageImmunities'];
      json['damage_immunities_ru'] = await _translateOrOriginal(
        data['damageImmunities'].toString(),
      );
    }
    if (data['conditionImmunities'] != null) {
      json['condition_immunities'] = data['conditionImmunities'];
      json['condition_immunities_ru'] = await _translateOrOriginal(
        data['conditionImmunities'].toString(),
      );
    }
    if (data['skills'] != null) {
      json['skills'] = data['skills'];
      json['skills_ru'] = await _translateOrOriginal(data['skills'].toString());
    }
    if (data['savingThrows'] != null) {
      json['saving_throws'] = data['savingThrows'];
      json['saving_throws_ru'] =
          await _translateOrOriginal(data['savingThrows'].toString());
    }
    if (data['perception'] != null) {
      json['perception'] = data['perception'];
      json['perception_ru'] =
          await _translateOrOriginal(data['perception'].toString());
    }
    if (data['legendaryDesc'] != null) {
      json['legendary_desc'] = data['legendaryDesc'];
      json['legendary_desc_ru'] =
          await _translateOrOriginal(data['legendaryDesc'].toString());
    }
    if (data['spellList'] != null) {
      json['spell_list'] = data['spellList'];
      json['spell_list_ru'] =
          await _translateOrOriginal(data['spellList'].toString());
    }
    if (data['environments'] is List) {
      final environments = (data['environments'] as List)
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList(growable: false);
      if (environments.isNotEmpty) {
        json['environments'] = environments;
        final translated = <String>[];
        for (final entry in environments) {
          translated.add(await _translateOrOriginal(entry));
        }
        json['environments_ru'] = translated;
      }
    }

    Future<List<String>> translateList(dynamic source) async {
      if (source is! List) return const [];
      final out = <String>[];
      for (final item in source) {
        final text = _formatRichListEntry(item);
        if (text.isEmpty) continue;
        out.add(await _translateOrOriginal(text));
      }
      return out;
    }

    if (data['actions'] != null) {
      json['actions'] = await translateList(data['actions']);
    }
    if (data['bonusActions'] != null) {
      json['bonus_actions'] = await translateList(data['bonusActions']);
    }
    if (data['reactions'] != null) {
      json['reactions'] = await translateList(data['reactions']);
    }
    if (data['specialAbilities'] != null) {
      json['special_abilities'] = await translateList(data['specialAbilities']);
    }
    if (data['legendaryActions'] != null) {
      json['legendary_actions'] = await translateList(data['legendaryActions']);
    }

    json['armor_class'] = data['armorClass'];
    json['hit_points'] = data['hitPoints'];
    json['hit_dice'] = data['hitDice'];
    json['challenge_rating'] = data['challengeRating'];
    json['speed'] = data['speed'];
    json['strength'] = data['strength'];
    json['dexterity'] = data['dexterity'];
    json['constitution'] = data['constitution'];
    json['intelligence'] = data['intelligence'];
    json['wisdom'] = data['wisdom'];
    json['charisma'] = data['charisma'];
  }

  /// Переводит поля умения (feat)
  Future<void> _translateFeatFields(
    ReferenceItem item,
    Map<String, dynamic> json,
  ) async {
    final data = item.data;
    final translatedData = Map<String, dynamic>.from(data);

    final prerequisite = data['prerequisite'];
    if (prerequisite != null && prerequisite.toString().trim().isNotEmpty) {
      final prerequisiteRu =
          await _translateOrOriginal(prerequisite.toString());
      translatedData['prerequisite_en'] = prerequisite.toString();
      translatedData['prerequisite'] = prerequisiteRu;
    }

    final effects = data['effectsDesc'];
    if (effects is List) {
      final translatedEffects = <String>[];
      for (final effect in effects) {
        final text = effect.toString().trim();
        if (text.isEmpty) continue;
        translatedEffects.add(await _translateOrOriginal(text));
      }
      translatedData['effectsDesc_en'] =
          effects.map((e) => e.toString()).toList(growable: false);
      translatedData['effectsDesc'] = translatedEffects;
    }

    json['data'] = translatedData;
  }

  /// Переводит поля состояния (condition)
  Future<void> _translateConditionFields(
    ReferenceItem item,
    Map<String, dynamic> json,
  ) async {
    final data = item.data;
    final effects = data['effects'];
    if (effects is List) {
      final translatedEffects = <String>[];
      for (final effect in effects) {
        final text = effect.toString().trim();
        if (text.isEmpty) continue;
        translatedEffects.add(await _translateOrOriginal(text));
      }
      json['effects'] = translatedEffects;
      json['data'] = {
        ...((json['data'] as Map<String, dynamic>?) ?? const {}),
        'effects': translatedEffects,
      };
      if (translatedEffects.isNotEmpty) {
        json['description_ru'] = translatedEffects.join('\n');
        json['desc_ru'] = translatedEffects.join('\n');
      }
    }
  }

  /// Переводит поля снаряжения (equipment)
  Future<void> _translateEquipmentFields(
    ReferenceItem item,
    Map<String, dynamic> json,
  ) async {
    final data = Map<String, dynamic>.from(item.data);
    final translatedData = Map<String, dynamic>.from(data);

    Future<void> translateField(String key) async {
      final value = data[key];
      if (value == null) return;
      final text = value.toString().trim();
      if (text.isEmpty) return;
      translatedData['${key}_en'] = text;
      translatedData[key] = await _translateOrOriginal(text);
    }

    await translateField('type');
    await translateField('damageType');
    await translateField('acString');
    await translateField('strengthRequirement');

    final properties = data['properties'];
    if (properties is List) {
      final translatedProperties = <String>[];
      for (final property in properties) {
        final text = property.toString().trim();
        if (text.isEmpty) continue;
        translatedProperties.add(await _translateOrOriginal(text));
      }
      translatedData['properties_en'] =
          properties.map((e) => e.toString()).toList(growable: false);
      translatedData['properties'] = translatedProperties;
    }

    json['data'] = translatedData;
  }
}
