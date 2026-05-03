import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;

import '../../../domain/models/friend/friend_model.dart';
import 'firestore_read_paths.dart';

/// Read-side repository for friend projections
/// 
/// Stage 1 introduces the contract and Firestore path boundaries
/// The stream mapping is implemented later during the dedicated
/// feature migration stage
class FirestoreFriendsRepository {
  final FirebaseFirestore _db;

  FirestoreFriendsRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _friendCardsColByUid(String userUid) =>
      _db.collection('users/$userUid/friend_cards');

  CollectionReference<Map<String, dynamic>> _friendCardsCol(int userId) =>
      _db.collection(FirestoreReadPaths.friendCards(userId));

  Stream<List<Friend>> watchFriendCards({required int userId}) {
    final runtimeUid = FirebaseAuth.instance.currentUser?.uid.trim();
    final legacyUid = FirestoreReadPaths.uidForUserId(userId);
    final primary = _friendCardsCol(userId).orderBy('sortKey').snapshots();
    if (runtimeUid == null || runtimeUid.isEmpty || runtimeUid == legacyUid) {
      return primary.map(
        (snapshot) => snapshot.docs
            .map((doc) => _friendFromDoc(doc.id, doc.data()))
            .toList(growable: false),
      );
    }
    final legacy = _friendCardsColByUid(legacyUid).orderBy('sortKey').snapshots();
    return _mergeFriendCardStreams(primary, legacy);
  }

  Stream<List<Friend>> _mergeFriendCardStreams(
    Stream<QuerySnapshot<Map<String, dynamic>>> primary,
    Stream<QuerySnapshot<Map<String, dynamic>>> fallback,
  ) {
    final controller = StreamController<List<Friend>>();
    QuerySnapshot<Map<String, dynamic>>? primarySnap;
    QuerySnapshot<Map<String, dynamic>>? fallbackSnap;

    void emit() {
      final byId = <String, Friend>{};
      if (fallbackSnap != null) {
        for (final doc in fallbackSnap!.docs) {
          final friend = _friendFromDoc(doc.id, doc.data());
          byId[friend.id] = friend;
        }
      }
      if (primarySnap != null) {
        for (final doc in primarySnap!.docs) {
          final friend = _friendFromDoc(doc.id, doc.data());
          byId[friend.id] = friend; // primary wins on conflicts
        }
      }
      final merged = byId.values.toList(growable: false)
        ..sort((a, b) => a.username.toLowerCase().compareTo(b.username.toLowerCase()));
      if (!controller.isClosed) controller.add(merged);
    }

    final subPrimary = primary.listen(
      (snap) {
        primarySnap = snap;
        emit();
      },
      onError: controller.addError,
    );
    final subFallback = fallback.listen(
      (snap) {
        fallbackSnap = snap;
        emit();
      },
      onError: controller.addError,
    );

    controller.onCancel = () async {
      await subPrimary.cancel();
      await subFallback.cancel();
    };
    return controller.stream;
  }

  Friend _friendFromDoc(String docId, Map<String, dynamic> data) {
    final profileCreatedAt =
        _readDateTime(data['profileCreatedAt']) ?? _readDateTime(data['updatedAt']);
    final lastSeenAt = _readDateTime(data['lastSeenAt']);
    return Friend.fromMap({
      'id': data['friendUserId'] ?? docId.replaceFirst('u_', ''),
      'username': data['nickname'] ?? '',
      'firebase_uid': data['firebaseUid'],
      'status': data['status'],
      'role': data['role'],
      'experience': data['experience'],
      'real_name': data['realName'],
      'age': data['age'],
      'avatar_url': data['avatarUrl'],
      'roles': data['roles'],
      'is_online': data['isOnline'],
      'last_seen_at': lastSeenAt?.toIso8601String(),
      'created_at': profileCreatedAt?.toIso8601String(),
      'mutual_friends_count': data['mutualFriendsCount'],
      'characters_count': data['charactersCount'],
      'game_tab_entry_completed': data['gameTabEntryCompleted'],
    });
  }
}

DateTime? _readDateTime(dynamic raw) {
  if (raw is Timestamp) return raw.toDate();
  if (raw is DateTime) return raw;
  if (raw is String) return DateTime.tryParse(raw);
  return null;
}
