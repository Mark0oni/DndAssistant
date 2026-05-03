/// Строки UI
class UiTexts {
  UiTexts._();

  // Тосты (заголовки по типу)
  static const String toastSuccessTitle = 'Готово';
  static const String toastErrorTitle = 'Ошибка';
  static const String toastWarningTitle = 'Внимание';
  static const String toastInfoTitle = 'Сообщение';
  static const String numericPickerSubtitle = 'Выберите значение';
  static const String numericRange = 'Диапазон: {min} – {max}';

  // Диалоги и общие подписи
  static const String dialogDone = 'Готово';
  static const String roleRequired = 'Роль обязательна';
  static const String imageTooLarge = 'Изображение слишком большое';
  static const String imageTooLargeAfterProcessing =
      'Изображение слишком большое после обработки';
  static const String cannotSelectCharacter = 'Не удалось выбрать персонажа';
  static const String lightTheme = 'Светлая тема';
  static const String appName = 'D&D Assistant';
  static const String appDescription = 'Помощник для Dungeons & Dragons';

  // Валидация и сообщения об ошибках форм
  static const String errorPrefix = 'Ошибка:';
  static const String usernameCannotBeEmpty =
      'Имя пользователя не может быть пустым';
  static const String save = 'Сохранить';
  static const String requestSent = 'Заявка отправлена';
  static const String requestAccepted = 'Заявка принята';
  static const String requestDeclined = 'Заявка отклонена';
  static const String requestCancelled = 'Заявка отменена';
  static const String enterOldPassword = 'Введите старый пароль';
  static const String enterNewPassword = 'Введите новый пароль';
  static const String newPasswordMinLength =
      'Новый пароль должен содержать минимум 10 символов';
  static const String repeatNewPassword = 'Повторите новый пароль';
  static const String passwordsDoNotMatchError = 'Новые пароли не совпадают';
  static const String passwordChangeError = 'Ошибка при смене пароля';
  static const String newPasswordMustDifferFromOld =
      'Новый пароль должен отличаться от текущего';
  static const String ageMustBeInteger = 'Возраст укажите целым числом';
  static const String deleteQuestion = 'Удалить?';
  static const String deleteCharacterQuestion = 'Удалить "{name}"?';
  static const String saveError = 'Ошибка сохранения:';
  static const String saveErrorPrefix = 'Ошибка сохранения:';

  // Подтверждения удаления и действий
  static const String unavailableTitle = 'Недоступно';
  static const String deleteItemQuestion = 'Удалить предмет?';
  static const String deleteEquipmentItemConfirm = 'Удалить «{item}»?';
  static const String deleteFromFriendsQuestion = 'Удалить из друзей?';
  static const String deleteAction = 'Удалить';
  static const String addTooltip = 'Добавить';
  static const String joinByCodeTooltip = 'Войти по коду';

  // Подсказки к кнопкам (tooltips)
  static const String editProfileTooltip = 'Редактировать профиль';
  static const String standardArrayTooltip = 'Стандартный массив';
  static const String roll4d6Tooltip = '4d6 (бросить)';

  // Смена пароля: подписи полей
  static const String oldPasswordLabel = 'Старый пароль';
  static const String newPasswordLabel = 'Новый пароль';
  static const String repeatPasswordLabel = 'Повторить пароль';
  static const String usernameLabel = 'Имя пользователя';
  static const String requiresConcentration = 'Требуется концентрация';
  static const String ritual = 'Ритуал';

  // Роли на игровом столе (редактирование в профиле)
  static const String cannotRemoveLastRole =
      'Нельзя убрать последнюю роль. У вас должна быть хотя бы одна роль.';
  static const String roleUpdateError =
      'Не удалось изменить роль. Попробуйте снова.';
  static const String roleAdded = 'Роль "{role}" добавлена';
  static const String roleRemoved = 'Роль "{role}" удалена';
}
