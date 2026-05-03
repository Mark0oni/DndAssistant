/// Строки экрана списка сессий
class SessionUiTexts {
  SessionUiTexts._();

  // Приглашение друзей в кампанию
  static const String selectFriendsToInvite = 'Выберите друзей для приглашения';
  static const String friendsInviteListHint =
      'Нажмите по строке друга, чтобы добавить или убрать из приглашения';
  static const String noFriendsToInvite = 'Нет друзей для приглашения';
  static const String addFriendsToInvite = 'Добавьте друзей';
  static const String sessionChatRoleLevelTitle = 'Роль и уровень в чате';
  static const String sessionChatRoleLevelSubtitle =
      'Показывать роль и уровень у каждого сообщения в чате кампании';

  // Ограничения по ролям, коды кампании, удаление
  static const String unavailable = 'Недоступно';
  static const String onlyMastersCanCreate =
      'Только мастера могут создавать кампании';
  static const String onlyMasterCanCreate =
      'Только мастер может создавать кампании';
  static const String deleteSessionQuestion =
      'Вы уверены, что хотите удалить кампанию "{name}"?';
  static const String deleteSessionConfirmTitle = 'Удалить кампанию «{name}»?';
  static const String sessionDeleted = 'Кампания удалена';
  static const String leaveSessionConfirmTitle = 'Покинуть кампанию «{name}»?';
  static const String sessionLeft = 'Вы покинули кампанию';
  static const String invitationCodeCopied = 'Код приглашения скопирован';
  static const String public = 'Публичная';
  static const String private = 'Приватная';
  static const String inviteCodeTooltip = 'Код приглашения';

  // Вход по коду, исключение из кампании
  static const String noParticipants = 'Участников пока нет';
  static const String joinByCodeTitle = 'Присоединиться по коду';
  static const String enterInviteCode = 'Введите код приглашения';
  static const String enterSessionCode = 'Введите код кампании';
  static const String participantRemovedFromSession =
      'Участник {name} удалён из кампании';
  static const String kickedFromSession = 'Вас выгнали из кампании';

  // Лобби: персонаж, готовность, участники
  static const String lobbyTitle = 'Лобби';
  static const String lobbyReadyRequiresCharacter =
      'Сначала выберите персонажа';
  static const String participantRemoveFailed =
      'Не удалось удалить участника из кампании';
  static const String participantRemoveGenericError =
      'Ошибка при удалении участника';
  static const String removeParticipantDialogTitle = 'Удалить участника';
  static const String removeParticipantDialogSubtitle =
      'Выберите игрока для удаления из кампании';
  static const String removeParticipantConfirmTitle =
      'Удалить {name} из кампании?';
  static const String noRemovableParticipantsMessage =
      'Нет участников для удаления';
  static const String removeParticipantFromSessionToolbarTooltip =
      'Удалить участника';
  static const String characterSelectedForSession = 'Персонаж выбран';
  static const String characterNotSelectedForSession = 'Персонаж не выбран';
  /// Пилюля в лобби: слот персонажа пуст
  static const String lobbyCharacterPillNotSelected = 'Не выбран';
  static const String characterNotFound = 'Персонаж не найден';
  static const String participants = 'Участники';
  static const String changeCharacterTitle = 'Изменить персонажа';
  static const String changeCharacterConfirm =
      'Вы уверены, что хотите изменить персонажа?';
  static const String characterLoadError = 'Ошибка загрузки персонажа';
  static const String enterCode = 'Войти';
  static const String enterSessionCodePlaceholder = 'Введите код кампании';
  static const String inviteCodeLabel = 'Код приглашения';

  static const String sessionJoinBlockedActive =
      'Кампания уже запущена. Присоединение недоступно.';
  static const String inviteDeclinedSuccess = 'Приглашение отклонено';
  static const String sessionStatusScheduled = 'Запланирована';
  static const String sessionStatusRunning = 'Запущена';
  static const String sessionJoinButtonRunning = 'Запущена';
  static const String participantsSlotsLabel = '{current}/{max} участников';

  // Карточка кампании в списке
  /// Карточка кампании в списке: компактное «N/max игроков» справа в шапке
  static const String sessionTilePlayersCountCompact =
      '{current}/{max} игроков';

  /// Подпись к блоку мастера на карточке кампании в списках
  static const String sessionTileCampaignAuthorLabel = 'Мастер кампании';

  static const String lobbyPlayersLimitTitle = 'Лимит игроков';
  static const String lobbyPlayersLimitSubtitle =
      'Мастер может ограничить количество игроков';
  static const String lobbyPlayersMaxLabel = 'Максимум игроков: {max}';
  static const String lobbyStartSessionFailed = 'Не удалось запустить кампанию';
  static const String lobbyGameAlreadyRunning = 'Игра уже идёт';

  static const String lobbyStreamPermissionHint =
      'Не удалось подключиться к потоку кампании. Загружаем участников через резервный канал.';

  // Чат кампании: отправка листа персонажа
  static const String chatSelectCharacterTitle = 'Отправить персонажа';
  static const String chatSelectCharacterSubtitle =
      'Выберите лист персонажа для отправки в чат';
  static const String chatNoCharactersYet = 'У вас пока нет персонажей';

  // Кнопки лобби (готовность, персонаж)
  static const String lobbyReadyButton = 'Готов';
  static const String lobbyNotReadyButton = 'Не готов';
  static const String lobbyPrepareButton = 'Приготовиться';
  static const String lobbySelectCharacterButton = 'Выбрать персонажа';
  static const String lobbyChangeCharacterButton = 'Изменить персонажа';
  static const String kickParticipantTooltip = 'Выгнать участника';

  // Экран добавления участников (друзья)
  static const String addParticipantsTitle = 'Добавление участников';
  static const String addParticipantsFromFriendsTitle = 'Добавить из друзей';
  static const String addParticipantsFromFriendsSubtitle =
      'Пригласите друзей в кампанию и дождитесь их принятия приглашения';

  /// Блок на экране «Добавление участников»
  static const String addParticipantsBlockFriendsTitle = 'Участники из друзей';
  static const String addParticipantsBlockFriendsSubtitle =
      'Пригласите друзей в эту кампанию';

  /// Подзаголовок в шапке кампании в лобби, если описание пустое
  static const String lobbyCampaignDescriptionEmpty =
      'Описание кампании пока не заполнено';

  /// Подпись владельца персонажа на карточке участника (как в профиле)
  static const String lobbyParticipantCharacterOwner = 'Владелец: {name}';

  // Лимит числа игроков (мастер)
  static const String lobbyPlayersLimitButtonLabel = 'Лимит игроков: {max}';
  static const String lobbyMasterChangedPlayerCap =
      'Мастер изменил лимит игроков: {max}';
  static const String lobbySavePlayerCapFailed =
      'Не удалось сохранить лимит игроков';

  // Журнал кампании: относительное время записей
  /// Время записи журнала (относительные подписи)
  static const String journalTimeToday = 'Сегодня в {time}';
  static const String journalTimeYesterday = 'Вчера в {time}';
  static const String journalTimeDaysAgo = '{count} дн. назад';

  // Лобби: секции и подписи участников
  /// Лобби: секции в духе экрана «Профиль»
  static const String lobbyReadinessSectionTitle = 'Готовность к игре';
  static const String lobbyPlaySectionTitle = 'Экран кампании';
  static const String lobbyViewCharacterSheet = 'Посмотреть лист';
  static const String lobbyParticipantActive = 'Активен';
  static const String lobbyParticipantInactive = 'Неактивен';

  // Экран активной кампании: режимы (повествование / действия / битва)
  /// Режимы активной игры (для переключателя в экране кампании)
  static const String interactionNarration = 'Повествование';
  static const String interactionActions = 'Действия';

  // Остановка активной кампании
  /// Остановка кампании (до следующего запуска)
  static const String stopSessionButton = 'Остановить игру';

  // Режим действий: поле заметок игрока / мастера
  /// Режим действий: заметки
  static const String actionComposerHintPlayerNote =
      'Заметка игрока: что вы делаете или предлагаете?';
  static const String actionComposerHintMasterNote =
      'Заметка мастера: описание сцены или решения';
  static const String systemPlayerNote = 'Заметка игрока: {note}';
  static const String systemMasterNote = 'Заметка мастера: {note}';

  /// Блок отправки заметки в журнал кампании (бывший «режим действий» на игровом столе)
  static const String journalCampaignNoteSectionTitle = 'Текстовая заметка';
  static const String journalCampaignNoteSectionSubtitle =
      'Запись появится в журнале и в системной ленте чата кампании';
}
