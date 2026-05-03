/// Модель сессии
class Session {
  final int id;
  final String name;
  final String? description;
  final int masterId;
  final String? masterName;
  final String? masterAvatarUrl;
  final String? masterFirebaseUid;
  final String? inviteCode;
  final bool allowJoinByCode;
  final bool isActive;
  final DateTime createdAt;
  final int? participantsCount;
  /// Число участников с ролью player, для отображения N/max
  final int? playerCount;
  final String? inviteStatus;
  final int maxPlayers;

  const Session({
    required this.id,
    required this.name,
    this.description,
    required this.masterId,
    this.masterName,
    this.masterAvatarUrl,
    this.masterFirebaseUid,
    this.inviteCode,
    required this.allowJoinByCode,
    required this.isActive,
    required this.createdAt,
    this.participantsCount,
    this.playerCount,
    this.inviteStatus,
    this.maxPlayers = 5,
  });

  /// Преобразует Map в модель сессии
  factory Session.fromMap(Map<String, dynamic> map) {
    return Session(
      id: (map['id'] as num).toInt(),
      name: (map['name'] ?? '').toString(),
      description: map['description'] as String?,
      masterId: (map['master_id'] as num).toInt(),
      masterName: map['master_name'] as String?,
      masterAvatarUrl: map['master_avatar_url'] as String?,
      masterFirebaseUid: map['master_firebase_uid'] as String?,
      inviteCode: map['invite_code'] as String?,
      allowJoinByCode: (map['allow_join_by_code'] ?? 0) == 1,
      isActive: map['is_active'] != null
          ? ((map['is_active'] as num) == 1 || map['is_active'] == true)
          : false,
      createdAt: map['created_at'] is DateTime
          ? map['created_at'] as DateTime
          : DateTime.parse(map['created_at'].toString()),
      participantsCount: map['participants_count'] != null
          ? (map['participants_count'] as num).toInt()
          : null,
      playerCount: map['player_count'] != null
          ? (map['player_count'] as num).toInt()
          : null,
      inviteStatus: map['invite_status'] as String?,
      maxPlayers: (map['max_players'] as num?)?.toInt() ?? 5,
    );
  }

  /// Преобразует модель сессии в Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      if (description != null) 'description': description,
      'master_id': masterId,
      if (masterName != null) 'master_name': masterName,
      if (masterAvatarUrl != null) 'master_avatar_url': masterAvatarUrl,
      if (masterFirebaseUid != null) 'master_firebase_uid': masterFirebaseUid,
      if (inviteCode != null) 'invite_code': inviteCode,
      'allow_join_by_code': allowJoinByCode ? 1 : 0,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      if (participantsCount != null) 'participants_count': participantsCount,
      if (playerCount != null) 'player_count': playerCount,
      if (inviteStatus != null) 'invite_status': inviteStatus,
      'max_players': maxPlayers,
    };
  }

  /// Копирует модель сессии с новыми значениями
  Session copyWith({
    int? id,
    String? name,
    String? description,
    int? masterId,
    String? masterName,
    String? masterAvatarUrl,
    String? masterFirebaseUid,
    String? inviteCode,
    bool? allowJoinByCode,
    bool? isActive,
    DateTime? createdAt,
    int? participantsCount,
    int? playerCount,
    String? inviteStatus,
    int? maxPlayers,
  }) {
    return Session(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      masterId: masterId ?? this.masterId,
      masterName: masterName ?? this.masterName,
      masterAvatarUrl: masterAvatarUrl ?? this.masterAvatarUrl,
      masterFirebaseUid: masterFirebaseUid ?? this.masterFirebaseUid,
      inviteCode: inviteCode ?? this.inviteCode,
      allowJoinByCode: allowJoinByCode ?? this.allowJoinByCode,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      participantsCount: participantsCount ?? this.participantsCount,
      playerCount: playerCount ?? this.playerCount,
      inviteStatus: inviteStatus ?? this.inviteStatus,
      maxPlayers: maxPlayers ?? this.maxPlayers,
    );
  }
}
