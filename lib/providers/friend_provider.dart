import '../domain/models/friend/friend_model.dart';
import '../data/repositories/friend_repository.dart';
import '../core/base_provider.dart';

class FriendProvider extends BaseProvider {
  final FriendRepository _repo = FriendRepository();

  List<Friend> _friends = [];
  List<Friend> _incomingRequests = [];
  List<Friend> _outgoingRequests = [];

  List<Friend> get friends => _friends;
  List<Friend> get incomingRequests => _incomingRequests;
  List<Friend> get outgoingRequests => _outgoingRequests;

  Future<void> loadAll({bool showLoading = true}) async {
    Future<void> loadData() async {
      try {
        _friends = await _repo.getFriends();
      } catch (_) {}

      try {
        _incomingRequests = await _repo.getFriendRequestsIncoming();
      } catch (_) {}

      try {
        _outgoingRequests = await _repo.getFriendRequestsOutgoing();
      } catch (_) {}

      notifyListeners();
    }

    if (showLoading) {
      await executeWithLoading(loadData);
    } else {
      await loadData();
    }
  }

  Future<bool> sendRequest(String username) async {
    final result = await execute(() async {
      await _repo.sendFriendRequest(username);
      await loadAll(showLoading: false);
      return true;
    });
    return result != null;
  }

  Future<bool> acceptRequest(String requestId) async {
    final result = await execute(() async {
      await _repo.acceptFriendRequest(requestId);
      await loadAll(showLoading: false);
      return true;
    });
    return result != null;
  }

  Future<bool> declineRequest(String requestId) async {
    final result = await execute(() async {
      await _repo.declineFriendRequest(requestId);
      await loadAll(showLoading: false);
      return true;
    });
    return result != null;
  }

  Future<bool> cancelRequest(String requestId) async {
    final result = await execute(() async {
      await _repo.cancelFriendRequest(requestId);
      await loadAll(showLoading: false);
      return true;
    });
    return result != null;
  }

  Future<bool> removeFriend(int friendId) async {
    final result = await execute(() async {
      await _repo.removeFriend(friendId);
      await loadAll(showLoading: false);
      return true;
    });
    return result != null;
  }
}
