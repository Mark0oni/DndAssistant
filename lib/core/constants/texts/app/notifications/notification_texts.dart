/// Строки экрана уведомлений
class NotificationTexts {
  NotificationTexts._();

  // Панель уведомлений (заголовок, пустое состояние, действия)
  static const String notificationsPanelTitle = 'Уведомления';
  static const String notificationsMarkAllReadTooltip =
      'Отметить все прочитанными';
  static const String notificationsClearAllTooltip = 'Очистить уведомления';
  static const String notificationsEmptyTitle = 'Пока нет уведомлений';
  static const String notificationsEmptySubtitle =
      'Когда произойдут важные события, они появятся здесь';
  static const String notificationsStatusNew = 'Новое';
  static const String notificationsStatusRead = 'Прочитано';
  static const String notificationsBellTooltip = 'Уведомления';

  // Заголовки и шаблоны тел пушей / карточек
  static const String notificationSessionInviteTitle = 'Новое приглашение';
  static const String notificationDmChatTitle = 'Чат';
  static const String notificationGenericUserName = 'Пользователь';
  static const String notificationGenericPlayerName = 'Игрок';
  static const String notificationInviteBodyTemplate =
      '{inviter} приглашает вас в кампанию - {session}';
  static const String notificationInviteActionText =
      'приглашает вас в кампанию';
  static const String notificationChatTitle = 'Новое сообщение';
  static const String notificationChatDmBodyTemplate =
      '{sender} отправил вам сообщение';
  static const String notificationChatCampaignBodyTemplate =
      'Новое сообщение в кампании - {session}';
  static const String notificationChatCampaignPrefix =
      'Новое сообщение в кампании -';
  static const String notificationAdventureFallback = 'кампании';
  static const String notificationOpenChatFailed =
      'Не удалось открыть диалог. Обновите список друзей.';
  static const String notificationUnknownSession = 'Не указано';

  // Предупреждения при частичных данных
  static const String partialDataWarning =
      'Часть данных может быть неактуальной. Потяни вниз или открой экран позже.';
}
