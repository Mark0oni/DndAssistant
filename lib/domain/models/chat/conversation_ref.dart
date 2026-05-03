/// Тип конверсации
enum ConversationType {
  dm,
  campaign;

  /// Преобразует строку в тип конверсации
  static ConversationType fromString(String v) {
    switch (v) {
      case 'dm':
        return ConversationType.dm;
      case 'campaign':
        return ConversationType.campaign;
    }
    return ConversationType.dm;
  }

  /// Преобразует тип конверсации в строку
  String get wire {
    switch (this) {
      case ConversationType.dm:
        return 'dm';
      case ConversationType.campaign:
        return 'campaign';
    }
  }
}

class ConversationRef {
  final String id;
  final ConversationType type;

  /// Для кампаний: подсказка для навигации — id сессии
  final int? sessionId;

  const ConversationRef({
    required this.id,
    required this.type,
    this.sessionId,
  });

  factory ConversationRef.campaign({
    required int sessionId,
  }) {
    return ConversationRef(
      id: 'campaign_$sessionId',
      type: ConversationType.campaign,
      sessionId: sessionId,
    );
  }

  factory ConversationRef.dm({
    required int userIdA,
    required int userIdB,
  }) {
    final a = userIdA < userIdB ? userIdA : userIdB;
    final b = userIdA < userIdB ? userIdB : userIdA;
    return ConversationRef(id: 'dm_${a}_$b', type: ConversationType.dm);
  }

  factory ConversationRef.dmByFirebaseUids({
    required String uidA,
    required String uidB,
  }) {
    final a = uidA.compareTo(uidB) <= 0 ? uidA : uidB;
    final b = uidA.compareTo(uidB) <= 0 ? uidB : uidA;
    return ConversationRef(id: 'dm2_${a}__${b}', type: ConversationType.dm);
  }
}
