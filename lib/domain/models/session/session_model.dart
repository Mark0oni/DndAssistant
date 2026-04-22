/// Модель сессии.
class Session {
  final int id;
  final String name;
  final String? description;
  final int masterId;
  final String? inviteCode;
  final bool allowJoinByCode;
  final bool isActive;
  final DateTime createdAt;
  final int? participantsCount;

  const Session({
    required this.id,
    required this.name,
    this.description,
    required this.masterId,
    this.inviteCode,
    required this.allowJoinByCode,
    required this.isActive,
    required this.createdAt,
    this.participantsCount,
  });

  /// Преобразует Map в модель сессии.
  factory Session.fromMap(Map<String, dynamic> map) {
    return Session(
      id: (map['id'] as num).toInt(),
      name: (map['name'] ?? '').toString(),
      description: map['description'] as String?,
      masterId: (map['master_id'] as num).toInt(),
      inviteCode: map['invite_code'] as String?,
      allowJoinByCode: (map['allow_join_by_code'] ?? 0) == 1,
      isActive: (map['is_active'] ?? 1) == 1,
      createdAt: map['created_at'] is DateTime
          ? map['created_at'] as DateTime
          : DateTime.parse(map['created_at'].toString()),
      participantsCount: map['participants_count'] != null
          ? (map['participants_count'] as num).toInt()
          : null,
    );
  }

  /// Преобразует модель сессии в Map.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      if (description != null) 'description': description,
      'master_id': masterId,
      if (inviteCode != null) 'invite_code': inviteCode,
      'allow_join_by_code': allowJoinByCode ? 1 : 0,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      if (participantsCount != null) 'participants_count': participantsCount,
    };
  }

  /// Копирует модель сессии с новыми значениями.
  Session copyWith({
    int? id,
    String? name,
    String? description,
    int? masterId,
    String? inviteCode,
    bool? allowJoinByCode,
    bool? isActive,
    DateTime? createdAt,
    int? participantsCount,
  }) {
    return Session(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      masterId: masterId ?? this.masterId,
      inviteCode: inviteCode ?? this.inviteCode,
      allowJoinByCode: allowJoinByCode ?? this.allowJoinByCode,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      participantsCount: participantsCount ?? this.participantsCount,
    );
  }
}
