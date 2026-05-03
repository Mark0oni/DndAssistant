import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../domain/models/read/session_card_projection.dart';
import 'firestore_read_paths.dart';

/// Read-side repository for denormalized session card streams
class FirestoreSessionsRepository {
  final FirebaseFirestore _db;

  FirestoreSessionsRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _sessionCardsCol(int userId) =>
      _db.collection(FirestoreReadPaths.sessionCards(userId));

  Stream<List<SessionCardProjection>> watchMySessions({required int userId}) {
    return _cardsByRelation(
      userId: userId,
      relations: const ['owner', 'participant'],
    );
  }

  Stream<List<SessionCardProjection>> watchAvailableSessions({
    required int userId,
  }) {
    return _cardsByRelation(
      userId: userId,
      relations: const ['available', 'invite'],
    );
  }

  Stream<List<SessionCardProjection>> watchInvites({required int userId}) {
    return _cardsByRelation(
      userId: userId,
      relations: const ['invite'],
    );
  }

  Stream<List<SessionCardProjection>> _cardsByRelation({
    required int userId,
    required List<String> relations,
  }) {
    return _sessionCardsCol(userId)
        .where('relation', whereIn: relations)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => _sessionCardFromMap(doc.data()))
            .toList(growable: false));
  }

  SessionCardProjection _sessionCardFromMap(Map<String, dynamic> data) {
    final total = (data['participantsCount'] as num?)?.toInt() ?? 0;
    final players = (data['playerCount'] as num?)?.toInt();
    final masterName = (data['masterName'] ?? data['master_name']) as String?;
    final masterAvatarUrl =
        (data['masterAvatarUrl'] ?? data['master_avatar_url']) as String?;
    final masterFirebaseUid =
        (data['masterFirebaseUid'] ?? data['master_firebase_uid']) as String?;
    return SessionCardProjection(
      sessionId: (data['sessionId'] as num).toInt(),
      title: (data['title'] ?? '').toString(),
      code: data['code'] as String?,
      description: (data['description'] ?? '').toString(),
      masterId: (data['masterId'] as num).toInt(),
      masterName: masterName,
      masterAvatarUrl: masterAvatarUrl,
      masterFirebaseUid: masterFirebaseUid,
      relation: (data['relation'] ?? '').toString(),
      inviteStatus: data['inviteStatus'] as String?,
      allowJoinByCode: data['allowJoinByCode'] == true,
      isActive: data['isActive'] == true,
      participantsCount: total,
      playerCount: players ?? 0,
      maxPlayers: (data['maxPlayers'] as num?)?.toInt() ?? 5,
      isStarted: data['isStarted'] == true,
      updatedAt: _readDateTime(data['updatedAt']),
    );
  }
}

DateTime? _readDateTime(dynamic raw) {
  if (raw is Timestamp) return raw.toDate();
  if (raw is DateTime) return raw;
  if (raw is String) return DateTime.tryParse(raw);
  return null;
}
