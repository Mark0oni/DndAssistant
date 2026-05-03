import 'dart:convert';
import 'package:http/http.dart' as http;
import '../domain/models/reference/api_response_model.dart';
import '../domain/models/reference/reference_item_model.dart';
import '../domain/models/reference/spell_model.dart';
import '../domain/models/reference/monster_model.dart';
import '../data/api/api_exceptions.dart';

/// Сервис для работы с Open5e API
class Open5eService {
  static const String _baseUrl = 'https://api.open5e.com/v1';
  static const int _defaultLimit = 50;

  /// Open5e иногда отвечает 403 без корректного User-Agent
  static const Map<String, String> _headers = {
    'User-Agent': 'DndAssistant/1.0 (Flutter; +https://open5e.com)',
  };

  /// Выполняет запрос к API и возвращает один объект (без пагинации)
  Future<Map<String, dynamic>> _makeItemRequest(String endpoint) async {
    final uri = Uri.parse('$_baseUrl$endpoint');
    final response = await http.get(uri, headers: _headers);

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    if (response.statusCode == 404) {
      throw NetworkException('Not found: $endpoint', statusCode: 404);
    }
    throw NetworkException(
      'Failed to load item: ${response.statusCode}',
      statusCode: response.statusCode,
    );
  }

  /// Выполняет запрос к API и возвращает ответ с пагинацией
  Future<Open5eApiResponse> _makeRequest(
    String endpoint,
    Map<String, dynamic>? queryParams,
    ReferenceItem Function(Map<String, dynamic>) itemConverter,
  ) async {
    final uri = Uri.parse('$_baseUrl$endpoint').replace(
      queryParameters: {
        ...?queryParams,
        'limit': _defaultLimit.toString(),
      },
    );

    final response = await http.get(uri, headers: _headers);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return Open5eApiResponse.fromJson(data, itemConverter);
    } else {
      throw NetworkException(
        'Failed to load data: ${response.statusCode}',
        statusCode: response.statusCode,
      );
    }
  }

  /// Загружает следующую страницу по URL
  Future<Open5eApiResponse> loadPage(
    String url,
    ReferenceItem Function(Map<String, dynamic>) itemConverter,
  ) async {
    final response = await http.get(Uri.parse(url), headers: _headers);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return Open5eApiResponse.fromJson(data, itemConverter);
    } else {
      throw NetworkException(
        'Failed to load page: ${response.statusCode}',
        statusCode: response.statusCode,
      );
    }
  }

  Future<Open5eApiResponse> getSpells({
    String? search,
    int? level,
    String? school,
    String? dndClass,
    String? url,
  }) async {
    final queryParams = <String, dynamic>{};
    if (search != null && search.isNotEmpty) queryParams['search'] = search;
    if (level != null) queryParams['level_int'] = level.toString();
    if (school != null && school.isNotEmpty) queryParams['school'] = school;
    if (dndClass != null && dndClass.isNotEmpty) {
      queryParams['dnd_class__slug'] = dndClass.toLowerCase();
    }

    if (url != null) {
      return loadPage(url, _spellToReferenceItem);
    }

    return _makeRequest('/spells/', queryParams.isEmpty ? null : queryParams,
        _spellToReferenceItem);
  }

  Future<ReferenceItem?> getSpellBySlug(String slug) async {
    try {
      final json = await _makeItemRequest('/spells/$slug/');
      return _spellToReferenceItem(json);
    } on NetworkException catch (e) {
      if (e.statusCode == 404) return null;
      rethrow;
    }
  }

  ReferenceItem _spellToReferenceItem(Map<String, dynamic> json) {
    final spell = Spell.fromJson(json);
    int? level;
    try {
      if (spell.level.isNotEmpty) {
        level = int.tryParse(spell.level.replaceAll(RegExp(r'[^0-9]'), ''));
      }
    } catch (_) {
      level = null;
    }

    return ReferenceItem(
      id: spell.slug,
      name: spell.name,
      description: spell.desc,
      data: {
        'level': level,
        'school': spell.school,
        'castingTime': spell.castingTime,
        'range': spell.range,
        'components': spell.components,
        'material': spell.material.isNotEmpty ? spell.material : null,
        'duration': spell.duration,
        'concentration': spell.concentration,
        'ritual': spell.ritual,
        'higherLevel': spell.higherLevel.isNotEmpty ? spell.higherLevel : null,
        'dndClass': spell.dndClass,
      },
    );
  }

  // === МОНСТРЫ ===

  Future<Open5eApiResponse> getMonsters({
    String? search,
    String? challengeRating,
    String? type,
    String? size,
    String? url,
  }) async {
    final queryParams = <String, dynamic>{};
    if (search != null && search.isNotEmpty) queryParams['search'] = search;
    if (challengeRating != null && challengeRating.isNotEmpty) {
      queryParams['challenge_rating'] = challengeRating;
    }
    if (type != null && type.isNotEmpty) queryParams['type'] = type;
    if (size != null && size.isNotEmpty) queryParams['size'] = size;

    if (url != null) {
      return loadPage(url, _monsterToReferenceItem);
    }

    return _makeRequest('/monsters/', queryParams.isEmpty ? null : queryParams,
        _monsterToReferenceItem);
  }

  Future<ReferenceItem?> getMonsterBySlug(String slug) async {
    try {
      final json = await _makeItemRequest('/monsters/$slug/');
      return _monsterToReferenceItem(json);
    } on NetworkException catch (e) {
      if (e.statusCode == 404) return null;
      rethrow;
    }
  }

  ReferenceItem _monsterToReferenceItem(Map<String, dynamic> json) {
    final monster = Monster.fromJson(json);
    final description = _monsterDescriptionFromJson(json, monster);
    return ReferenceItem(
      id: monster.slug,
      name: monster.name,
      description: description,
      data: {
        'slug': monster.slug,
        'size': monster.size,
        'type': monster.type,
        'subtype': _stringValue(json['subtype']),
        'group': _stringValue(json['group']),
        'alignment': monster.alignment,
        'armorClass': monster.armorClass,
        'armorDesc': _stringValue(json['armor_desc']),
        'hitPoints': monster.hitPoints,
        'hitDice': monster.hitDice,
        'challengeRating': monster.challengeRating,
        'speed': monster.speed,
        'senses': _stringValue(json['senses']),
        'languages': _stringValue(json['languages']),
        'damageVulnerabilities': _stringValue(json['damage_vulnerabilities']),
        'damageResistances': _stringValue(json['damage_resistances']),
        'damageImmunities': _stringValue(json['damage_immunities']),
        'conditionImmunities': _stringValue(json['condition_immunities']),
        'skills': _stringValue(json['skills']),
        'savingThrows': _stringValue(json['saving_throws']),
        'perception': _stringValue(json['perception']),
        'challengeXp': _stringValue(json['challenge_rating_xp']),
        'desc': _open5eDescToPlainText(json['desc']) ?? '',
        'legendaryDesc': _stringValue(json['legendary_desc']),
        'spellList': _stringValue(json['spell_list']),
        'environments': _stringListValue(json['environments']),
        'strength': monster.strength,
        'dexterity': monster.dexterity,
        'constitution': monster.constitution,
        'intelligence': monster.intelligence,
        'wisdom': monster.wisdom,
        'charisma': monster.charisma,
        'actions': _stringListValue(json['actions']),
        'bonusActions': _stringListValue(json['bonus_actions']),
        'reactions': _stringListValue(json['reactions']),
        'specialAbilities': _stringListValue(json['special_abilities']),
        'legendaryActions': _stringListValue(json['legendary_actions']),
        'documentTitle': _stringValue(json['document__title']),
        'documentUrl': _stringValue(json['document__url']),
      },
    );
  }

  String _monsterDescriptionFromJson(
    Map<String, dynamic> json,
    Monster monster,
  ) {
    final fromDesc = _open5eDescToPlainText(json['desc']);
    if (fromDesc != null && fromDesc.trim().isNotEmpty) return fromDesc;
    final specials = json['special_abilities'];
    if (specials is List && specials.isNotEmpty) {
      final first = specials.first;
      if (first is Map<String, dynamic>) {
        final t = _open5eDescToPlainText(first['desc']);
        if (t != null && t.trim().isNotEmpty) return t;
      }
    }
    return '${monster.size} ${monster.type}, ${monster.alignment}'.trim();
  }

  String _stringValue(dynamic raw) =>
      raw == null ? '' : raw.toString().trim();

  List<String> _stringListValue(dynamic raw) {
    if (raw is List) {
      return raw.map((e) => e.toString()).toList(growable: false);
    }
    return const [];
  }

  /// Тело описания секции правил (/sections/{slug}/)
  Future<String?> getSectionDescriptionBySlug(String slug) async {
    try {
      final json = await _makeItemRequest('/sections/$slug/');
      return _open5eDescToPlainText(json['desc']);
    } on NetworkException catch (e) {
      if (e.statusCode == 404) return null;
      rethrow;
    }
  }

  /// Описание класса (/classes/{slug}/)
  Future<String?> getClassDescriptionBySlug(String slug) async {
    try {
      final json = await _makeItemRequest('/classes/$slug/');
      return _open5eDescToPlainText(json['desc']);
    } on NetworkException catch (e) {
      if (e.statusCode == 404) return null;
      rethrow;
    }
  }

  /// Декодирует поле Open5e `desc` (строка или список абзацев)
  String? _open5eDescToPlainText(dynamic desc) {
    if (desc == null) return null;
    if (desc is String) {
      final t = desc.trim();
      return t.isEmpty ? null : desc;
    }
    if (desc is List && desc.isNotEmpty) {
      final joined =
          desc.map((e) => e.toString().trim()).where((s) => s.isNotEmpty).join('\n\n');
      return joined.isEmpty ? null : joined;
    }
    return null;
  }

  // === СНАРЯЖЕНИЕ ===

  Future<Open5eApiResponse> getEquipment({
    String? search,
    String? category,
    String? equipmentCategory,
    String? url,
  }) async {
    final queryParams = <String, dynamic>{};
    if (search != null && search.isNotEmpty) queryParams['search'] = search;

    Open5eApiResponse response;
    if (url != null) {
      response = await loadPage(url, _equipmentToReferenceItem);
    } else {
      response = await _makeRequest('/weapons/',
          queryParams.isEmpty ? null : queryParams, _equipmentToReferenceItem);
    }

    if (category != null && category.isNotEmpty) {
      final filteredResults = response.results
          .where((item) => item.data['type'] == category)
          .toList();
      return Open5eApiResponse(
        count: filteredResults.length,
        next: response.next,
        previous: response.previous,
        results: filteredResults,
      );
    }

    return response;
  }

  ReferenceItem _equipmentToReferenceItem(Map<String, dynamic> json) {
    String? cost = json['cost'] as String?;

    String? damage;
    if (json['damage_dice'] != null &&
        json['damage_dice'].toString().isNotEmpty) {
      final damageDice = json['damage_dice'].toString();
      final damageType = json['damage_type'];
      if (damageType != null && damageType.toString().isNotEmpty) {
        damage = '$damageDice $damageType';
      } else {
        damage = damageDice;
      }
    }

    String description = '';
    final properties = json['properties'] as List?;
    if (properties != null && properties.isNotEmpty) {
      description = properties.map((e) => e.toString()).join(', ');
    }

    return ReferenceItem(
      id: json['slug'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: description,
      data: {
        'type': json['category'] as String?,
        'cost': cost,
        'weight': json['weight']?.toString(),
        'damage': damage,
        'properties': properties?.map((e) => e.toString()).toList(),
      },
    );
  }

  // === УМЕНИЯ (FEATS) ===

  Future<Open5eApiResponse> getFeats({
    String? search,
    String? url,
  }) async {
    final queryParams = <String, dynamic>{};
    if (search != null && search.isNotEmpty) queryParams['search'] = search;

    if (url != null) {
      return loadPage(url, _featToReferenceItem);
    }

    return _makeRequest('/feats/', queryParams.isEmpty ? null : queryParams,
        _featToReferenceItem);
  }

  Future<ReferenceItem?> getFeatBySlug(String slug) async {
    try {
      final json = await _makeItemRequest('/feats/$slug/');
      return _featToReferenceItem(json);
    } on NetworkException catch (e) {
      if (e.statusCode == 404) return null;
      rethrow;
    }
  }

  ReferenceItem _featToReferenceItem(Map<String, dynamic> json) {
    String description = '';
    if (json['desc'] != null) {
      if (json['desc'] is List && (json['desc'] as List).isNotEmpty) {
        description =
            (json['desc'] as List).map((e) => e.toString()).join('\n');
      } else if (json['desc'] is String) {
        description = json['desc'] as String;
      }
    }

    return ReferenceItem(
      id: json['slug'] as String? ?? json['index'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: description,
      data: {
        'prerequisite': json['prerequisite'] as String?,
      },
    );
  }

  // === СОСТОЯНИЯ (CONDITIONS) ===

  Future<Open5eApiResponse> getConditions({
    String? search,
    String? url,
  }) async {
    final queryParams = <String, dynamic>{};
    if (search != null && search.isNotEmpty) queryParams['search'] = search;

    if (url != null) {
      return loadPage(url, _conditionToReferenceItem);
    }

    return _makeRequest('/conditions/',
        queryParams.isEmpty ? null : queryParams, _conditionToReferenceItem);
  }

  Future<ReferenceItem?> getConditionBySlug(String slug) async {
    try {
      final json = await _makeItemRequest('/conditions/$slug/');
      return _conditionToReferenceItem(json);
    } on NetworkException catch (e) {
      if (e.statusCode == 404) return null;
      rethrow;
    }
  }

  ReferenceItem _conditionToReferenceItem(Map<String, dynamic> json) {
    String description = '';
    if (json['desc'] != null) {
      if (json['desc'] is List && (json['desc'] as List).isNotEmpty) {
        description =
            (json['desc'] as List).map((e) => e.toString()).join('\n');
      } else if (json['desc'] is String) {
        description = json['desc'] as String;
      }
    }

    return ReferenceItem(
      id: json['slug'] as String? ?? json['index'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: description,
      data: {},
    );
  }
}
