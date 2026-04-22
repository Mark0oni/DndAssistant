import 'dart:async';

import '../domain/models/friend/friend_model.dart';
import '../data/repositories/friend_repository.dart';
import '../core/base_provider.dart';
import '../services/in_app_notifications/in_app_notifications_scheduler.dart';

class FriendProvider extends BaseProvider {
  final FriendRepository _repo = FriendRepository();
  Timer? _autoRefreshTimer;
  bool _autoRefreshStarted = false;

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

  Future<void> loadAll({bool showLoading = true, bool force = false}) async {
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
          if (ap != bp)
            return bp.compareTo(ap); // порядок: онлайн → отошёл → офлайн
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
      InAppNotificationsScheduler.instance.schedule();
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
    if (_isFresh(_lastFetchedAt, maxAge: maxAge)) return;
    await loadAll(showLoading: false, force: true);
  }

  /// Запускает фоновый авто-refresh друзей/заявок.
  /// Нужен для сценария "заявка пришла у другого пользователя без ручного refresh".
  void startAutoRefresh({Duration interval = const Duration(seconds: 8)}) {
    if (_autoRefreshStarted) return;
    _autoRefreshStarted = true;
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = Timer.periodic(interval, (_) {
      loadAll(showLoading: false, force: true);
    });
    loadAll(showLoading: false, force: true);
  }

  /// Останавливает фоновый авто-refresh (например, при logout).
  void stopAutoRefresh() {
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = null;
    _autoRefreshStarted = false;
  }

  Future<bool> sendRequest(String username) async {
    final result = await execute(() async {
      await _repo.sendFriendRequest(username);
      // Мгновенно обновляем UI: входящие могли измениться у другой стороны,
      // а здесь убираем stale-снимок через форс-синхронизацию в фоне.
      notifyListeners();
      await loadAll(showLoading: false, force: true);
      return true;
    });
    return result != null;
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
        ),
        ..._friends,
      ];
    }
    notifyListeners();

    try {
      await _repo.acceptFriendRequest(requestId);
      await loadAll(showLoading: false, force: true);
      return true;
    } catch (e) {
      _incomingRequests = prevIncoming;
      await loadAll(showLoading: false, force: true);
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
      await loadAll(showLoading: false, force: true);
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
      await loadAll(showLoading: false, force: true);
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
      await loadAll(showLoading: false, force: true);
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

  @override
  void dispose() {
    stopAutoRefresh();
    super.dispose();
  }
}
