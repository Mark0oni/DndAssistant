import 'package:shared_preferences/shared_preferences.dart';

/// Репозиторий для работы с уведомлениями
class NotificationRepository {
  /// Ключ для хранения локального overlay статуса read/unread
  static const _prefsKeyPrefix = 'app_notifications_read_ids_v2';
  static const _legacyPrefsKey = 'app_notifications_read_ids_v1';

  String _scopedKey(int userId) => '${_prefsKeyPrefix}_$userId';

  Future<Set<String>> loadReadIds(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _scopedKey(userId);
    final scopedRaw = prefs.getStringList(key);
    if (scopedRaw != null) {
      return scopedRaw.toSet();
    }
    final legacyRaw = prefs.getStringList(_legacyPrefsKey) ?? const <String>[];
    if (legacyRaw.isNotEmpty) {
      await prefs.setStringList(key, legacyRaw);
    }
    return legacyRaw.toSet();
  }

  Future<void> saveReadIds(int userId, Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_scopedKey(userId), ids.toList(growable: false));
  }

  Future<void> clear(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_scopedKey(userId));
  }
}
