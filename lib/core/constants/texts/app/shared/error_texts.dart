/// Строки ошибок
class ErrorTexts {
  ErrorTexts._();

  // Общие и HTTP-коды (показ пользователю)
  static const String errorOccurred =
      'Не удалось выполнить действие. Попробуйте позже.';
  static const String errorHttp400 =
      'Проверьте введённые данные и попробуйте снова.';
  static const String errorHttp401 =
      'Сначала войдите в аккаунт или обновите сессию.';
  static const String errorHttp403 = 'У вас нет прав на это действие.';
  static const String errorHttp404 = 'Запрашиваемые данные не найдены.';
  static const String errorHttp500 =
      'Сервер временно недоступен. Попробуйте через несколько минут.';
  static const String serverError = 'Ошибка сервера';
  static const String unauthorized = 'Не авторизован';
  static const String sessionExpired = 'Сессия истекла';
  static const String invalidToken = 'Недействительный токен';
  static const String methodNotSupported = 'Метод не поддерживается';

  // Сеть и ответ сервера
  static const String noInternetConnection = 'Нет подключения к интернету';
  static const String serverNotResponding = 'Сервер не отвечает';
  static const String invalidServerResponse = 'Неверный ответ сервера';
  static const String failedToLoadOffline =
      'Не удалось загрузить оффлайн данные';
}
