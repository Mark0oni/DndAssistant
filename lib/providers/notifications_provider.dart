import 'package:flutter/foundation.dart';
import 'dart:async';

import '../data/repositories/notification_repository.dart';
import '../data/repositories/read/firestore_notifications_repository.dart';
import '../domain/models/notification/app_notification_model.dart';
import '../domain/models/notification/app_notification_type_model.dart';
import '../services/firebase_chat_auth_service.dart';

class NotificationsProvider extends ChangeNotifier {
  final NotificationRepository _repo = NotificationRepository();
  final FirestoreNotificationsRepository _readRepo =
      FirestoreNotificationsRepository();

  int? _currentUserId;
  bool _hydrated = false;
  bool _loading = false;
  Future<void>? _hydrateFuture;
  Future<void>? _bindFuture;
  StreamSubscription<List<AppNotification>>? _sub;
  Set<String> _readIds = <String>{};
  List<AppNotification> _items = const [];

  bool get isLoading => _loading;
  bool get isHydrated => _hydrated;
  List<AppNotification> get items => _items;

  int get unreadCount => _items.where((n) => n.isUnread).length;

  void setUserId(int? userId) {
    if (_currentUserId == userId) return;
    _currentUserId = userId;
    _sub?.cancel();
    _sub = null;
    _items = const [];
    _loading = false;
    _hydrated = false;
    _hydrateFuture = null;
    _bindFuture = null;
    if (userId == null) {
      notifyListeners();
      return;
    }
    hydrate();
  }

  Future<void> hydrate() async {
    if (_hydrated) return;
    _hydrateFuture ??= _hydrateOnce();
    await _hydrateFuture!;
  }

  Future<void> _hydrateOnce() async {
    if (_hydrated) return;
    _loading = true;
    notifyListeners();
    try {
      if (_currentUserId != null) {
        _readIds = await _repo.loadReadIds(_currentUserId!);
      } else {
        _readIds = <String>{};
      }
      _hydrated = true;
      await _bindStream();
    } catch (_) {
      _hydrated = true;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> applySyncedSnapshot(List<AppNotification> next) async {
    _items = _sortNewestFirst(_applyReadOverlay(next));
    _hydrated = true;
    notifyListeners();
  }

  Future<void> markAllRead() async {
    if (_items.isEmpty) return;
    _readIds = {
      ..._readIds,
      ..._items.map((n) => n.id),
    };
    _items = _sortNewestFirst(_applyReadOverlay(_items));
    notifyListeners();
    final userId = _currentUserId;
    if (userId != null) {
      await _repo.saveReadIds(userId, _readIds);
    }
  }

  Future<void> markRead(String id) async {
    final idx = _items.indexWhere((n) => n.id == id);
    if (idx < 0) return;
    final current = _items[idx];
    if (!current.isUnread) return;
    _readIds = {..._readIds, id};
    final next = [..._items];
    next[idx] = current.copyWith(status: AppNotificationStatus.read);
    _items = _sortNewestFirst(next);
    notifyListeners();
    final userId = _currentUserId;
    if (userId != null) {
      await _repo.saveReadIds(userId, _readIds);
    }
  }

  Future<void> clear() async {
    _items = const [];
    _readIds = <String>{};
    notifyListeners();
    final userId = _currentUserId;
    if (userId != null) {
      await _repo.clear(userId);
    }
  }

  List<AppNotification> _sortNewestFirst(List<AppNotification> items) {
    final next = [...items];
    next.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return next;
  }

  Future<void> _bindStream() async {
    final userId = _currentUserId;
    if (userId == null) return;
    if (_bindFuture != null) {
      await _bindFuture!;
      return;
    }

    _bindFuture = () async {
      await _sub?.cancel();
      _sub = null;
      await FirebaseChatAuthService.instance.startIfNeeded(expectedUserId: userId);
      if (_currentUserId != userId) return;
      _sub = _readRepo.watchNotifications(userId: userId).listen(
        (items) {
          _items = _sortNewestFirst(_applyReadOverlay(items));
          notifyListeners();
        },
        onError: (_) {},
      );
    }();

    try {
      await _bindFuture!;
    } finally {
      _bindFuture = null;
    }
  }

  List<AppNotification> _applyReadOverlay(List<AppNotification> items) {
    return items
        .map((n) {
          if (n.type == AppNotificationType.chatMessage) {
            final unreadCount = int.tryParse(n.data['message_count'] ?? '0') ?? 0;
            if (unreadCount > 0) return n.copyWith(status: AppNotificationStatus.unread);
          }
          return _readIds.contains(n.id)
              ? n.copyWith(status: AppNotificationStatus.read)
              : n;
        })
        .toList(growable: false);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

