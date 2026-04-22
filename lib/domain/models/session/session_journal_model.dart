/// Модель записи журнала сессии.
class SessionJournal {
  final int id;
  final int sessionId;
  final int? userId;
  final String? username;
  final String title;
  final String description;
  final String? loot;
  final DateTime createdAt;

  const SessionJournal({
    required this.id,
    required this.sessionId,
    this.userId,
    this.username,
    required this.title,
    required this.description,
    this.loot,
    required this.createdAt,
  });

  /// Преобразует Map в модель записи журнала сессии.
  factory SessionJournal.fromMap(Map<String, dynamic> map) {
    return SessionJournal(
      id: (map['id'] as num).toInt(),
      sessionId: (map['session_id'] as num).toInt(),
      userId: map['user_id'] != null ? (map['user_id'] as num).toInt() : null,
      username: map['username'] as String?,
      title: (map['title'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      loot: map['loot'] as String?,
      createdAt: map['created_at'] is DateTime
          ? map['created_at'] as DateTime
          : DateTime.parse(map['created_at'].toString()),
    );
  }

  /// Преобразует модель записи журнала сессии в Map.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'session_id': sessionId,
      if (userId != null) 'user_id': userId,
      if (username != null) 'username': username,
      'title': title,
      'description': description,
      if (loot != null) 'loot': loot,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Копирует модель записи журнала сессии с новыми значениями.
  SessionJournal copyWith({
    int? id,
    int? sessionId,
    int? userId,
    String? username,
    String? title,
    String? description,
    String? loot,
    DateTime? createdAt,
  }) {
    return SessionJournal(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      title: title ?? this.title,
      description: description ?? this.description,
      loot: loot ?? this.loot,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
