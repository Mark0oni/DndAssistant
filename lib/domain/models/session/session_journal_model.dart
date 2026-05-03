import 'dart:convert';

/// Модель записи журнала сессии
class SessionJournal {
  final int id;
  final int sessionId;
  final int? userId;
  final String? username;
  final String title;
  final String description;
  final String? loot;
  final DateTime createdAt;

  /// Тип системного события (без префикса `event:`), если запись из `session_events`
  final String? eventType;

  /// Распарсенный JSON из хвоста описания или из Firestore
  final Map<String, dynamic>? eventPayload;

  const SessionJournal({
    required this.id,
    required this.sessionId,
    this.userId,
    this.username,
    required this.title,
    required this.description,
    this.loot,
    required this.createdAt,
    this.eventType,
    this.eventPayload,
  });

  /// Запись, созданная игроком вручную (не зеркало `event:*`)
  bool get isManualEntry => resolvedEventType == null;

  /// Системное событие сессии (SQL title `event:…` или поля из Firestore)
  bool get isSystemEvent => resolvedEventType != null;

  String? get resolvedEventType {
    if (eventType != null && eventType!.trim().isNotEmpty) {
      return eventType!.trim();
    }
    final t = title.trim();
    if (t.startsWith('event:')) {
      final rest = t.substring('event:'.length).trim();
      return rest.isEmpty ? null : rest;
    }
    return null;
  }

  /// Текст для пользователя: для событий — только «человеческая» часть до JSON
  String get displaySummaryLine {
    if (!isSystemEvent) return description;
    final d = description;
    final idx = d.indexOf('\n\n');
    if (idx >= 0) {
      return d.substring(0, idx).trim();
    }
    return d.trim();
  }

  /// Преобразует Map в модель записи журнала сессии
  factory SessionJournal.fromMap(Map<String, dynamic> map) {
    final title = (map['title'] ?? '').toString();
    final description =
        (map['description'] ?? map['text'] ?? '').toString();

    String? eventType = map['eventType'] as String? ??
        map['event_type'] as String?;
    Map<String, dynamic>? eventPayload;
    final rawPayload = map['eventPayload'] ?? map['event_payload'];
    if (rawPayload is Map) {
      eventPayload = Map<String, dynamic>.from(rawPayload);
    }

    if ((eventType == null || eventType.trim().isEmpty) &&
        title.trim().startsWith('event:')) {
      eventType = title.trim().substring('event:'.length).trim();
    }

    if (eventPayload == null && description.contains('\n\n')) {
      final idx = description.indexOf('\n\n');
      final jsonPart = description.substring(idx + 2).trim();
      if (jsonPart.isNotEmpty) {
        try {
          final decoded = jsonDecode(jsonPart);
          if (decoded is Map<String, dynamic>) {
            eventPayload = decoded;
          } else if (decoded is Map) {
            eventPayload = Map<String, dynamic>.from(decoded);
          }
        } catch (_) {}
      }
    }

    return SessionJournal(
      id: (map['id'] as num).toInt(),
      sessionId: (map['session_id'] as num).toInt(),
      userId: map['user_id'] != null ? (map['user_id'] as num).toInt() : null,
      username: map['username'] as String?,
      title: title,
      description: description,
      loot: map['loot'] as String?,
      createdAt: map['created_at'] is DateTime
          ? map['created_at'] as DateTime
          : DateTime.parse(map['created_at'].toString()),
      eventType: eventType?.trim().isEmpty == true ? null : eventType?.trim(),
      eventPayload: eventPayload,
    );
  }

  /// Преобразует модель записи журнала сессии в Map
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
      if (eventType != null) 'event_type': eventType,
      if (eventPayload != null) 'event_payload': eventPayload,
    };
  }

  /// Копирует модель записи журнала сессии с новыми значениями
  SessionJournal copyWith({
    int? id,
    int? sessionId,
    int? userId,
    String? username,
    String? title,
    String? description,
    String? loot,
    DateTime? createdAt,
    String? eventType,
    Map<String, dynamic>? eventPayload,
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
      eventType: eventType ?? this.eventType,
      eventPayload: eventPayload ?? this.eventPayload,
    );
  }
}
