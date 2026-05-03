/// Строки экрана настроек
class SettingsTexts {
  SettingsTexts._();

  // Заголовок экрана и тема
  static const String settings = 'Настройки';
  static const String darkTheme = 'Тёмная тема';
  static const String logoutFromAccount = 'Выйти из аккаунта';
  static const String appCopyrightNotice = '© 2026 Сергеев В.А.';

  // Секции: внешний вид и аккаунт (карточки настроек)
  static const String settingsAppearanceTitle = 'Внешний вид';
  static const String settingsAppearanceSubtitle =
      'Тема и оформление приложения';
  static const String settingsAccountTitle = 'Аккаунт';
  static const String settingsAccountSubtitle = 'Выход и управление аккаунтом';
  static const String logoutError = 'Ошибка выхода';
  static const String appVersion = 'Версия приложения';

  // Строки списка настроек (переходы в профиль)
  static const String settingsRowEditProfile = 'Редактировать профиль';
  static const String settingsRowChangePassword = 'Сменить пароль';
  static const String settingsRowManageRoles = 'Настроить роли';
  static const String profileSettingsTitle = 'Настройки профиля';
  static const String profileSettingsSubtitle =
      'Данные аккаунта и безопасность';

  // Подэкран «Настройки профиля»: секции
  static const String profileSettingsInfoTitle = 'Данные профиля';
  static const String profileSettingsInfoSubtitle = 'Имя, возраст и опыт';
  static const String profileSettingsPasswordTitle = 'Пароль';
  static const String profileSettingsPasswordSubtitle =
      'Сменить пароль аккаунта';
  static const String profileSettingsRolesTitle = 'Роли';
  static const String profileSettingsRolesSubtitle = 'Игрок / Мастер';

  /// Toast при попытке открыть роли в настройках до первого входа на вкладку «Игровой стол»
  static const String rolesLockedUntilGameTableToast =
      'Сначала выбери роли на вкладке «Игровой стол».';

  /// Текст блока-заглушки вместо секции ролей в профиле
  static const String rolesLockedUntilGameTableDetail =
      'Роли можно изменить только после первого выбора на вкладке «Игровой стол». Открой вкладку и нажми «К списку кампаний».';
}
