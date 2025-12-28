import 'dart:io';
import '../../domain/models/reference/reference_category_model.dart';
import '../../domain/models/reference/reference_item_model.dart';
import '../../domain/models/reference/api_response_model.dart';
import '../../services/open5e_service.dart';
import '../../services/translate_service.dart';
import '../../core/constants/reference_constants.dart';
import '../../core/constants/reference_filters_mapping.dart';
import '../../core/constants/reference_category_data.dart';
import '../db/db_helper.dart';

/// Репозиторий для работы со справочником через Open5e API с кэшированием и переводом
class ReferenceRepository {
  final Open5eService _open5eService = Open5eService();
  final DBHelper _dbHelper = DBHelper.instance;

  bool _isRuQuery(String? query) {
    if (query == null || query.trim().isEmpty) return false;
    return RegExp(r'[А-Яа-яЁё]').hasMatch(query);
  }

  /// Проверяет доступность интернета
  Future<bool> _isOnline() async {
    try {
      await _open5eService.getSpells().timeout(
            const Duration(seconds: 3),
            onTimeout: () => throw Exception('Timeout'),
          );
      return true;
    } catch (e) {
      return false;
    }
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
    final isOnline = await _isOnline();

    if (_isRuQuery(search)) {
      return await _getCategoryItemsFromCache(
        categoryId: categoryId,
        search: search,
      );
    }

    if (!isOnline) {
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

        default:
          throw Exception('Неизвестная категория: $categoryId');
      }

      final enrichedResults = await Future.wait(
        response.results.map((item) => _enrichItemWithCache(item, categoryId)),
      );

      return Open5eApiResponse(
        count: response.count,
        next: response.next,
        previous: response.previous,
        results: enrichedResults,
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

  /// Загружает элементы из кэша
  Future<Open5eApiResponse> _getCategoryItemsFromCache({
    required String categoryId,
    String? search,
  }) async {
    final cachedItems = await _dbHelper.getCachedReferenceItems(
      type: categoryId,
      search: search,
      lang: 'ru',
      limit: 100,
    );

    final results = cachedItems.map((cached) {
      final json = cached['json'] as Map<String, dynamic>;
      return _cachedJsonToReferenceItem(json, categoryId);
    }).toList();

    return Open5eApiResponse(
      count: results.length,
      next: null,
      previous: null,
      results: results,
    );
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
    final nameRu = cached['name_ru'] as String?;

    final cachedData = _getDataFromCachedJson(cachedJson, categoryId);
    final mergedData = cachedData.isNotEmpty ? cachedData : item.data;
    return ReferenceItem(
      id: item.id,
      name: nameRu ?? item.name,
      description: _getDescriptionFromCachedJson(cachedJson, categoryId),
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
        final size =
            json['size_ru'] as String? ?? json['size'] as String? ?? '';
        final type =
            json['type_ru'] as String? ?? json['type'] as String? ?? '';
        final alignment = json['alignment_ru'] as String? ??
            json['alignment'] as String? ??
            '';
        return '$size $type, $alignment';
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
        };
      default:
        return json['data'] as Map<String, dynamic>? ?? {};
    }
  }

  /// Конвертирует кэшированный JSON в ReferenceItem
  ReferenceItem _cachedJsonToReferenceItem(
    Map<String, dynamic> json,
    String categoryId,
  ) {
    final nameRu = json['name_ru'] as String? ?? json['name'] as String? ?? '';
    final description = _getDescriptionFromCachedJson(json, categoryId);
    final data = _getDataFromCachedJson(json, categoryId);

    return ReferenceItem(
      id: json['slug'] as String? ?? '',
      name: nameRu,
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
    final cached = await _dbHelper.getCachedReferenceItem(
      type: categoryId,
      slug: itemId,
      lang: 'ru',
    );

    if (cached != null) {
      final cachedJson = cached['json'] as Map<String, dynamic>;
      final fromCache = _cachedJsonToReferenceItem(cachedJson, categoryId);

      final cachedData = cachedJson['data'];
      final hasData = cachedData is Map && cachedData.isNotEmpty;
      final shouldRepairMissingData =
          categoryId == ReferenceConstants.categoryEquipment &&
              (!hasData && fromCache.data.isEmpty);

      if (!shouldRepairMissingData) {
        return fromCache;
      }
      final response = await getCategoryItems(
        categoryId: categoryId,
        search: itemId,
      );
      ReferenceItem? enItem;
      try {
        enItem = response.results.firstWhere((i) => i.id == itemId);
      } catch (_) {
        enItem = null;
      }

      if (enItem == null) {
        return fromCache;
      }

      final repairedJson = <String, dynamic>{...cachedJson};
      repairedJson['data'] = enItem.data;

      await _dbHelper.cacheReferenceItem(
        type: categoryId,
        slug: itemId,
        nameEn: enItem.name,
        nameRu: (cached['name_ru'] as String?) ?? fromCache.name,
        jsonData: repairedJson,
      );

      return _cachedJsonToReferenceItem(repairedJson, categoryId);
    }

    final isOnline = await _isOnline();
    if (!isOnline) {
      return null;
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
        return _cachedJsonToReferenceItem(cachedJson, categoryId);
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
      final alreadyCached = await _dbHelper.hasCachedReferenceItem(
        type: categoryId,
        slug: item.id,
        lang: 'ru',
      );
      if (alreadyCached) {
        return;
      }

      final nameRu = await TranslateService.translate(item.name);

      final translatedJson = <String, dynamic>{
        'slug': item.id,
        'name': item.name,
        'name_ru': nameRu,
        'data': item.data,
      };

      if (item.description.isNotEmpty) {
        final descRu = await TranslateService.translate(item.description);
        if (categoryId == ReferenceConstants.categorySpells) {
          translatedJson['desc'] = item.description;
          translatedJson['desc_ru'] = descRu;
        } else {
          translatedJson['description'] = item.description;
          translatedJson['description_ru'] = descRu;
          translatedJson['desc'] = item.description;
          translatedJson['desc_ru'] = descRu;
        }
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

  /// Переводит поля заклинания
  Future<void> _translateSpellFields(
    ReferenceItem item,
    Map<String, dynamic> json,
  ) async {
    final data = item.data;

    if (data['school'] != null) {
      final schoolRu =
          await TranslateService.translate(data['school'].toString());
      json['school'] = data['school'];
      json['school_ru'] = schoolRu;
    }

    if (data['castingTime'] != null) {
      final castingTimeRu =
          await TranslateService.translate(data['castingTime'].toString());
      json['casting_time'] = data['castingTime'];
      json['casting_time_ru'] = castingTimeRu;
    }

    if (data['range'] != null) {
      final rangeRu =
          await TranslateService.translate(data['range'].toString());
      json['range'] = data['range'];
      json['range_ru'] = rangeRu;
    }

    if (data['components'] != null) {
      final componentsRu =
          await TranslateService.translate(data['components'].toString());
      json['components'] = data['components'];
      json['components_ru'] = componentsRu;
    }

    if (data['material'] != null) {
      final materialRu =
          await TranslateService.translate(data['material'].toString());
      json['material'] = data['material'];
      json['material_ru'] = materialRu;
    }

    if (data['duration'] != null) {
      final durationRu =
          await TranslateService.translate(data['duration'].toString());
      json['duration'] = data['duration'];
      json['duration_ru'] = durationRu;
    }

    if (data['concentration'] != null) {
      final concentrationRu =
          await TranslateService.translate(data['concentration'].toString());
      json['concentration'] = data['concentration'];
      json['concentration_ru'] = concentrationRu;
    }

    if (data['higherLevel'] != null) {
      final higherLevelRu =
          await TranslateService.translate(data['higherLevel'].toString());
      json['higher_level'] = data['higherLevel'];
      json['higher_level_ru'] = higherLevelRu;
    }

    if (data['dndClass'] != null) {
      final dndClassRu =
          await TranslateService.translate(data['dndClass'].toString());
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
      final sizeRu = await TranslateService.translate(data['size'].toString());
      json['size'] = data['size'];
      json['size_ru'] = sizeRu;
    }

    if (data['type'] != null) {
      final typeRu = await TranslateService.translate(data['type'].toString());
      json['type'] = data['type'];
      json['type_ru'] = typeRu;
    }

    if (data['alignment'] != null) {
      final alignmentRu =
          await TranslateService.translate(data['alignment'].toString());
      json['alignment'] = data['alignment'];
      json['alignment_ru'] = alignmentRu;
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
          await TranslateService.translate(prerequisite.toString());
      translatedData['prerequisite_en'] = prerequisite.toString();
      translatedData['prerequisite'] = prerequisiteRu;
    }

    json['data'] = translatedData;
  }
}
