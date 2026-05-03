/// Модель участника сессии
class SessionParticipant {
  final int id;
  final int sessionId;
  final int userId;
  final String username;
  final String? avatarUrl;
  final String role; // ожидается `player` (в БД могут остаться старые значения)
  final String? characterName;
  final int? characterId; // ID персонажа для игроков
  final int? characterLevel;
  final String? characterRace;
  final String? characterClass;
  final int? currentHp;
  final int? maxHp;
  final int? armorClass;
  final int initiative;
  final bool isActive; // Активен ли сейчас
  final bool isReady; // Готов ли участник (для лобби)
  final DateTime createdAt;

  /// DEX участника при наличии колонки (legacy API)
  final int? dexScore;

  /// Заметки мастера / доп. JSON (legacy)
  final String? notes;

  const SessionParticipant({
    required this.id,
    required this.sessionId,
    required this.userId,
    required this.username,
    this.avatarUrl,
    required this.role,
    this.characterName,
    this.characterId,
    this.characterLevel,
    this.characterRace,
    this.characterClass,
    this.currentHp,
    this.maxHp,
    this.armorClass,
    this.initiative = 0,
    this.isActive = false,
    this.isReady = false,
    required this.createdAt,
    this.dexScore,
    this.notes,
  });

  /// Преобразует Map в модель участника сессии
  factory SessionParticipant.fromMap(Map<String, dynamic> map) {
    return SessionParticipant(
      id: (map['id'] as num).toInt(),
      sessionId: (map['session_id'] as num).toInt(),
      userId: (map['user_id'] as num).toInt(),
      username: (map['username'] ?? '').toString(),
      avatarUrl: map['avatar_url'] as String?,
      role: (map['role'] ?? 'player').toString(),
      characterName: map['character_name'] as String?,
      characterId: map['character_id'] != null
          ? (map['character_id'] as num).toInt()
          : null,
      characterLevel: map['character_level'] != null
          ? (map['character_level'] as num).toInt()
          : null,
      characterRace: map['character_race']?.toString(),
      characterClass: map['character_class']?.toString(),
      currentHp:
          map['current_hp'] != null ? (map['current_hp'] as num).toInt() : null,
      maxHp: map['max_hp'] != null ? (map['max_hp'] as num).toInt() : null,
      armorClass: map['armor_class'] != null
          ? (map['armor_class'] as num).toInt()
          : null,
      initiative: map['initiative'] is num
          ? (map['initiative'] as num).toInt()
          : int.tryParse('${map['initiative'] ?? 0}') ?? 0,
      isActive: (map['is_active'] ?? 0) == 1,
      isReady: (map['is_ready'] ?? 0) == 1,
      dexScore: map['dex_score'] != null
          ? (map['dex_score'] as num).toInt()
          : null,
      notes: map['notes']?.toString(),
      createdAt: map['created_at'] is DateTime
          ? map['created_at'] as DateTime
          : DateTime.parse(map['created_at'].toString()),
    );
  }

  /// Преобразует модель участника сессии в Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'session_id': sessionId,
      'user_id': userId,
      'username': username,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      'role': role,
      if (characterName != null) 'character_name': characterName,
      if (characterId != null) 'character_id': characterId,
      if (characterLevel != null) 'character_level': characterLevel,
      if (characterRace != null) 'character_race': characterRace,
      if (characterClass != null) 'character_class': characterClass,
      if (currentHp != null) 'current_hp': currentHp,
      if (maxHp != null) 'max_hp': maxHp,
      if (armorClass != null) 'armor_class': armorClass,
      'initiative': initiative,
      'is_active': isActive ? 1 : 0,
      'is_ready': isReady ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      if (dexScore != null) 'dex_score': dexScore,
      if (notes != null) 'notes': notes,
    };
  }

  /// Копирует модель участника сессии с новыми значениями
  SessionParticipant copyWith({
    int? id,
    int? sessionId,
    int? userId,
    String? username,
    String? avatarUrl,
    String? role,
    String? characterName,
    int? characterId,
    int? characterLevel,
    String? characterRace,
    String? characterClass,
    int? currentHp,
    int? maxHp,
    int? armorClass,
    int? initiative,
    bool? isActive,
    bool? isReady,
    DateTime? createdAt,
    int? dexScore,
    String? notes,
  }) {
    return SessionParticipant(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      role: role ?? this.role,
      characterName: characterName ?? this.characterName,
      characterId: characterId ?? this.characterId,
      characterLevel: characterLevel ?? this.characterLevel,
      characterRace: characterRace ?? this.characterRace,
      characterClass: characterClass ?? this.characterClass,
      currentHp: currentHp ?? this.currentHp,
      maxHp: maxHp ?? this.maxHp,
      armorClass: armorClass ?? this.armorClass,
      initiative: initiative ?? this.initiative,
      isActive: isActive ?? this.isActive,
      isReady: isReady ?? this.isReady,
      createdAt: createdAt ?? this.createdAt,
      dexScore: dexScore ?? this.dexScore,
      notes: notes ?? this.notes,
    );
  }
}
