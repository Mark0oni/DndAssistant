class SessionLiveState {
  final int sessionId;
  final String title;
  final String description;
  final String? code;
  final int masterId;
  final String? masterName;
  final bool isActive;
  /// Сессия переведена в активную фазу (MySQL `sessions.is_active`)
  final bool isStarted;
  final int participantsCount;
  final int playerCount;
  final int maxPlayers;
  final DateTime? updatedAt;

  /// Когда кампания перешла в активную игровую фазу (Firestore read-model)
  final DateTime? startedAt;

  const SessionLiveState({
    required this.sessionId,
    required this.title,
    required this.description,
    this.code,
    required this.masterId,
    this.masterName,
    required this.isActive,
    required this.isStarted,
    required this.participantsCount,
    this.playerCount = 0,
    this.maxPlayers = 5,
    this.updatedAt,
    this.startedAt,
  });
}
