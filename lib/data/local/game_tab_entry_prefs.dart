import 'package:shared_preferences/shared_preferences.dart';

/// Локальные флаги экрана входа на вкладку «Кампании»
/// 
/// Хранит, проходил ли пользователь первичную настройку и учитывал ли блок про справочник
/// Ключи привязаны к [userId], чтобы при смене аккаунта снова показывать сценарий
class GameTabEntryPrefs {
  GameTabEntryPrefs._();

  static String _completedKey(int userId) =>
      'game_tab.entry.completed.v2.$userId';

  static String _beginnerOfferDismissedKey(int userId) =>
      'game_tab.entry.beginner_offer.dismissed.v2.$userId';

  /// Завершён ли первый экран выбора роли (показывать только список кампаний)
  static Future<bool> isEntryCompleted(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_completedKey(userId)) ?? false;
  }

  static Future<void> setEntryCompleted(int userId, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_completedKey(userId), value);
  }

  /// Пользователь закрыл или принял блок про справочник для новичков
  static Future<bool> isBeginnerOfferDismissed(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_beginnerOfferDismissedKey(userId)) ?? false;
  }

  static Future<void> setBeginnerOfferDismissed(int userId, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_beginnerOfferDismissedKey(userId), value);
  }
}
