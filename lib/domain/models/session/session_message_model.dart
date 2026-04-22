/// Модель сообщения сессии.
class SessionMessage {
  final int id;
  final int sessionId;
  final int? userId;
  final String? username;
  final String message;
  final String type; // тип: 'user' | 'system' | 'dice'
  final Map<String, dynamic>?
      metadata; // Для dice результатов и другой информации
  final DateTime createdAt;

  const SessionMessage({
    required this.id,
    required this.sessionId,
    this.userId,
    this.username,
    required this.message,
    required this.type,
    this.metadata,
    required this.createdAt,
  });

  /// Преобразует Map в модель сообщения сессии.
  factory SessionMessage.fromMap(Map<String, dynamic> map) {
    return SessionMessage(
      id: (map['id'] as num).toInt(),
      sessionId: (map['session_id'] as num).toInt(),
      userId: map['user_id'] != null ? (map['user_id'] as num).toInt() : null,
      username: map['username'] as String?,
      message: (map['message'] ?? '').toString(),
      type: (map['type'] ?? 'user').toString(),
      metadata: map['metadata'] as Map<String, dynamic>?,
      createdAt: map['created_at'] is DateTime
          ? map['created_at'] as DateTime
          : DateTime.parse(map['created_at'].toString()),
    );
  }

  /// Преобразует модель сообщения сессии в Map.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'session_id': sessionId,
      if (userId != null) 'user_id': userId,
      if (username != null) 'username': username,
      'message': message,
      'type': type,
      if (metadata != null) 'metadata': metadata,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Копирует модель сообщения сессии с новыми значениями.
  SessionMessage copyWith({
    int? id,
    int? sessionId,
    int? userId,
    String? username,
    String? message,
    String? type,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
  }) {
    return SessionMessage(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      message: message ?? this.message,
      type: type ?? this.type,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
