import 'dart:async';

import '../core/base_provider.dart';
import '../data/repositories/friend_repository.dart';
import '../data/repositories/read/firestore_friends_repository.dart';
import '../domain/models/friend/friend_model.dart';
import '../domain/models/friend/friend_request_status_model.dart';
import '../core/utils/error_handler.dart';
import '../services/firebase_chat_auth_service.dart';

class FriendProvider extends BaseProvider {
  final FriendRepository _repo = FriendRepository();
  final FirestoreFriendsRepository _readRepo = FirestoreFriendsRepository();
  StreamSubscription<List<Friend>>? _friendCardsSub;
  bool _autoRefreshStarted = false;
  int? _currentUserId;
  bool _bindingInProgress = false;

  List<Friend> _friends = [];
  List<Friend> _incomingRequests = [];
  List<Friend> _outgoingRequests = [];
  bool _isInitialLoading = false;
  bool _isRefreshing = false;
  DateTime? _lastFetchedAt;
  int _loadRequestVersion = 0;
  String? _friendsPartialError;
  String? _incomingPartialError;
  String? _outgoingPartialError;

  List<Friend> get friends => _friends;
  List<Friend> get incomingRequests => _incomingRequests;
  List<Friend> get outgoingRequests => _outgoingRequests;
  bool get isInitialLoading => _isInitialLoading;
  bool get isRefreshing => _isRefreshing;
  DateTime? get lastFetchedAt => _lastFetchedAt;
  String? get friendsPartialError => _friendsPartialError;
  String? get incomingPartialError => _incomingPartialError;
  String? get outgoingPartialError => _outgoingPartialError;

  void setUserId(int? userId) {
    if (_currentUserId == userId) return;
    _currentUserId = userId;
    if (userId == null) {
      stopAutoRefresh();
      _friends = [];
      _incomingRequests = [];
      _outgoingRequests = [];
      _lastFetchedAt = null;
      _bindingInProgress = false;
      notifyListeners();
      return;
    }
    if (_autoRefreshStarted) {
      _bindRealtimeStream();
    }
  }

  Future<void> loadAll({bool showLoading = true, bool force = false}) async {
    if (_bindingInProgress) return;
    if (_friendCardsSub != null) {
      if (force) {
        _bindRealtimeStream();
      }
      return;
    }
    if (!force && _isFresh(_lastFetchedAt)) return;
    final int requestVersion = ++_loadRequestVersion;
    final bool firstLoad = _friends.isEmpty &&
        _incomingRequests.isEmpty &&
        _outgoingRequests.isEmpty;
    if (showLoading) {
      _setLoadingPhase(firstLoad: firstLoad, loading: true);
    }
    Future<void> loadData() async {
      _friendsPartialError = null;
      _incomingPartialError = null;
      _outgoingPartialError = null;
      try {
        _friends = await _repo.getFriends();
        _friends.sort((a, b) {
          int pr(FriendPresence p) {
            switch (p) {
              case FriendPresence.online:
                return 2;
              case FriendPresence.away:
                return 1;
              case FriendPresence.offline:
                return 0;
            }
          }

          final ap = pr(a.presence);
          final bp = pr(b.presence);
          if (ap != bp) {
            return bp.compareTo(ap); // порядок: онлайн, затем отошёл, затем офлайн
          }
          return a.username.toLowerCase().compareTo(b.username.toLowerCase());
        });
      } catch (e) {
        _friendsPartialError = e.toString();
      }

      try {
        _incomingRequests = await _repo.getFriendRequestsIncoming();
      } catch (e) {
        _incomingPartialError = e.toString();
      }

      try {
        _outgoingRequests = await _repo.getFriendRequestsOutgoing();
      } catch (e) {
        _outgoingPartialError = e.toString();
      }

      if (requestVersion != _loadRequestVersion) return;
      _lastFetchedAt = DateTime.now();
      notifyListeners();
    }

    try {
      if (showLoading) clearError();
      await loadData();
    } finally {
      if (showLoading && requestVersion == _loadRequestVersion) {
        _setLoadingPhase(firstLoad: firstLoad, loading: false);
      }
    }
  }

  Future<void> ensureFresh({Duration maxAge = const Duration(seconds: 20)}) async {
    if (_friendCardsSub != null) return;
    if (_isFresh(_lastFetchedAt, maxAge: maxAge)) return;
    await loadAll(showLoading: false, force: true);
  }

  /// Запускает realtime-подписку на friend cards
  void startAutoRefresh({Duration interval = const Duration(seconds: 8)}) {
    if (_autoRefreshStarted) return;
    _autoRefreshStarted = true;
    _bindRealtimeStream();
  }

  /// Останавливает realtime-подписку (например, при logout)
  void stopAutoRefresh() {
    _friendCardsSub?.cancel();
    _friendCardsSub = null;
    _autoRefreshStarted = false;
    _bindingInProgress = false;
  }

  Future<FriendRequestSendResult> sendRequest(String username) async {
    clearError();
    try {
      await _repo.sendFriendRequest(username);
      return FriendRequestSendResult.sent;
    } catch (e) {
      final message = ErrorHandler.message(e);
      if (_isAlreadyRequestedError(message)) {
        // Повторная отправка не должна валить весь блок друзей
        clearError();
        return FriendRequestSendResult.alreadySent;
      }
      setError(message);
      return FriendRequestSendResult.failed;
    }
  }

  Future<bool> acceptRequest(String requestId) async {
    final prevIncoming = List<Friend>.from(_incomingRequests);
    final target = _incomingRequests.firstWhere(
      (r) => r.id == requestId,
      orElse: () => const Friend(id: '', username: ''),
    );

    _incomingRequests = _incomingRequests.where((r) => r.id != requestId).toList();
    if (target.id.isNotEmpty) {
      final acceptedFriendId = _extractOtherUserIdFromCompositeId(requestId);
      _friends = [
        Friend(
          id: acceptedFriendId?.toString() ?? target.id,
          username: target.username,
          firebaseUid: target.firebaseUid,
          avatarUrl: target.avatarUrl,
          role: target.role,
          experience: target.experience,
          realName: target.realName,
          age: target.age,
          createdAt: target.createdAt,
          lastSeenAt: target.lastSeenAt,
          isOnline: target.isOnline,
          roles: target.roles,
          status: FriendRequestStatus.accepted,
          gameTabEntryCompleted: target.gameTabEntryCompleted,
        ),
        ..._friends,
      ];
    }
    notifyListeners();

    try {
      await _repo.acceptFriendRequest(requestId);
      return true;
    } catch (e) {
      _incomingRequests = prevIncoming;
      _friends = _friends
          .where((f) => _extractUserIdFromFriendModelId(f.id) !=
              _extractOtherUserIdFromCompositeId(requestId))
          .toList();
      notifyListeners();
      setError(e.toString());
      return false;
    }
  }

  Future<bool> declineRequest(String requestId) async {
    final prevIncoming = List<Friend>.from(_incomingRequests);
    _incomingRequests = _incomingRequests.where((r) => r.id != requestId).toList();
    notifyListeners();

    try {
      await _repo.declineFriendRequest(requestId);
      return true;
    } catch (e) {
      _incomingRequests = prevIncoming;
      notifyListeners();
      setError(e.toString());
      return false;
    }
  }

  Future<bool> cancelRequest(String requestId) async {
    final prevOutgoing = List<Friend>.from(_outgoingRequests);
    _outgoingRequests = _outgoingRequests.where((r) => r.id != requestId).toList();
    notifyListeners();

    try {
      await _repo.cancelFriendRequest(requestId);
      return true;
    } catch (e) {
      _outgoingRequests = prevOutgoing;
      notifyListeners();
      setError(e.toString());
      return false;
    }
  }

  Future<bool> removeFriend(int friendId) async {
    final prevFriends = List<Friend>.from(_friends);
    _friends = _friends.where((f) => _extractUserIdFromFriendModelId(f.id) != friendId).toList();
    notifyListeners();

    try {
      await _repo.removeFriend(friendId);
      return true;
    } catch (e) {
      _friends = prevFriends;
      notifyListeners();
      setError(e.toString());
      return false;
    }
  }

  bool _isFresh(DateTime? moment, {Duration maxAge = const Duration(seconds: 20)}) {
    if (moment == null) return false;
    return DateTime.now().difference(moment) <= maxAge;
  }

  void _setLoadingPhase({required bool firstLoad, required bool loading}) {
    var changed = false;
    if (firstLoad) {
      if (_isInitialLoading != loading) {
        _isInitialLoading = loading;
        changed = true;
      }
    } else {
      if (_isRefreshing != loading) {
        _isRefreshing = loading;
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  int? _extractUserIdFromFriendModelId(String rawId) {
    final direct = int.tryParse(rawId);
    if (direct != null) return direct;
    final parts = rawId
        .split('_')
        .map((p) => int.tryParse(p))
        .whereType<int>()
        .toList(growable: false);
    if (parts.isEmpty) return null;
    return parts.last;
  }

  int? _extractOtherUserIdFromCompositeId(String requestId) {
    final parts = requestId
        .split('_')
        .map((p) => int.tryParse(p))
        .whereType<int>()
        .toList(growable: false);
    if (parts.length < 2) return null;
    return parts.first;
  }

  bool _isAlreadyRequestedError(String message) {
    final normalized = message.toLowerCase();
    return normalized.contains('заявка уже отправлена') ||
        normalized.contains('already sent') ||
        normalized.contains('already requested') ||
        normalized.contains('duplicate');
  }

  @override
  void dispose() {
    stopAutoRefresh();
    super.dispose();
  }

  void _bindRealtimeStream() {
    _bindRealtimeStreamInternal();
  }

  Future<void> _bindRealtimeStreamInternal() async {
    final userId = _currentUserId;
    if (userId == null || _bindingInProgress) return;
    _bindingInProgress = true;
    final firstLoad = _friends.isEmpty &&
        _incomingRequests.isEmpty &&
        _outgoingRequests.isEmpty;

    await _friendCardsSub?.cancel();
    _friendCardsSub = null;
    _setLoadingPhase(
      firstLoad: firstLoad,
      loading: true,
    );

    try {
      await FirebaseChatAuthService.instance.startIfNeeded(expectedUserId: userId);
    } catch (error) {
      if (_currentUserId != userId) {
        _bindingInProgress = false;
        return;
      }
      _setLoadingPhase(
        firstLoad: firstLoad,
        loading: false,
      );
      setError(ErrorHandler.message(error));
      _bindingInProgress = false;
      return;
    }

    if (_currentUserId != userId) {
      _bindingInProgress = false;
      return;
    }

    _friendCardsSub = _readRepo.watchFriendCards(userId: userId).listen(
      (cards) {
        _bindingInProgress = false;
        _applyProjectedFriends(cards, currentUserId: userId);
        _lastFetchedAt = DateTime.now();
        clearError();
        _friendsPartialError = null;
        _incomingPartialError = null;
        _outgoingPartialError = null;
        _setLoadingPhase(
          firstLoad: firstLoad,
          loading: false,
        );
        notifyListeners();
      },
      onError: (error) async {
        _bindingInProgress = false;
        _setLoadingPhase(
          firstLoad: firstLoad,
          loading: false,
        );
        setError(ErrorHandler.message(error));
      },
    );
  }

  void _applyProjectedFriends(List<Friend> cards, {required int currentUserId}) {
    final accepted = <Friend>[];
    final incoming = <Friend>[];
    final outgoing = <Friend>[];

    for (final card in cards) {
      switch (card.status) {
        case 'incoming_pending':
          incoming.add(
            card.copyWith(
              id: '${_extractUserIdFromFriendModelId(card.id) ?? card.id}_$currentUserId',
              status: FriendRequestStatus.pending,
            ),
          );
          break;
        case 'outgoing_pending':
          outgoing.add(
            card.copyWith(
              id: '${currentUserId}_${_extractUserIdFromFriendModelId(card.id) ?? card.id}',
              status: FriendRequestStatus.pending,
            ),
          );
          break;
        default:
          accepted.add(card.copyWith(status: FriendRequestStatus.accepted));
      }
    }

    accepted.sort((a, b) {
      int pr(FriendPresence p) {
        switch (p) {
          case FriendPresence.online:
            return 2;
          case FriendPresence.away:
            return 1;
          case FriendPresence.offline:
            return 0;
        }
      }

      final ap = pr(a.presence);
      final bp = pr(b.presence);
      if (ap != bp) {
        return bp.compareTo(ap);
      }
      return a.username.toLowerCase().compareTo(b.username.toLowerCase());
    });

    _friends = accepted;
    _incomingRequests = incoming;
    _outgoingRequests = outgoing;
  }
}

enum FriendRequestSendResult {
  sent,
  alreadySent,
  failed,
}

extension on Friend {
  Friend copyWith({String? id, String? status}) {
    return Friend(
      id: id ?? this.id,
      username: username,
      firebaseUid: firebaseUid,
      status: status ?? this.status,
      requestedById: requestedById,
      requestedToId: requestedToId,
      role: role,
      experience: experience,
      avatarUrl: avatarUrl,
      realName: realName,
      age: age,
      createdAt: createdAt,
      lastSeenAt: lastSeenAt,
      isOnline: isOnline,
      roles: roles,
      mutualFriendsCount: mutualFriendsCount,
      charactersCount: charactersCount,
      gameTabEntryCompleted: gameTabEntryCompleted,
    );
  }
}
