/// Строковые константы приложения
class AppStrings {
  AppStrings._();

  // Общие
  static const String cancel = 'Отмена';
  static const String ok = 'ОК';
  static const String delete = 'Удалить';
  static const String edit = 'Редактировать';
  static const String add = 'Добавить';
  static const String send = 'Отправить';
  static const String error = 'Ошибка';
  static const String retry = 'Повторить';
  static const String selected = 'Выбрано';
  static const String clear = 'Очистить';
  static const String dash = '—';
  static const String max = 'Макс';
  static const String used = 'Использовано';
  static const String bonus = 'Бонус';
  static const String ability = 'Характеристика';

  // Навигация
  static const String home = 'Главная';
  static const String game = 'Игра';
  static const String reference = 'Справочник';
  static const String ai = 'ИИ';
  static const String settings = 'Настройки';

  // Авторизация
  static const String loginTitle = 'Вход';
  static const String login = 'Войти';
  static const String registration = 'Регистрация';
  static const String username = 'Имя пользователя';
  static const String password = 'Пароль';
  static const String confirmPassword = 'Подтвердите пароль';
  static const String enterUsername = 'Введите имя пользователя';
  static const String enterPassword = 'Введите пароль';
  static const String minPasswordLength =
      'Минимальная длина пароля: 6 символов';

  // Опыт и роли
  static const String beginner = 'Новичок';
  static const String intermediate = 'Опытный';
  static const String veteran = 'Ветеран';
  static const String masterExperience = 'Мастер';
  static const String player = 'Игрок';
  static const String master = 'Мастер';

  // Персонажи
  static const String noCharactersMessage = 'У вас пока нет персонажей';
  static const String createFirstCharacter = 'Создайте первого персонажа';
  static const String characterInfo = 'Информация о персонаже';
  static const String level = 'Уровень';
  static const String proficiencyBonus = 'Бонус мастерства';
  static const String background = 'Предыстория';
  static const String alignment = 'Мировоззрение';
  static const String passivePerception = 'пасс. внимательность';
  static const String armorClass = 'Класс доспеха';
  static const String speed = 'Скорость';
  static const String hitPoints = 'Очки здоровья';
  static const String hitDice = 'Кости хитов';
  static const String abilities = 'Характеристики';
  static const String savingThrows = 'Спасброски';
  static const String conditions = 'Состояния';
  static const String overview = 'Обзор';
  static const String skills = 'Навыки';
  static const String skillsSubtitle = 'Управление навыками персонажа';
  static const String attacks = 'Атаки';
  static const String attacksSubtitle = 'Управление атаками';
  static const String magic = 'Магия';
  static const String magicSubtitle = 'Заклинания и магические способности';
  static const String inventory = 'Инвентарь';
  static const String inventorySubtitle = 'Предметы и деньги';
  static const String addMoney = 'Добавить деньги';
  static const String addItem = 'Добавить предмет';
  static const String allowedRange = 'Допустимый диапазон: 8-15';
  static const String proficiency = 'Владение';
  static const String expertise = 'Экспертиза';
  static const String maxHp = 'Максимальные ОЗ';
  static const String currentHp = 'Текущие ОЗ';
  static const String armorClassFull = 'Класс доспеха (КД)';
  static const String hitDiceUsed = 'Использованные кости хитов';
  static const String spellSlotsLevel = 'Ячейки заклинаний уровня';
  static const String spellLevel = 'Уровень заклинания';
  static const String spellcastingAbility = 'Характеристика заклинаний';
  static const String spellModifier = 'Модификатор заклинаний';
  static const String spellAttack = 'Атака заклинанием';

  // Характеристики
  static const String strength = 'Сила';
  static const String dexterity = 'Ловкость';
  static const String constitution = 'Телосложение';
  static const String intelligence = 'Интеллект';
  static const String wisdom = 'Мудрость';
  static const String charisma = 'Харизма';

  // Сессии
  static const String noSessions = 'У вас пока нет сессий';
  static const String createFirstSession = 'Создайте первую сессию';
  static const String notInvitedToSessions = 'Вас не пригласили в сессию';
  static const String joinByCode = 'Присоединиться по коду';
  static const String createSessionTitle = 'Создание сессии';
  static const String createSessionSubtitle = 'Создайте новую игровую сессию';
  static const String sessionName = 'Название сессии';
  static const String enterSessionName = 'Введите название сессии';
  static const String sessionDescription = 'Описание';
  static const String sessionDescriptionHint =
      'Описание сессии (необязательно)';
  static const String publicSession = 'Публичная сессия';
  static const String allowJoinByCode = 'Разрешить присоединение по коду';
  static const String inviteFriends = 'Пригласить друзей';
  static const String selectFriendsToInvite = 'Выберите друзей для приглашения';
  static const String noFriendsToInvite = 'Нет друзей для приглашения';
  static const String addFriendsToInvite =
      'Добавьте друзей, чтобы пригласить их';
  static const String createSession = 'Создать сессию';
  static const String sessionCreated = 'Сессия создана';
  static const String sessionCreatedSuccess = 'Сессия успешно создана';
  static const String sessionCreationError = 'Ошибка создания сессии';
  static const String unavailable = 'Недоступно';
  static const String onlyMastersCanCreate =
      'Только мастера могут создавать сессии';
  static const String onlyMasterCanCreate =
      'Только мастер может создавать сессии';
  static const String deleteSession = 'Удалить сессию';
  static const String deleteSessionQuestion =
      'Вы уверены, что хотите удалить сессию "{name}"?';
  static const String sessionDeleted = 'Сессия удалена';
  static const String leaveSession = 'Покинуть сессию';
  static const String leaveSessionQuestion =
      'Вы уверены, что хотите покинуть сессию "{name}"?';
  static const String sessionLeft = 'Вы покинули сессию';
  static const String invitationCodeCopied = 'Код приглашения скопирован';
  static const String public = 'Публичная';
  static const String private = 'Приватная';
  static const String inviteCodeTooltip = 'Код приглашения';
  static const String deleteSessionTooltip = 'Удалить сессию';
  static const String noParticipants = 'Нет участников';
  static const String participant = 'участник';
  static const String participants2 = 'участника';
  static const String participants5 = 'участников';
  static const String joinByCodeTitle = 'Присоединиться по коду';
  static const String enterInviteCode = 'Введите код приглашения';
  static const String inviteCode = 'Код приглашения';
  static const String enterSessionCode = 'Введите код сессии';
  static const String join = 'Присоединиться';
  static const String sessionJoinedSuccess =
      'Вы успешно присоединились к сессии';
  static const String sessionJoinFailed = 'Не удалось присоединиться к сессии';
  static const String characterNotFound = 'Персонаж не найден';

  // Друзья
  static const String friend = 'Друг';
  static const String friendSingular = 'друг';
  static const String friends2 = 'друга';
  static const String friends5 = 'друзей';
  static const String accept = 'Принять';
  static const String decline = 'Отклонить';
  static const String accepted = 'Принято';
  static const String declined = 'Отклонено';
  static const String friendRequestAccepted = 'Запрос в друзья принят';
  static const String friendRequestRejected = 'Запрос в друзья отклонён';
  static const String friendRequestCancelled = 'Запрос в друзья отменён';

  // Справочник
  static const String spells = 'Заклинания';
  static const String monsters = 'Монстры';
  static const String searchSpells = 'Поиск заклинаний';
  static const String searchMonsters = 'Поиск монстров';
  static const String nothingFound = 'Ничего не найдено';
  static const String castingTime = 'Время накладывания';
  static const String range = 'Дистанция';
  static const String components = 'Компоненты';
  static const String material = 'Материал';
  static const String duration = 'Длительность';
  static const String atHigherLevels = 'На higher levels';

  // ИИ
  static const String aiGreeting =
      'Привет! Я ваш помощник по D&D. Чем могу помочь?';
  static const String apiKeyNotFound = 'API ключ не найден';
  static const String noAiResponse = 'Нет ответа от ИИ';
  static const String aiRequestError = 'Ошибка запроса к ИИ';

  // Ошибки
  static const String errorOccurred = 'Произошла ошибка';
  static const String serverError = 'Ошибка сервера';
  static const String unauthorized = 'Не авторизован';
  static const String sessionExpired = 'Сессия истекла';
  static const String invalidToken = 'Недействительный токен';
  static const String methodNotSupported = 'Метод не поддерживается';
  static const String noInternetConnection = 'Нет подключения к интернету';
  static const String serverNotResponding = 'Сервер не отвечает';
  static const String invalidServerResponse = 'Неверный ответ сервера';
  static const String failedToLoadOffline =
      'Не удалось загрузить оффлайн данные';

  // Настройки
  static const String darkTheme = 'Тёмная тема';
  static const String logoutFromAccount = 'Выйти из аккаунта';
  static const String logoutFromAccountDescription =
      'Вы уверены, что хотите выйти из аккаунта?';
  static const String logoutError = 'Ошибка выхода';
  static const String appVersion = 'Версия приложения';
  static const String roleRequired = 'Роль обязательна';
  static const String imageTooLarge = 'Изображение слишком большое';
  static const String imageTooLargeAfterProcessing =
      'Изображение слишком большое после обработки';
  static const String register = 'Регистрация';
  static const String execute = 'Выполнить';
  static const String resetContext = 'Сбросить контекст';
  static const String cannotSelectCharacter = 'Не удалось выбрать персонажа';

  // Регистрация
  static const String passwordsDoNotMatch = 'Пароли не совпадают';
  static const String realName = 'Реальное имя';
  static const String age = 'Возраст';
  static const String ageRange = 'Возраст должен быть от 13 до 120';
  static const String experience = 'Опыт';
  static const String selectOption = 'Выберите опцию';
  static const String role = 'Роль';

  // Сессии детали
  static const String sessionLoadError = 'Ошибка загрузки сессии';
  static const String addNpcMonster = 'Добавить NPC/Монстра';
  static const String participants = 'Участники';
  static const String addNpcOrMonsters = 'Добавить NPC или монстров';
  static const String waitingParticipants = 'Ожидающие участники';
  static const String noActiveParticipants = 'Нет активных участников';
  static const String playersMustSelectCharacters =
      'Игроки должны выбрать персонажей';
  static const String selectCharacterToParticipate =
      'Выберите персонажа для участия';
  static const String nextTurn = 'Следующий ход';
  static const String changeCharacterTitle = 'Изменить персонажа';
  static const String changeCharacterConfirm =
      'Вы уверены, что хотите изменить персонажа?';
  static const String yesChange = 'Да, изменить';
  static const String characterLoadError = 'Ошибка загрузки персонажа';

  // Друзья
  static const String friends = 'Друзья';
  static const String noFriends = 'Нет друзей';
  static const String pending = 'Ожидание';
  static const String unknown = 'Неизвестно';
  static const String avatarUpdated = 'Аватар обновлён';
  static const String changeRole = 'Изменить роль';
  static const String editProfile = 'Редактировать профиль';
  static const String addFriend = 'Добавить друга';
  static const String enterFriendLogin = 'Введите логин друга';
  static const String friendLogin = 'Логин друга';

  // Раунды
  static const String round = 'Раунд';
  static const String currentTurn = 'Текущий ход';

  // Лобби
  static const String lobby = 'Лобби';
  static const String lobbySubtitle = 'Подготовка к игре';
  static const String ready = 'Готов';
  static const String notReady = 'Не готов';
  static const String markAsReady = 'Отметить как готов';
  static const String markAsNotReady = 'Отметить как не готов';
  static const String startGame = 'Начать игру';
  static const String allPlayersReady = 'Все игроки готовы';
  static const String waitingForPlayers = 'Ожидание игроков';
  static const String cannotStartGame = 'Не все игроки готовы';

  // Чат
  static const String chat = 'Чат';
  static const String enterMessage = 'Введите сообщение...';
  static const String sendMessage = 'Отправить';
  static const String noMessages = 'Нет сообщений';
  static const String systemMessage = 'Системное сообщение';
  static const String diceRoll = 'Бросок кубика';

  // Бой
  static const String combat = 'Бой';
  static const String combatMode = 'Режим боя';
  static const String endCombat = 'Завершить бой';
  static const String endCombatQuestion = 'Завершить текущий бой?';

  // Журнал
  static const String journal = 'Журнал';
  static const String journalSubtitle = 'История игровых сессий';
  static const String createJournalEntry = 'Создать запись';
  static const String journalEntryTitle = 'Заголовок';
  static const String enterJournalTitle = 'Введите заголовок';
  static const String journalEntryDescription = 'Описание';
  static const String enterJournalDescription = 'Введите описание';
  static const String journalEntryLoot = 'Лут / Итоги';
  static const String enterJournalLoot =
      'Введите лут или итоги (необязательно)';
  static const String noJournalEntries = 'Нет записей в журнале';
  static const String createFirstJournalEntry = 'Создайте первую запись';

  // Участники
  static const String addParticipantTitle = 'Добавить участника';
  static const String npc = 'NPC';
  static const String monster = 'Монстр';
  static const String selectMonster = 'Выберите монстра';
  static const String npcName = 'Имя NPC';
  static const String enterNpcName = 'Введите имя NPC';
  static const String hp = 'ОЗ';
  static const String ac = 'КД';
  static const String initiative = 'Инициатива';
  static const String enterName = 'Введите имя';

  // Выбор персонажа
  static const String selectCharacter = 'Выбрать персонажа';
  static const String selectCharacterForSession =
      'Выберите персонажа для сессии';
  static const String choose = 'Выбрать';
  static const String noCharacters = 'Нет персонажей';
  static const String createCharacterInSection =
      'Создайте персонажа в разделе Профиль';

  // Приветствие
  static const String lightTheme = 'Светлая тема';
  static const String appName = 'DnD Assistant';
  static const String appDescription = 'Помощник для игры в Dungeons & Dragons';

  // ИИ
  static const String aiError = 'Ошибка ИИ';
  static const String askQuestion = 'Задать вопрос';

  // Ход
  static const String turn = 'Ход';
  static const String action = 'Действие';
  static const String describeAction = 'Опишите действие';

  // Сообщения об ошибках и успехе
  static const String errorPrefix = 'Ошибка:';
  static const String profileUpdateError = 'Ошибка при обновлении профиля';
  static const String profileUpdated = 'Профиль обновлен';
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
      'Новый пароль должен содержать минимум 6 символов';
  static const String repeatNewPassword = 'Повторите новый пароль';
  static const String passwordsDoNotMatchError = 'Новые пароли не совпадают';
  static const String passwordChangeError = 'Ошибка при смене пароля';
  static const String deleteQuestion = 'Удалить?';
  static const String deleteCharacterQuestion = 'Удалить "{name}"?';
  static const String deleteSessionQuestionShort = 'Удалить "{name}"?';
  static const String sessionDeletedMessage = 'Сессия удалена';
  static const String inviteCodeCopied =
      'Код приглашения скопирован в буфер обмена';
  static const String friendRemoved = '{name} удален из друзей';
  static const String userRemovedFromFriends = 'Пользователь удален из друзей';
  static const String saveError = 'Ошибка сохранения:';
  static const String unavailableTitle = 'Недоступно';
  static const String deleteItemQuestion = 'Удалить предмет?';
  static const String deleteFromFriendsQuestion = 'Удалить из друзей?';
  static const String invalidFriendId = 'Неверный ID друга';
  static const String joinSessionSuccess = 'Вы успешно присоединились к сессии';
  static const String joinSessionFailed = 'Не удалось присоединиться к сессии';
  static const String deleteAction = 'Удалить';
  static const String addTooltip = 'Добавить';
  static const String joinByCodeTooltip = 'Войти по коду';
  static const String clearHistoryTooltip = 'Очистить историю';
  static const String decreaseTooltip = 'Уменьшить';
  static const String increaseTooltip = 'Увеличить';
  static const String inviteCodeTooltipShort = 'Код приглашения';
  static const String deleteSessionTooltipShort = 'Удалить сессию';
  static const String editProfileTooltip = 'Редактировать профиль';
  static const String acceptTooltip = 'Принять';
  static const String declineTooltip = 'Отклонить';
  static const String cancelTooltip = 'Отменить';
  static const String standardArrayTooltip = 'Стандартный массив';
  static const String roll4d6Tooltip = '4d6 (бросить)';
  static const String enterSessionCodePlaceholder = 'Введите код сессии';
  static const String friendLoginPlaceholder = 'Логин друга';
  static const String characterNameLabel = 'Имя персонажа';
  static const String oldPasswordLabel = 'Старый пароль';
  static const String newPasswordLabel = 'Новый пароль';
  static const String repeatPasswordLabel = 'Повторить пароль';
  static const String usernameLabel = 'Имя пользователя';
  static const String inviteCodeLabel = 'Код приглашения';
  static const String weaponProficiencyTitle = 'Владение оружием';
  static const String strengthShort = 'Сила';
  static const String dexterityShort = 'Ловкость';
  static const String levelText = 'level';
  static const String requiresConcentration = 'Requires Concentration';
  static const String ritual = 'Ritual';
  static const String profile = 'Профиль';
  static const String profileSubtitle = 'Информация о вашем аккаунте';
  static const String characters = 'Персонажи';
  static const String charactersSubtitle = 'Список ваших персонажей';
  static const String friendsSubtitle = 'список ваших друзей';
  static const String cannotRemoveLastRole =
      'Нельзя убрать последнюю роль. У вас должна быть хотя бы одна роль.';
  static const String roleAdded = 'Роль "{role}" добавлена';
  static const String roleRemoved = 'Роль "{role}" удалена';
  static const String profileEditTitle = 'Редактирование профиля';
  static const String profileEditSubtitle = 'Измените данные вашего профиля';
  static const String passwordChangeTitle = 'Смена пароля';
  static const String profileAndPasswordUpdated = 'Профиль и пароль обновлены';
  static const String createFirstCharacterShort = 'Создай первого персонажа';
  static const String addFriendTitle = 'Добавить друга';
  static const String addFriendSubtitle =
      'Введи логин друга, чтобы отправить ему заявку';
  static const String noFriendsMessage =
      'У тебя пока нет друзей. Добавь друга по логину выше.';
  static const String friendProfileTitle = 'Профиль друга';
  static const String friendLabel = 'Друг';
  static const String roleLabel = 'Роль';
  static const String experienceLabel = 'Опыт игры';
  static const String notSpecified = 'Не указана';
  static const String registrationDate = 'Дата регистрации';
  static const String deleting = 'Удаление...';
  static const String removeFromFriends = 'Удалить из друзей';
  static const String incomingRequests = 'Входящие заявки';
  static const String outgoingRequests = 'Исходящие заявки';
  static const String waiting = 'Ожидание';
  static const String acceptedShort = 'Принята';
  static const String declinedShort = 'Отклонена';
  static const String levelPrefix = 'Уровень ';
  static const String joinByCodeTitleDialog = 'Вход по коду';
  static const String enterInviteCodeSubtitle = 'Введите код приглашения';
  static const String enterCode = 'Войти';
  static const String noSessionsMessage = 'Нет сессий';
  static const String notInvitedToSessionsMessage =
      'Вы пока не приглашены ни в одну сессию';
  static const String publicLabel = 'Публичная';
  static const String privateLabel = 'Приватная';
  static const String removeFriendConfirm =
      'Вы уверены, что хотите удалить {name} из списка друзей?';
  static const String saveErrorPrefix = 'Ошибка сохранения:';
  static const String characterCreationOnlyForPlayers =
      'Создание персонажей доступно только игрокам';
  static const String masterCreatesNpc = 'Мастер создаёт NPC и монстров.';
  static const String newCharacter = 'Новый персонаж';
  static const String editCharacter = 'Редактировать персонажа';
  static const String basicInfo = 'Основная информация';
  static const String basicInfoSubtitle =
      'Имя, уровень и базовые параметры персонажа';
  static const String levelRange = 'Уровень (1–20)';
  static const String raceAndClass = 'Раса и класс';
  static const String raceAndClassSubtitle =
      'Выберите расу, класс, прошлое и мировоззрение';
  static const String race = 'Раса';
  static const String selectRace = 'Выберите расу';
  static const String characterClass = 'Класс';
  static const String selectClass = 'Выберите класс';
  static const String backgroundFull = 'Прошлое (Background)';
  static const String alignmentFull = 'Мировоззрение';
  static const String abilitiesTitle = 'Характеристики';
  static const String abilitiesSubtitle =
      'Настройте характеристики персонажа (1–20)';
  static const String abilitiesRange = 'Характеристики (1–20)';
  static const String modifier = 'Модификатор';
  static const String createCharacter = 'Создать персонажа';
}
