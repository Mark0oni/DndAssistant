/// Модель хода сессии.
class SessionTurn {
  final int id;
  final int sessionId;
  final int participantId;
  final int roundNumber;
  final int turnOrder;
  final String? action;
  final String? description;
  final DateTime createdAt;

  const SessionTurn({
    required this.id,
    required this.sessionId,
    required this.participantId,
    required this.roundNumber,
    required this.turnOrder,
    this.action,
    this.description,
    required this.createdAt,
  });

  /// Преобразует Map в модель хода сессии.
  factory SessionTurn.fromMap(Map<String, dynamic> map) {
    return SessionTurn(
      id: (map['id'] as num).toInt(),
      sessionId: (map['session_id'] as num).toInt(),
      participantId: (map['participant_id'] as num).toInt(),
      roundNumber: (map['round_number'] as num).toInt(),
      turnOrder: (map['turn_order'] as num).toInt(),
      action: map['action'] as String?,
      description: map['description'] as String?,
      createdAt: map['created_at'] is DateTime
          ? map['created_at'] as DateTime
          : DateTime.parse(map['created_at'].toString()),
    );
  }

  /// Преобразует модель хода сессии в Map.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'session_id': sessionId,
      'participant_id': participantId,
      'round_number': roundNumber,
      'turn_order': turnOrder,
      if (action != null) 'action': action,
      if (description != null) 'description': description,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
