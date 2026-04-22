/// Константы приложения
class AppConstants {
  AppConstants._();

  // Таймауты
  static const Duration defaultTimeout = Duration(seconds: 15);
  static const Duration snackBarDuration = Duration(seconds: 3);

  // Размеры
  static const double defaultPadding = 16.0;
  static const double defaultBorderRadius = 16.0;
  static const double cardBorderRadius = 20.0;

  // Анимации
  static const Duration defaultAnimationDuration = Duration(milliseconds: 300);

  // Лимиты
  static const int maxUsernameLength = 50;
  static const int minPasswordLength = 10;
  static const int maxAvatarSizeBytes = 1024 * 1024; // 1MB
  /// Допустимый диапазон возраста в профиле (согласован с `AppStrings.ageRange`).
  static const int minUserAge = 13;
  static const int maxUserAge = 120;

  // Пути
  static const String envDevelopment = '.env.development';
  static const String envProduction = '.env.production';
}

