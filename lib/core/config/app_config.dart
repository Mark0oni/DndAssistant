class AppConfig {
  /// Базовый URL API на этапе компиляции (`dart-define`)
  /// 
  /// Примеры передачи константы:
  /// - разработка: `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api` - Android emulаtor
  /// - сборка: `flutter build ... --dart-define=API_BASE_URL=https://localhost:3000/api` - iOS/macOS Simulator
  static const String apiBaseUrl =
      String.fromEnvironment('API_BASE_URL', defaultValue: '');
}
