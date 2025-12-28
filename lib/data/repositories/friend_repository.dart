import '../../domain/models/friend/friend_model.dart';
import '../api/api_service.dart';

class FriendRepository {
  Future<List<Friend>> getFriends() async {
    final list = await ApiService.getFriends();
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => Friend.fromMap(e))
        .toList();
  }

  Future<List<Friend>> getFriendRequestsIncoming() async {
    final list = await ApiService.getFriendRequestsIncoming();
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => Friend.fromMap(e))
        .toList();
  }

  Future<List<Friend>> getFriendRequestsOutgoing() async {
    final list = await ApiService.getFriendRequestsOutgoing();
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => Friend.fromMap(e))
        .toList();
  }

  Future<void> sendFriendRequest(String username) async {
    await ApiService.sendFriendRequest(username);
  }

  Future<void> acceptFriendRequest(String requestId) async {
    await ApiService.acceptFriendRequest(requestId);
  }

  Future<void> declineFriendRequest(String requestId) async {
    await ApiService.declineFriendRequest(requestId);
  }

  Future<void> cancelFriendRequest(String requestId) async {
    await ApiService.cancelFriendRequest(requestId);
  }

  Future<void> removeFriend(int friendId) async {
    await ApiService.removeFriend(friendId);
  }
}
