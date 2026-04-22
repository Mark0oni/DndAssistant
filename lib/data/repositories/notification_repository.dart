import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/notification/app_notification_model.dart';

/// Репозиторий для работы с уведомлениями.
class NotificationRepository {
  /// Ключ для хранения уведомлений в SharedPreferences.
  static const _prefsKey = 'app_notifications_v1';

  /// Загружает уведомления из SharedPreferences.
  Future<List<AppNotification>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey) ?? '';
    try {
      return AppNotification.decodeList(raw);
    } catch (_) {
      return const [];
    }
  }

  /// Сохраняет уведомления в SharedPreferences.
  Future<void> save(List<AppNotification> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, AppNotification.encodeList(items));
  }

  /// Очищает уведомления из SharedPreferences.
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsKey);
  }
}
