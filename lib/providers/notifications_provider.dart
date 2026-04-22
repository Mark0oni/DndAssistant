import 'package:flutter/foundation.dart';

import '../data/repositories/notification_repository.dart';
import '../domain/models/notification/app_notification_model.dart';

class NotificationsProvider extends ChangeNotifier {
  final NotificationRepository _repo = NotificationRepository();

  bool _hydrated = false;
  bool _loading = false;
  Future<void>? _hydrateFuture;
  List<AppNotification> _items = const [];

  bool get isLoading => _loading;
  bool get isHydrated => _hydrated;
  List<AppNotification> get items => _items;

  int get unreadCount => _items.where((n) => n.isUnread).length;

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
      final loaded = await _repo.load();
      _items = _sortNewestFirst(loaded);
      _hydrated = true;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> applySyncedSnapshot(List<AppNotification> next) async {
    _items = _sortNewestFirst(next);
    _hydrated = true;
    notifyListeners();
    await _repo.save(_items);
  }

  Future<void> add(AppNotification notification) async {
    final next = [notification, ..._items];
    _items = _sortNewestFirst(next);
    notifyListeners();
    await _repo.save(_items);
  }

  Future<void> markAllRead() async {
    if (_items.isEmpty) return;
    _items = _items
        .map((n) => n.isUnread ? n.copyWith(status: AppNotificationStatus.read) : n)
        .toList(growable: false);
    notifyListeners();
    await _repo.save(_items);
  }

  Future<void> markRead(String id) async {
    final idx = _items.indexWhere((n) => n.id == id);
    if (idx < 0) return;
    final current = _items[idx];
    if (!current.isUnread) return;
    final next = [..._items];
    next[idx] = current.copyWith(status: AppNotificationStatus.read);
    _items = next;
    notifyListeners();
    await _repo.save(_items);
  }

  Future<void> clear() async {
    _items = const [];
    notifyListeners();
    await _repo.clear();
  }

  List<AppNotification> _sortNewestFirst(List<AppNotification> items) {
    final next = [...items];
    next.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return next;
  }
}

