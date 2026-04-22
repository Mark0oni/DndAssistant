import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Хранение токенов доступа и обновления.
class SecureStorage {
  /// Хранилище токенов.
  static final _storage = FlutterSecureStorage(
      aOptions: _getAndroidOptions(), iOptions: _getIOSOptions());

  /// Опции для Android.
  static AndroidOptions _getAndroidOptions() =>
      const AndroidOptions(encryptedSharedPreferences: true);

  /// Опции для iOS.
  static IOSOptions _getIOSOptions() => const IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device);

  /// Сохранение токенов доступа и обновления.
  static Future<void> saveTokens(
      {required String accessToken, required String refreshToken}) async {
    await _storage.write(key: 'access_token', value: accessToken);
    await _storage.write(key: 'refresh_token', value: refreshToken);
  }

  /// Получение токена доступа.
  static Future<String?> getAccessToken() => _storage.read(key: 'access_token');

  /// Получение токена обновления.
  static Future<String?> getRefreshToken() =>
      _storage.read(key: 'refresh_token');

  /// Удаление токенов доступа и обновления.
  static Future<void> removeTokens() async {
    await _storage.delete(key: 'access_token');
    await _storage.delete(key: 'refresh_token');
  }

  /// Удаление всех токенов.
  static Future<void> clearAll() => _storage.deleteAll();
}
