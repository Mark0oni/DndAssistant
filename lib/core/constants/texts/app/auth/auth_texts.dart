/// Строки экрана входа аутентификации
class AuthTexts {
  /// Конструктор для предотвращения создания экземпляра класса
  AuthTexts._();

  // Вход: заголовки, поля, ссылки
  static const String loginTitle = 'Вход';
  static const String login = 'Войти';
  static const String registration = 'Регистрация';
  static const String username = 'Имя пользователя';
  static const String password = 'Пароль';
  static const String confirmPassword = 'Подтвердите пароль';
  static const String enterUsername = 'Введите имя пользователя';
  static const String enterPassword = 'Введите пароль';
  static const String forgotPassword = 'Забыли пароль?';

  // Восстановление пароля / доступа
  static const String forgotPasswordTitle = 'Восстановление пароля';
  static const String forgotAccessTitle = 'Восстановление доступа';
  static const String forgotAccessSubtitle =
      'Введи email, получи токен и задай новый пароль';
  static const String forgotCheckEmailButton = 'Проверить почту';
  static const String forgotEmailNotFound =
      'Пользователь с таким email не найден';
  static const String forgotEmailVerified =
      'Email подтвержден, можете ввести новый пароль';
  static const String forgotResetTokenMissing = 'Сначала проверьте email';
  static const String forgotPasswordHintTitle = 'Новый пароль';
  static const String forgotPasswordHintSubtitle =
      'Введи новый пароль минимум 10 символов и латинские буквы';
  static const String requestResetToken = 'Запросить токен сброса';
  static const String saveNewPassword = 'Сохранить новый пароль';
  static const String forgotPasswordSubtitle =
      'Укажите логин аккаунта. Если сервер выдаёт одноразовый токен (режим разработки), далее откроется форма нового пароля.';
  static const String resetPasswordTitle = 'Новый пароль';
  static const String resetTokenLabel = 'Код сброса';
  static const String resetTokenHint =
      'Вставьте код, полученный после запроса восстановления';
  static const String passwordResetRequestSent =
      'Запрос принят. Если аккаунт существует, следуйте инструкциям.';
  static const String passwordResetSuccess = 'Пароль обновлён. Войдите снова.';
  static const String haveResetCode = 'У меня есть код сброса';
  static const String minPasswordLength =
      'Минимальная длина пароля: 10 символов';

  // Регистрация (общие строки на потоках входа)
  static const String register = 'Регистрация';
  static const String registerTitle = 'Регистрация';
  static const String registerSubtitle =
      'Давай шаг за шагом настроим профиль для кампаний';
}
