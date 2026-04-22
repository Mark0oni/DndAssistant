import 'dart:convert';
import '../../../core/utils/json_decoder.dart';
import 'character_constants.dart';

class Character {
  final int? id;
  final int? userId; // ID пользователя, которому принадлежит персонаж

  // Основное
  final String name;
  final int level; // 1–20
  final int experience;
  final String race;
  final String characterClass;
  final String background;
  final String alignment;

  // Характеристики (ключи: str,dex,con,int,wis,cha)
  final Map<String, int> abilityScores; // значения 1–20
  final bool inspiration;

  // Бой/передвижение
  final int maxHp;
  final int currentHp;
  final int armorClass;
  final int speed;

  // Владения
  final Map<String, bool>
      savingThrows; // ключи str,dex,… — владение спасброском
  final Map<String, bool> skills;
  final Map<String, bool> expertiseSkills;

  // Спасброски от смерти / кости хитов
  final int deathSaveSuccess; // 0–3
  final int deathSaveFail; // 0–3
  final String hitDiceType; // d6/d8/d10/d12
  final int hitDiceUsed; // 0–уровень

  // Состояния
  final List<String> conditions;

  final List<Map<String, dynamic>> attacks;

  // Снаряжение и деньги
  final List<String> equipment;
  final Map<String, int> currency;

  // Заклинания
  final List<Map<String, dynamic>> knownSpells;
  final Map<String, Map<String, int>> spellSlots;
  final String? spellcastingAbility;

  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isFavorite;

  /// Портрет (data URL / base64 или `https?://…`); может отсутствовать.
  final String? portraitUrl;

  int get proficiencyBonus => 2 + (level - 1) ~/ 4;

  Character({
    this.id,
    this.userId,
    required this.name,
    this.level = CharacterConstants.defaultLevel,
    this.experience = CharacterConstants.defaultExperience,
    required this.race,
    required this.characterClass,
    required this.background,
    required this.alignment,
    required this.abilityScores,
    this.inspiration = CharacterConstants.defaultInspiration,
    this.maxHp = CharacterConstants.defaultMaxHp,
    int? currentHp,
    this.armorClass = CharacterConstants.defaultArmorClass,
    this.speed = CharacterConstants.defaultSpeed,
    Map<String, bool>? savingThrows,
    Map<String, bool>? skills,
    Map<String, bool>? expertiseSkills,
    this.deathSaveSuccess = CharacterConstants.defaultDeathSaveSuccess,
    this.deathSaveFail = CharacterConstants.defaultDeathSaveFail,
    this.hitDiceType = CharacterConstants.defaultHitDiceType,
    this.hitDiceUsed = CharacterConstants.defaultHitDiceUsed,
    List<String>? conditions,
    List<Map<String, dynamic>>? attacks,
    List<String>? equipment,
    Map<String, int>? currency,
    List<Map<String, dynamic>>? knownSpells,
    Map<String, Map<String, int>>? spellSlots,
    this.spellcastingAbility,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.isFavorite = false,
    this.portraitUrl,
  })  : currentHp = (currentHp ?? maxHp).clamp(0, maxHp),
        savingThrows = savingThrows ?? {},
        skills = skills ?? {},
        expertiseSkills = expertiseSkills ?? {},
        conditions = conditions ?? const [],
        attacks = attacks ?? const [],
        equipment = equipment ?? const [],
        currency = currency ?? CharacterConstants.defaultCurrency,
        knownSpells = knownSpells ?? const [],
        spellSlots = spellSlots ?? const {},
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  factory Character.fromMap(Map<String, dynamic> map) {
    return Character(
      id: map['id'] as int?,
      userId: map['userId'] is num
          ? (map['userId'] as num).toInt()
          : map['userId'] as int?,
      name: (map['name'] as String?) ?? '',
      level: (map['level'] as int?) ?? CharacterConstants.defaultLevel,
      experience:
          (map['experience'] as int?) ?? CharacterConstants.defaultExperience,
      race: (map['race'] as String?) ?? CharacterConstants.defaultRace,
      characterClass: (map['characterClass'] as String?) ??
          CharacterConstants.defaultCharacterClass,
      background: (map['background'] as String?) ??
          CharacterConstants.defaultBackground,
      alignment:
          (map['alignment'] as String?) ?? CharacterConstants.defaultAlignment,
      abilityScores: JsonDecoder.decodeMapInt(
        map['abilityScores'] as String?,
        CharacterConstants.defaultAbilityScores,
      ),
      inspiration: (map['inspiration'] ?? 0) == 1,
      maxHp: (map['maxHp'] as int?) ?? CharacterConstants.defaultMaxHp,
      currentHp: map['currentHp'] as int?,
      armorClass:
          (map['armorClass'] as int?) ?? CharacterConstants.defaultArmorClass,
      speed: (map['speed'] as int?) ?? CharacterConstants.defaultSpeed,
      savingThrows: JsonDecoder.decodeMapBool(map['savingThrows'] as String?),
      skills: JsonDecoder.decodeMapBool(map['skills'] as String?),
      expertiseSkills:
          JsonDecoder.decodeMapBool(map['expertiseSkills'] as String?),
      deathSaveSuccess: (map['deathSaveSuccess'] as int?) ??
          CharacterConstants.defaultDeathSaveSuccess,
      deathSaveFail: (map['deathSaveFail'] as int?) ??
          CharacterConstants.defaultDeathSaveFail,
      hitDiceType: (map['hitDiceType'] as String?) ??
          CharacterConstants.defaultHitDiceType,
      hitDiceUsed:
          (map['hitDiceUsed'] as int?) ?? CharacterConstants.defaultHitDiceUsed,
      conditions: JsonDecoder.decodeListString(map['conditions'] as String?),
      attacks: JsonDecoder.decodeListMap(map['attacks'] as String?),
      equipment: JsonDecoder.decodeListString(map['equipment'] as String?),
      currency: JsonDecoder.decodeMapInt(
        map['currency'] as String?,
        CharacterConstants.defaultCurrency,
      ),
      knownSpells: JsonDecoder.decodeListMap(map['knownSpells'] as String?),
      spellSlots: JsonDecoder.decodeSpellSlots(map['spellSlots'] as String?),
      spellcastingAbility: map['spellcastingAbility'] as String?,
      createdAt:
          DateTime.fromMillisecondsSinceEpoch((map['createdAt'] as int?) ?? 0),
      updatedAt:
          DateTime.fromMillisecondsSinceEpoch((map['updatedAt'] as int?) ?? 0),
      isFavorite: (map['isFavorite'] ?? 0) == 1,
      portraitUrl: _parseOptionalString(
        map['portraitUrl'] ?? map['portrait_url'] ?? map['avatar_url'],
      ),
    );
  }

  static String? _parseOptionalString(dynamic v) {
    if (v == null) return null;
    if (v is! String) return v.toString();
    final s = v.trim();
    return s.isEmpty ? null : s;
  }

  Map<String, dynamic> toMap() {
    Map<String, int> clampCurrency(Map<String, int> m) {
      final out = <String, int>{};
      for (final k in CharacterConstants.currencyKeys) {
        out[k] = (m[k] ?? 0).clamp(
          CharacterConstants.minCurrency,
          CharacterConstants.maxCurrency,
        );
      }
      return out;
    }

    int clampLevel(int v) => v.clamp(
          CharacterConstants.minLevel,
          CharacterConstants.maxLevel,
        );
    int clampAbility(int v) => v.clamp(
          CharacterConstants.minAbilityScore,
          CharacterConstants.maxAbilityScore,
        );

    final fixedScores = <String, int>{};
    for (final k in CharacterConstants.abilityScoreKeys) {
      fixedScores[k] = clampAbility(
        abilityScores[k] ?? CharacterConstants.defaultAbilityScores[k]!,
      );
    }

    final clampedLevel = clampLevel(level);
    final clampedMaxHp = maxHp.clamp(
      CharacterConstants.minHp,
      CharacterConstants.maxHp,
    );

    return {
      'id': id,
      'userId': userId,
      'name': name,
      'level': clampedLevel,
      'experience': experience.clamp(
        CharacterConstants.minExperience,
        CharacterConstants.maxExperience,
      ),
      'race': race,
      'characterClass': characterClass,
      'background': background,
      'alignment': alignment,
      'abilityScores': jsonEncode(fixedScores),
      'inspiration': inspiration ? 1 : 0,
      'maxHp': clampedMaxHp,
      'currentHp': currentHp.clamp(0, clampedMaxHp),
      'armorClass': armorClass.clamp(
        CharacterConstants.minArmorClass,
        CharacterConstants.maxArmorClass,
      ),
      'speed': speed.clamp(
        CharacterConstants.minSpeed,
        CharacterConstants.maxSpeed,
      ),
      'savingThrows': jsonEncode(savingThrows),
      'skills': jsonEncode(skills),
      'expertiseSkills': jsonEncode(expertiseSkills),
      'deathSaveSuccess': deathSaveSuccess.clamp(
        CharacterConstants.minDeathSaves,
        CharacterConstants.maxDeathSaves,
      ),
      'deathSaveFail': deathSaveFail.clamp(
        CharacterConstants.minDeathSaves,
        CharacterConstants.maxDeathSaves,
      ),
      'hitDiceType': hitDiceType,
      'hitDiceUsed': hitDiceUsed.clamp(0, clampedLevel),
      'conditions': jsonEncode(conditions),
      'attacks': jsonEncode(attacks),
      'equipment': jsonEncode(equipment),
      'currency': jsonEncode(clampCurrency(currency)),
      'knownSpells': jsonEncode(knownSpells),
      'spellSlots': jsonEncode(spellSlots),
      'spellcastingAbility': spellcastingAbility,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
      'isFavorite': isFavorite ? 1 : 0,
      'portraitUrl': portraitUrl,
    };
  }

  Character copyWith({
    int? id,
    int? userId,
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
    bool? isFavorite,
    String? portraitUrl,
  }) {
    return Character(
      id: id ?? this.id,
      userId: userId ?? this.userId,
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
      isFavorite: isFavorite ?? this.isFavorite,
      portraitUrl: portraitUrl ?? this.portraitUrl,
    );
  }
}
