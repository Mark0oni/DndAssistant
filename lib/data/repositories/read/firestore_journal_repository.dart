import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../domain/models/session/session_journal_model.dart';
import 'firestore_read_paths.dart';

/// Read-side repository for session journal streams
class FirestoreJournalRepository {
  final FirebaseFirestore _db;

  FirestoreJournalRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _journalCol(int sessionId) =>
      _db.collection(FirestoreReadPaths.sessionJournal(sessionId));

  Stream<List<SessionJournal>> watchEntries({required int sessionId}) {
    return _journalCol(sessionId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) {
              final d = doc.data();
              return SessionJournal.fromMap({
                'id': d['entryId'],
                'session_id': sessionId,
                'user_id': d['authorId'],
                'username': d['authorName'],
                'title': d['title'] ?? '',
                'description': d['text'] ?? '',
                'eventType': d['eventType'],
                'eventPayload': d['eventPayload'] is Map
                    ? Map<String, dynamic>.from(d['eventPayload'] as Map)
                    : null,
                'loot': d['loot'],
                'created_at':
                    _readDateTime(d['createdAt'])?.toIso8601String() ??
                        DateTime.now().toIso8601String(),
              });
            })
            .toList(growable: false));
  }
}

DateTime? _readDateTime(dynamic raw) {
  if (raw is Timestamp) return raw.toDate();
  if (raw is DateTime) return raw;
  if (raw is String) return DateTime.tryParse(raw);
  return null;
}
