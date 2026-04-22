/// Приглашение в игровую сессию (ответ API `GET /sessions/invites`).
class SessionInvite {
  final int sessionId;
  final String sessionName;
  final String fromLogin;
  final String status;
  final DateTime createdAt;

  const SessionInvite({
    required this.sessionId,
    required this.sessionName,
    required this.fromLogin,
    required this.status,
    required this.createdAt,
  });

  factory SessionInvite.fromMap(Map<String, dynamic> map) {
    final createdRaw = map['created_at'];
    DateTime created;
    if (createdRaw is DateTime) {
      created = createdRaw.toLocal();
    } else {
      created = DateTime.tryParse(createdRaw?.toString() ?? '')?.toLocal() ??
          DateTime.now();
    }
    return SessionInvite(
      sessionId: (map['session_id'] as num?)?.toInt() ?? 0,
      sessionName: (map['session_name'] ?? '').toString(),
      fromLogin: (map['from'] ?? '').toString(),
      status: (map['status'] ?? 'pending').toString(),
      createdAt: created,
    );
  }
}
