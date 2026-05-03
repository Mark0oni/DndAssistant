/// Строки экрана регистрации
class RegistrationTexts {
  RegistrationTexts._();

  // Валидация полей
  static const String passwordsDoNotMatch = 'Пароли не совпадают';
  static const String realName = 'Реальное имя';
  static const String age = 'Возраст';
  static const String ageRange = 'Возраст должен быть от 13 до 120';
  static const String experience = 'Опыт';
  static const String selectOption = 'Выберите опцию';
  static const String role = 'Роль';
  static const String emailLabel = 'Email *';
  static const String emailRequired = 'Введите email';
  static const String emailInvalid = 'Введите корректный email';
  static const String birthDateLabel = 'Дата рождения *';
  static const String birthDateHint = 'ДД ММ ГГГГ';
  static const String birthDateInvalid = 'Введите корректную дату рождения';
  static const String usernameTaken = 'Логин уже занят';

  // Подсказки к секциям формы (заголовок / подзаголовок)
  static const String passwordLatinRequired =
      'Пароль должен содержать латинские буквы';
  static const String registerPasswordHintTitle = 'Пароль';
  static const String registerPasswordHintSubtitle =
      'Минимум 10 символов и латинские буквы';
  static const String registerExperienceHintTitle = 'Опыт';
  static const String registerExperienceHintSubtitle =
      'Выбери уровень чтобы подобрать темп игры';
  static const String registerRoleHintTitle = 'Роль';
  static const String registerRoleHintSubtitle =
      'Выбери, кем будешь в кампании: мастер или игрок';
}
