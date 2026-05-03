import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../data/repositories/chat/chat_repository.dart';
import '../data/repositories/chat/firestore_chat_repository.dart';
import '../data/repositories/read/firestore_read_paths.dart';
import '../domain/models/chat/conversation_ref.dart';
import '../domain/models/friend/friend_model.dart';

bool _userDocDoNotDisturb(Map<String, dynamic> data) {
  final v = data['doNotDisturb'] ??
      data['dnd'] ??
      data['do_not_disturb'] ??
      data['doNotDisturbChat'];
  if (v == true) return true;
  if (v is String) {
    final s = v.toLowerCase().trim();
    if (s == 'true' || s == '1' || s == 'yes') return true;
  }
  if (v is num && v != 0) return true;
  return false;
}

/// Провайдер входящих сообщений для бейджей в друзьях
class ChatInboxProvider {
  final ChatRepository _repo;

  int? _currentUserId;
  final Map<int, int> _dmUnread = {};
  final Map<int, bool> _dmMuted = {};
  final Map<int, StreamSubscription<int>> _subs = {};
  final Map<int, StreamSubscription<bool>> _mutedSubs = {};
  final Map<int, String?> _peerFirebaseUids = {};
  final _controller = StreamController<void>.broadcast();
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _userDocSub;
  bool _doNotDisturb = false;

  ChatInboxProvider({ChatRepository? repo})
      : _repo = repo ?? FirestoreChatRepository();

  Stream<void> get updates => _controller.stream;

  /// Глобальный «Не беспокоить» из `users/{uid}` (если поле есть в документе)
  bool get doNotDisturb => _doNotDisturb;

  int unreadForFriend(int friendUserId) {
    if (_doNotDisturb) return 0;
    if (_dmMuted[friendUserId] == true) return 0;
    return _dmUnread[friendUserId] ?? 0;
  }

  void setCurrentUser(int? userId) {
    if (_currentUserId == userId) return;
    _currentUserId = userId;
    _reset();
    _bindDoNotDisturbListener();
  }

  void _tearDownPeer(int peerId) {
    _subs.remove(peerId)?.cancel();
    _mutedSubs.remove(peerId)?.cancel();
    _dmUnread.remove(peerId);
    _dmMuted.remove(peerId);
    _peerFirebaseUids.remove(peerId);
  }

  void syncFriends(List<Friend> friends) {
    final myId = _currentUserId;
    if (myId == null) return;

    final ids = friends
        .map((f) => _extractFriendUserId(myId, f.id))
        .whereType<int>()
        .toSet();

    final toRemove = {..._subs.keys, ..._mutedSubs.keys}
        .where((id) => !ids.contains(id))
        .toList();
    for (final id in toRemove) {
      _tearDownPeer(id);
    }

    final myUid = FirebaseAuth.instance.currentUser?.uid.trim();

    for (final peerId in ids) {
      final peer = friends
          .where((f) => _extractFriendUserId(myId, f.id) == peerId)
          .toList();
      final peerFirebaseUid =
          peer.isNotEmpty ? peer.first.firebaseUid?.trim() : null;
      final knownUid = _peerFirebaseUids[peerId];
      final uidChanged = knownUid != peerFirebaseUid;
      if (_subs.containsKey(peerId) && !uidChanged) continue;

      _tearDownPeer(peerId);
      _peerFirebaseUids[peerId] = peerFirebaseUid;

      if (myUid == null ||
          myUid.isEmpty ||
          peerFirebaseUid == null ||
          peerFirebaseUid.isEmpty) {
        _controller.add(null);
        continue;
      }

      final conv = ConversationRef.dmByFirebaseUids(
        uidA: myUid,
        uidB: peerFirebaseUid,
      );

      _subs[peerId] = _repo
          .watchDmUnreadCount(
            currentUserId: myId,
            peerUserId: peerId,
            peerFirebaseUid: peerFirebaseUid,
          )
          .listen((unreadTotal) {
        _dmUnread[peerId] = unreadTotal;
        _controller.add(null);
      }, onError: (_) {});

      _mutedSubs[peerId] = _repo
          .watchMuted(userUid: myUid, conversationId: conv.id)
          .listen((muted) {
        final m = muted == true;
        if (_dmMuted[peerId] != m) {
          _dmMuted[peerId] = m;
          _controller.add(null);
        }
      }, onError: (_) {});
    }
  }

  void dispose() {
    _reset();
    _controller.close();
  }

  void _bindDoNotDisturbListener() {
    _userDocSub?.cancel();
    _userDocSub = null;
    final id = _currentUserId;
    if (id == null) {
      if (_doNotDisturb) {
        _doNotDisturb = false;
        _controller.add(null);
      }
      return;
    }
    final uid = FirestoreReadPaths.runtimeUidForUserId(id);
    _userDocSub = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .snapshots()
        .listen(
      (snap) {
        final data = snap.data() ?? const <String, dynamic>{};
        final next = _userDocDoNotDisturb(data);
        if (next != _doNotDisturb) {
          _doNotDisturb = next;
          _controller.add(null);
        }
      },
      onError: (_) {},
    );
  }

  void _reset() {
    _userDocSub?.cancel();
    _userDocSub = null;
    for (final s in _subs.values) {
      s.cancel();
    }
    _subs.clear();
    for (final s in _mutedSubs.values) {
      s.cancel();
    }
    _mutedSubs.clear();
    _dmUnread.clear();
    _dmMuted.clear();
    _peerFirebaseUids.clear();
    if (_doNotDisturb) {
      _doNotDisturb = false;
    }
    _controller.add(null);
  }
}

int? _extractFriendUserId(int myId, String friendId) {
  final raw = friendId.trim();
  final direct = int.tryParse(raw);
  if (direct != null) return direct;
  final parts = raw
      .split('_')
      .map((p) => int.tryParse(p))
      .whereType<int>()
      .toList();
  if (parts.isEmpty) return null;
  if (parts.length == 1) return parts.first;
  if (parts[0] == myId && parts.length >= 2) return parts[1];
  if (parts.length >= 2 && parts[1] == myId) return parts[0];
  return parts.last;
}
