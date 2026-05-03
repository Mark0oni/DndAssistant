/// Строки экрана списка сессий
class SessionTexts {
  SessionTexts._();

  // Пустые состояния списка кампаний
  static const String noSessions = 'Нет своих кампаний';
  static const String createFirstSession = 'Создай свою первую кампанию';
  static const String notInvitedToSessions = 'Приглашений пока нет';

  /// Экран списка кампаний: секции
  static const String createdCampaignsSectionTitle = 'Ваши кампании';
  static const String availableCampaignsSectionTitle = 'Доступные кампании';

  /// Подзаголовки секций: что делать на этом экране (до 2 строк в UI)
  static const String yourCampaignsSectionHint =
      'Создай кампанию через "+" или открой созданную';
  static const String availableCampaignsSectionHint =
      'Жди приглашение или войди по коду';
  static const String joinByCode = 'Присоединиться по коду';

  // Создание кампании: заголовки и поля формы
  static const String createSessionTitle = 'Создание кампании';
  static const String createSessionSubtitle =
      'Придумай название и опиши о чем будет кампания';
  static const String sessionName = 'Название кампании';
  static const String enterSessionName = 'Введите название кампании';
  static const String sessionDescription = 'Описание';
  static const String sessionDescriptionHint =
      'Описание кампании (необязательно)';
  static const String publicSession = 'Публичная кампания';
  static const String allowJoinByCode = 'Разрешить присоединение по коду';
  static const String inviteFriends = 'Пригласить друзей';
  static const String createSession = 'Создать кампанию';
  static const String sessionCreated = 'Кампания создана';
  static const String sessionCreatedSuccess = 'Кампания успешно создана';
  static const String sessionCreationError = 'Ошибка создания кампании';
  static const String privateSessionNeedsFriendInvite =
      'Приватная кампания: выберите хотя бы одного друга для приглашения или разрешите вход по коду';

  // Действия с кампанией (покинуть, удалить, код)
  static const String deleteSession = 'Удалить';
  static const String leaveSession = 'Покинуть';
  static const String inviteCode = 'Код приглашения';
  static const String join = 'Присоединиться';
  static const String sessionJoinedSuccess =
      'Вы успешно присоединились к кампании';
  static const String sessionJoinFailed =
      'Не удалось присоединиться к кампании';

  /// Список кампаний: открыть лобби без нажатия по всей карточке
  static const String openLobbyButton = 'В лобби';
}
