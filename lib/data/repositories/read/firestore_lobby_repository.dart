import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../domain/models/read/session_live_state.dart';
import '../../../domain/models/session/session_participant_model.dart';
import 'firestore_read_paths.dart';

/// Read-side repository for lobby state streams
class FirestoreLobbyRepository {
  final FirebaseFirestore _db;

  FirestoreLobbyRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _sessionDoc(int sessionId) =>
      _db.doc(FirestoreReadPaths.sessionDoc(sessionId));

  CollectionReference<Map<String, dynamic>> _participantsCol(int sessionId) =>
      _db.collection(FirestoreReadPaths.sessionParticipants(sessionId));

  Stream<SessionLiveState?> watchSessionMeta({required int sessionId}) {
    return _sessionDoc(sessionId).snapshots().map((doc) {
      final data = doc.data();
      if (data == null) return null;
      return _liveStateFromMap(data);
    });
  }

  Stream<List<SessionParticipant>> watchParticipants({required int sessionId}) {
    return _participantsCol(sessionId).snapshots().map((snapshot) {
      final items = <SessionParticipant>[];
      for (final doc in snapshot.docs) {
        try {
          items.add(_participantFromMap(doc.data()));
        } catch (_) {
          // Игнорируем битый документ участника, чтобы не ломать весь поток
        }
      }
      items.sort((a, b) => a.id.compareTo(b.id));
      return items;
    });
  }

  SessionLiveState _liveStateFromMap(Map<String, dynamic> data) {
    return SessionLiveState(
      sessionId: (data['sessionId'] as num).toInt(),
      title: (data['title'] ?? '').toString(),
      description: (data['description'] ?? '').toString(),
      code: data['code'] as String?,
      masterId: (data['masterId'] as num).toInt(),
      masterName: data['masterName'] as String?,
      isActive: data['isActive'] == true,
      isStarted: data['isStarted'] == true,
      participantsCount: (data['participantsCount'] as num?)?.toInt() ?? 0,
      playerCount: (data['playerCount'] as num?)?.toInt() ?? 0,
      maxPlayers: (data['maxPlayers'] as num?)?.toInt() ?? 5,
      updatedAt: _readDateTime(data['updatedAt']),
      startedAt: _readDateTime(data['startedAt']),
    );
  }

  SessionParticipant _participantFromMap(Map<String, dynamic> data) {
    return SessionParticipant.fromMap({
      'id': data['participantId'],
      'session_id': data['sessionId'] ?? 0,
      'user_id': data['userId'],
      'username': data['nickname'],
      'avatar_url': data['avatarUrl'],
      'role': data['role'],
      'character_id': data['characterId'],
      'character_name': data['characterName'],
      'character_level': data['characterLevel'],
      'character_race': data['characterRace'],
      'character_class': data['characterClass'],
      'current_hp': data['hp'],
      'max_hp': data['maxHp'],
      'armor_class': data['armorClass'],
      'initiative': data['initiative'] ?? 0,
      'is_active': data['isActive'] == true ? 1 : 0,
      'is_ready': data['isReady'] == true ? 1 : 0,
      if (data['dexScore'] != null) 'dex_score': data['dexScore'],
      if (data['notes'] != null) 'notes': data['notes'],
      'created_at':
          _readDateTime(data['updatedAt'])?.toIso8601String() ??
              DateTime.now().toIso8601String(),
    });
  }
}

DateTime? _readDateTime(dynamic raw) {
  if (raw is Timestamp) return raw.toDate();
  if (raw is DateTime) return raw;
  if (raw is String) return DateTime.tryParse(raw);
  return null;
}
