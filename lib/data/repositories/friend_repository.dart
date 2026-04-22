import '../../domain/models/friend/friend_model.dart';
import '../api/api_service.dart';

/// Репозиторий для работы с друзьями.
class FriendRepository {
  /// Получает список друзей.
  Future<List<Friend>> getFriends() async {
    final list = await ApiService.getFriends();
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => Friend.fromMap(e))
        .toList();
  }

  /// Получает список запросов на дружбу.
  Future<List<Friend>> getFriendRequestsIncoming() async {
    final list = await ApiService.getFriendRequestsIncoming();
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => Friend.fromMap(e))
        .toList();
  }

  /// Получает список запросов на дружбу.
  Future<List<Friend>> getFriendRequestsOutgoing() async {
    final list = await ApiService.getFriendRequestsOutgoing();
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => Friend.fromMap(e))
        .toList();
  }

  /// Отправляет запрос на дружбу.
  Future<void> sendFriendRequest(String username) async {
    await ApiService.sendFriendRequest(username);
  }

  /// Принимает запрос на дружбу.
  Future<void> acceptFriendRequest(String requestId) async {
    await ApiService.acceptFriendRequest(requestId);
  }

  /// Отклоняет запрос на дружбу.
  Future<void> declineFriendRequest(String requestId) async {
    await ApiService.declineFriendRequest(requestId);
  }

  /// Отменяет запрос на дружбу.
  Future<void> cancelFriendRequest(String requestId) async {
    await ApiService.cancelFriendRequest(requestId);
  }

  /// Удаляет друга.
  Future<void> removeFriend(int friendId) async {
    await ApiService.removeFriend(friendId);
  }
}
