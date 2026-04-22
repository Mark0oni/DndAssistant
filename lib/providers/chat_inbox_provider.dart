import 'dart:async';

import '../data/repositories/chat/chat_repository.dart';
import '../data/repositories/chat/firestore_chat_repository.dart';
import '../domain/models/friend/friend_model.dart';

/// Провайдер входящих сообщений для бейджей в друзьях.
class ChatInboxProvider {
  final ChatRepository _repo;

  int? _currentUserId;
  final Map<int, int> _dmUnread = {};
  final Map<int, StreamSubscription<int>> _subs = {};
  final _controller = StreamController<void>.broadcast();

  ChatInboxProvider({ChatRepository? repo})
      : _repo = repo ?? FirestoreChatRepository();

  Stream<void> get updates => _controller.stream;

  int unreadForFriend(int friendUserId) => _dmUnread[friendUserId] ?? 0;

  void setCurrentUser(int? userId) {
    if (_currentUserId == userId) return;
    _currentUserId = userId;
    _reset();
  }

  void syncFriends(List<Friend> friends) {
    final myId = _currentUserId;
    if (myId == null) return;

    final ids = friends
        .map((f) => _extractFriendUserId(myId, f.id))
        .whereType<int>()
        .toSet();

    final toRemove = _subs.keys.where((id) => !ids.contains(id)).toList();
    for (final id in toRemove) {
      _subs.remove(id)?.cancel();
      _dmUnread.remove(id);
    }

    for (final peerId in ids) {
      if (_subs.containsKey(peerId)) continue;
      _subs[peerId] = _repo
          .watchDmUnreadCount(currentUserId: myId, peerUserId: peerId)
          .listen((count) {
        _dmUnread[peerId] = count;
        _controller.add(null);
      }, onError: (_) {});
    }
  }

  void dispose() {
    _reset();
    _controller.close();
  }

  void _reset() {
    for (final s in _subs.values) {
      s.cancel();
    }
    _subs.clear();
    _dmUnread.clear();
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

