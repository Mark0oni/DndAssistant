class SessionCardProjection {
  final int sessionId;
  final String title;
  final String? code;
  final String description;
  final int masterId;
  final String? masterName;
  final String? masterAvatarUrl;
  final String? masterFirebaseUid;
  final String relation;
  final String? inviteStatus;
  final bool allowJoinByCode;
  final bool isActive;
  /// Все строки участников
  final int participantsCount;
  /// Только игроки (`role == player`), для отображения N/max
  final int playerCount;
  final int maxPlayers;
  final bool isStarted;
  final DateTime? updatedAt;

  const SessionCardProjection({
    required this.sessionId,
    required this.title,
    this.code,
    required this.description,
    required this.masterId,
    this.masterName,
    this.masterAvatarUrl,
    this.masterFirebaseUid,
    required this.relation,
    this.inviteStatus,
    required this.allowJoinByCode,
    required this.isActive,
    required this.participantsCount,
    required this.playerCount,
    required this.maxPlayers,
    required this.isStarted,
    this.updatedAt,
  });
}
