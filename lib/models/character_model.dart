import 'dart:convert';

class Character {
  final int? id;

  // Основное
  final String name;
  final int level; // 1..20
  final int experience;
  final String race;
  final String characterClass;
  final String background;
  final String alignment;

  // Характеристики (ключи: str,dex,con,int,wis,cha)
  final Map<String, int> abilityScores; // 1..20
  final bool inspiration;

  // Бой/передвижение
  final int maxHp;
  final int currentHp;
  final int armorClass;
  final int speed;

  // Владения
  final Map<String, bool>
      savingThrows; // keys: str,dex,con,int,wis,cha -> proficient?
  final Map<String, bool> skills;
  final Map<String, bool> expertiseSkills;

  // Death saves / Hit dice
  final int deathSaveSuccess; // 0..3
  final int deathSaveFail; // 0..3
  final String hitDiceType; // d6/d8/d10/d12
  final int hitDiceUsed; // 0..level

  // Conditions
  final List<String> conditions;

  final List<Map<String, dynamic>> attacks;

  // Inventory + money
  final List<String> equipment;
  final Map<String, int> currency;

  // Spells
  final List<Map<String, dynamic>> knownSpells;
  final Map<String, Map<String, int>> spellSlots;
  final String? spellcastingAbility;

  final DateTime createdAt;
  final DateTime updatedAt;

  int get proficiencyBonus => 2 + (level - 1) ~/ 4;

  Character({
    this.id,
    required this.name,
    this.level = 1,
    this.experience = 0,
    required this.race,
    required this.characterClass,
    required this.background,
    required this.alignment,
    required this.abilityScores,
    this.inspiration = false,
    this.maxHp = 10,
    int? currentHp,
    this.armorClass = 10,
    this.speed = 30,
    Map<String, bool>? savingThrows,
    Map<String, bool>? skills,
    Map<String, bool>? expertiseSkills,
    this.deathSaveSuccess = 0,
    this.deathSaveFail = 0,
    this.hitDiceType = 'd8',
    this.hitDiceUsed = 0,
    List<String>? conditions,
    List<Map<String, dynamic>>? attacks,
    List<String>? equipment,
    Map<String, int>? currency,
    List<Map<String, dynamic>>? knownSpells,
    Map<String, Map<String, int>>? spellSlots,
    this.spellcastingAbility,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : currentHp = (currentHp ?? maxHp).clamp(0, maxHp),
        savingThrows = savingThrows ?? {},
        skills = skills ?? {},
        expertiseSkills = expertiseSkills ?? {},
        conditions = conditions ?? const [],
        attacks = attacks ?? const [],
        equipment = equipment ?? const [],
        currency = currency ??
            const {
              'cp': 0,
              'sp': 0,
              'ep': 0,
              'gp': 0,
              'pp': 0,
            },
        knownSpells = knownSpells ?? const [],
        spellSlots = spellSlots ?? const {},
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  factory Character.fromMap(Map<String, dynamic> map) {
    Map<String, int> _decodeMapInt(String? raw, Map<String, int> fallback) {
      try {
        if (raw == null) return fallback;
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          return decoded
              .map((k, v) => MapEntry(k.toString(), (v as num).toInt()));
        }
      } catch (_) {}
      return fallback;
    }

    Map<String, bool> _decodeMapBool(String? raw) {
      try {
        if (raw == null) return {};
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          return decoded.map((k, v) => MapEntry(k.toString(), v == true));
        }
      } catch (_) {}
      return {};
    }

    List<String> _decodeListString(String? raw) {
      try {
        if (raw == null) return [];
        final decoded = jsonDecode(raw);
        if (decoded is List) return decoded.map((e) => e.toString()).toList();
      } catch (_) {}
      return [];
    }

    List<Map<String, dynamic>> _decodeListMap(String? raw) {
      try {
        if (raw == null) return [];
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          return decoded
              .whereType<Map>()
              .map((m) => m.map((k, v) => MapEntry(k.toString(), v)))
              .toList();
        }
      } catch (_) {}
      return [];
    }

    Map<String, Map<String, int>> _decodeSpellSlots(String? raw) {
      try {
        if (raw == null) return {};
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          final out = <String, Map<String, int>>{};
          decoded.forEach((k, v) {
            if (v is Map) {
              out[k.toString()] = {
                'max': ((v['max'] ?? 0) as num).toInt(),
                'used': ((v['used'] ?? 0) as num).toInt(),
              };
            }
          });
          return out;
        }
      } catch (_) {}
      return {};
    }

    final abilityFallback = {
      'str': 10,
      'dex': 10,
      'con': 10,
      'int': 10,
      'wis': 10,
      'cha': 10,
    };

    final currencyFallback = {'cp': 0, 'sp': 0, 'ep': 0, 'gp': 0, 'pp': 0};

    return Character(
      id: map['id'] as int?,
      name: (map['name'] as String?) ?? '',
      level: (map['level'] as int?) ?? 1,
      experience: (map['experience'] as int?) ?? 0,
      race: (map['race'] as String?) ?? 'Человек',
      characterClass: (map['characterClass'] as String?) ?? 'Воин',
      background: (map['background'] as String?) ?? '—',
      alignment: (map['alignment'] as String?) ?? '—',
      abilityScores:
          _decodeMapInt(map['abilityScores'] as String?, abilityFallback),
      inspiration: (map['inspiration'] ?? 0) == 1,
      maxHp: (map['maxHp'] as int?) ?? 10,
      currentHp: map['currentHp'] as int?,
      armorClass: (map['armorClass'] as int?) ?? 10,
      speed: (map['speed'] as int?) ?? 30,
      savingThrows: _decodeMapBool(map['savingThrows'] as String?),
      skills: _decodeMapBool(map['skills'] as String?),
      expertiseSkills: _decodeMapBool(map['expertiseSkills'] as String?),
      deathSaveSuccess: (map['deathSaveSuccess'] as int?) ?? 0,
      deathSaveFail: (map['deathSaveFail'] as int?) ?? 0,
      hitDiceType: (map['hitDiceType'] as String?) ?? 'd8',
      hitDiceUsed: (map['hitDiceUsed'] as int?) ?? 0,
      conditions: _decodeListString(map['conditions'] as String?),
      attacks: _decodeListMap(map['attacks'] as String?),
      equipment: _decodeListString(map['equipment'] as String?),
      currency: _decodeMapInt(map['currency'] as String?, currencyFallback),
      knownSpells: _decodeListMap(map['knownSpells'] as String?),
      spellSlots: _decodeSpellSlots(map['spellSlots'] as String?),
      spellcastingAbility: map['spellcastingAbility'] as String?,
      createdAt:
          DateTime.fromMillisecondsSinceEpoch((map['createdAt'] as int?) ?? 0),
      updatedAt:
          DateTime.fromMillisecondsSinceEpoch((map['updatedAt'] as int?) ?? 0),
    );
  }

  Map<String, dynamic> toMap() {
    Map<String, int> _clampCurrency(Map<String, int> m) {
      final keys = ['cp', 'sp', 'ep', 'gp', 'pp'];
      final out = <String, int>{};
      for (final k in keys) {
        out[k] = (m[k] ?? 0).clamp(0, 999999);
      }
      return out;
    }

    int _clampLevel(int v) => v.clamp(1, 20);
    int _clampAbility(int v) => v.clamp(1, 20);

    final fixedScores = <String, int>{};
    for (final k in ['str', 'dex', 'con', 'int', 'wis', 'cha']) {
      fixedScores[k] = _clampAbility(abilityScores[k] ?? 10);
    }

    return {
      'id': id,
      'name': name,
      'level': _clampLevel(level),
      'experience': experience.clamp(0, 999999),
      'race': race,
      'characterClass': characterClass,
      'background': background,
      'alignment': alignment,
      'abilityScores': jsonEncode(fixedScores),
      'inspiration': inspiration ? 1 : 0,
      'maxHp': maxHp.clamp(1, 999),
      'currentHp': currentHp.clamp(0, maxHp.clamp(1, 999)),
      'armorClass': armorClass.clamp(1, 50),
      'speed': speed.clamp(0, 200),
      'savingThrows': jsonEncode(savingThrows),
      'skills': jsonEncode(skills),
      'expertiseSkills': jsonEncode(expertiseSkills),
      'deathSaveSuccess': deathSaveSuccess.clamp(0, 3),
      'deathSaveFail': deathSaveFail.clamp(0, 3),
      'hitDiceType': hitDiceType,
      'hitDiceUsed': hitDiceUsed.clamp(0, _clampLevel(level)),
      'conditions': jsonEncode(conditions),
      'attacks': jsonEncode(attacks),
      'equipment': jsonEncode(equipment),
      'currency': jsonEncode(_clampCurrency(currency)),
      'knownSpells': jsonEncode(knownSpells),
      'spellSlots': jsonEncode(spellSlots),
      'spellcastingAbility': spellcastingAbility,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
    };
  }

  Character copyWith({
    int? id,
    String? name,
    int? level,
    int? experience,
    String? race,
    String? characterClass,
    String? background,
    String? alignment,
    Map<String, int>? abilityScores,
    bool? inspiration,
    int? maxHp,
    int? currentHp,
    int? armorClass,
    int? speed,
    Map<String, bool>? savingThrows,
    Map<String, bool>? skills,
    Map<String, bool>? expertiseSkills,
    int? deathSaveSuccess,
    int? deathSaveFail,
    String? hitDiceType,
    int? hitDiceUsed,
    List<String>? conditions,
    List<Map<String, dynamic>>? attacks,
    List<String>? equipment,
    Map<String, int>? currency,
    List<Map<String, dynamic>>? knownSpells,
    Map<String, Map<String, int>>? spellSlots,
    String? spellcastingAbility,
  }) {
    return Character(
      id: id ?? this.id,
      name: name ?? this.name,
      level: level ?? this.level,
      experience: experience ?? this.experience,
      race: race ?? this.race,
      characterClass: characterClass ?? this.characterClass,
      background: background ?? this.background,
      alignment: alignment ?? this.alignment,
      abilityScores: abilityScores ?? this.abilityScores,
      inspiration: inspiration ?? this.inspiration,
      maxHp: maxHp ?? this.maxHp,
      currentHp: currentHp ?? this.currentHp,
      armorClass: armorClass ?? this.armorClass,
      speed: speed ?? this.speed,
      savingThrows: savingThrows ?? this.savingThrows,
      skills: skills ?? this.skills,
      expertiseSkills: expertiseSkills ?? this.expertiseSkills,
      deathSaveSuccess: deathSaveSuccess ?? this.deathSaveSuccess,
      deathSaveFail: deathSaveFail ?? this.deathSaveFail,
      hitDiceType: hitDiceType ?? this.hitDiceType,
      hitDiceUsed: hitDiceUsed ?? this.hitDiceUsed,
      conditions: conditions ?? this.conditions,
      attacks: attacks ?? this.attacks,
      equipment: equipment ?? this.equipment,
      currency: currency ?? this.currency,
      knownSpells: knownSpells ?? this.knownSpells,
      spellSlots: spellSlots ?? this.spellSlots,
      spellcastingAbility: spellcastingAbility ?? this.spellcastingAbility,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
