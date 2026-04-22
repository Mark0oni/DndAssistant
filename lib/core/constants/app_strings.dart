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
  static const String comingSoonTab = 'Скоро';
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
  static const String forgotPassword = 'Забыли пароль?';
  static const String forgotPasswordTitle = 'Восстановление пароля';
  static const String forgotAccessTitle = 'Восстановление доступа';
  static const String forgotAccessSubtitle = 'Введи email, получи токен и задай новый пароль';
  static const String forgotCheckEmailButton = 'Проверить почту';
  static const String forgotEmailNotFound = 'Пользователь с таким email не найден';
  static const String forgotEmailVerified = 'Email подтвержден, можете ввести новый пароль';
  static const String forgotResetTokenMissing = 'Сначала проверьте email';
  static const String forgotPasswordHintTitle = 'Новый пароль';
  static const String forgotPasswordHintSubtitle = 'Введи новый пароль минимум 10 символов и латинские буквы';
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

  // Опыт и роли (уровень игры в профиле)
  static const String beginner = 'Новичок';
  static const String amateur = 'Любитель';
  static const String experienced = 'Опытный';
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
  static const String friendsInviteListHint =
      'Нажмите по строке друга, чтобы добавить или убрать из приглашения';
  static const String noFriendsToInvite = 'Нет друзей для приглашения';
  static const String addFriendsToInvite = 'Добавьте друзей';
  static const String createSession = 'Создать сессию';
  static const String sessionCreated = 'Сессия создана';
  static const String sessionCreatedSuccess = 'Сессия успешно создана';
  static const String sessionCreationError = 'Ошибка создания сессии';
  static const String privateSessionNeedsFriendInvite =
      'Приватная сессия: выберите хотя бы одного друга для приглашения или разрешите вход по коду.';
  static const String sessionChatRoleLevelTitle = 'Роль и уровень в чате';
  static const String sessionChatRoleLevelSubtitle =
      'Показывать роль и уровень у каждого сообщения в чате кампании.';
  static const String unavailable = 'Недоступно';
  static const String onlyMastersCanCreate =
      'Только мастера могут создавать сессии';
  static const String onlyMasterCanCreate =
      'Только мастер может создавать сессии';
  static const String deleteSession = 'Удалить сессию';
  static const String deleteSessionQuestion =
      'Вы уверены, что хотите удалить сессию "{name}"?';

  /// Короткий заголовок подтверждения (тело диалога не нужно).
  static const String deleteSessionConfirmTitle = 'Удалить сессию «{name}»?';
  static const String sessionDeleted = 'Сессия удалена';
  static const String leaveSession = 'Покинуть сессию';
  static const String leaveSessionQuestion =
      'Вы уверены, что хотите покинуть сессию "{name}"?';
  static const String leaveSessionConfirmTitle = 'Покинуть сессию «{name}»?';
  static const String joinSessionConfirmTitle =
      'Присоединиться к сессии «{name}»?';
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
  static const String participantRemovedFromSession =
      'Участник {name} удалён из сессии';
  static const String participantRemoveFailed =
      'Не удалось удалить участника из сессии';
  static const String participantRemoveGenericError =
      'Ошибка при удалении участника';
  static const String removeParticipantDialogTitle = 'Удалить участника';
  static const String removeParticipantDialogSubtitle =
      'Выберите игрока для удаления из сессии';
  static const String removeParticipantConfirmMessage =
      'Вы уверены, что хотите удалить {name} из сессии?';
  static const String removeParticipantConfirmTitle =
      'Удалить {name} из сессии?';
  static const String noRemovableParticipantsMessage =
      'Нет участников для удаления';
  static const String removeParticipantFromSessionToolbarTooltip =
      'Удалить участника';
  static const String characterSelectedForSession = 'Персонаж выбран';
  static const String characterNotFound = 'Персонаж не найден';

  // Друзья
  static const String friend = 'Друг';
  static const String online = 'В сети';
  static const String away = 'Нет на месте';
  static const String offline = 'Не в сети';
  static const String lastSeenPrefix = 'Был(а)';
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
  static const String referenceBrowseSubtitle =
      'Правила, монстры, заклинания и снаряжение в одном месте';
  static const String referenceCategoriesLoadFailed =
      'Не удалось загрузить категории справочника';
  static const String referenceFavoritesEmptyTitle = 'Пока нет избранного';
  static const String referenceFavoritesEmptySubtitle =
      'Откройте любой элемент справочника и нажмите на звёздочку, чтобы добавить его сюда.';
  static const String referenceOfflineBrowseHint =
      'Подключитесь к интернету, чтобы загрузить новые данные. Ранее просмотренные элементы доступны офлайн.';
  static const String referenceSearchAdjustHint =
      'Попробуйте изменить параметры поиска или фильтры';
  static const String referenceAllItemsLoaded = 'Все элементы загружены';
  static const String castingTime = 'Время накладывания';
  static const String range = 'Дистанция';
  static const String components = 'Компоненты';
  static const String material = 'Материал';
  static const String duration = 'Длительность';
  static const String atHigherLevels = 'На более высоких уровнях';

  // Ошибки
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
  static const String noInternetConnection = 'Нет подключения к интернету';
  static const String serverNotResponding = 'Сервер не отвечает';
  static const String invalidServerResponse = 'Неверный ответ сервера';
  static const String failedToLoadOffline =
      'Не удалось загрузить оффлайн данные';

  // Всплывающие уведомления (плашка под вырезом камеры)
  static const String toastSuccessTitle = 'Готово';
  static const String toastErrorTitle = 'Ошибка';
  static const String toastWarningTitle = 'Внимание';
  static const String toastInfoTitle = 'Сообщение';

  // Общие модальные диалоги (подписи / кнопки)
  static const String numericPickerSubtitle = 'Выберите значение';
  static const String numericRange = 'Диапазон: {min} – {max}';
  static const String dialogDone = 'Готово';

  // Настройки
  static const String darkTheme = 'Тёмная тема';
  static const String logoutFromAccount = 'Выйти из аккаунта';
  static const String logoutFromAccountDescription =
      'Вы уверены, что хотите выйти из аккаунта?';
  static const String logoutFromAllDevices = 'Выйти со всех устройств';
  static const String logoutFromAllDevicesDescription =
      'Завершить все сессии на всех устройствах?';
  static const String logoutAllDevicesDialogConfirm = 'Завершить везде';
  static const String activeDevices = 'Активные устройства';
  static const String activeDevicesDescription = 'Где выполнен вход в аккаунт.';
  static const String deviceLogout = 'Выйти';
  static const String deviceCurrent = 'Это устройство';
  static const String deviceUnknown = 'Неизвестное устройство';
  static const String deviceLogoutThisDeviceConfirm =
      'Вы выйдете из текущего устройства. Продолжить?';
  static const String deviceLogoutOtherDeviceConfirm =
      'Завершить сессию на этом устройстве?';
  static const String deviceLogoutThisDeviceTitle = 'Выйти на этом устройстве?';
  static const String deviceLogoutOtherDeviceTitle =
      'Завершить вход на этом устройстве?';
  static const String authSessionEnded = 'Сессия завершена';
  static const String noActiveAuthDevices = 'Нет активных устройств';
  static const String authSessionsLoadError =
      'Не удалось загрузить список устройств';
  static const String appCopyrightNotice = '© 2025 Сергеев В.А.';
  static const String settingsAppearanceTitle = 'Внешний вид';
  static const String settingsAppearanceSubtitle =
      'Тема и оформление приложения';
  static const String settingsSecurityTitle = 'Безопасность';
  static const String settingsSecuritySubtitle =
      'Устройства и управление сессиями';
  static const String settingsAccountTitle = 'Аккаунт';
  static const String settingsAccountSubtitle = 'Выход и управление аккаунтом';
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
  static const String registerTitle = 'Регистрация';
  static const String registerSubtitle = 'Давай шаг за шагом настроим профиль для приключений';
  static const String emailLabel = 'Email *';
  static const String emailRequired = 'Введите email';
  static const String emailInvalid = 'Введите корректный email';
  static const String birthDateLabel = 'Дата рождения *';
  static const String birthDateHint = 'ДД ММ ГГГГ';
  static const String birthDateInvalid = 'Введите корректную дату рождения';
  static const String usernameTaken = 'Логин уже занят';
  static const String passwordLatinRequired = 'Пароль должен содержать латинские буквы';
  static const String registerPasswordHintTitle = 'Пароль';
  static const String registerPasswordHintSubtitle = 'Минимум 10 символов и латинские буквы';
  static const String registerExperienceHintTitle = 'Опыт';
  static const String registerExperienceHintSubtitle = 'Выбери уровень чтобы подобрать темп игры';
  static const String registerRoleHintTitle = 'Роль';
  static const String registerRoleHintSubtitle = 'Выбери кем будешь в приключении мастер или игрок';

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
  static const String mutualFriends = 'Общие друзья';
  static const String friendsFilterAll = 'Все';
  static const String friendsFilterOnline = 'В сети';
  static const String noFriendsOnline = 'Сейчас никто из друзей не в сети';
  static const String noFriends = 'Нет друзей';
  static const String pending = 'Ожидание';
  static const String unknown = 'Неизвестно';
  static const String avatarUpdated = 'Аватар обновлён';
  static const String avatar = 'Аватар';
  static const String changeAvatar = 'Изменить аватар';
  static const String details = 'Подробности';
  static const String detailsSubtitle = 'Нажмите, чтобы свернуть или раскрыть';
  static const String friendProfileSendMessage = 'Написать';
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
  static const String appName = 'D&D Assistant';
  static const String appDescription = 'Помощник для Dungeons & Dragons';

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
      'Новый пароль должен содержать минимум 10 символов';
  static const String repeatNewPassword = 'Повторите новый пароль';
  static const String passwordsDoNotMatchError = 'Новые пароли не совпадают';
  static const String passwordChangeError = 'Ошибка при смене пароля';
  static const String newPasswordMustDifferFromOld =
      'Новый пароль должен отличаться от текущего';
  static const String ageMustBeInteger = 'Возраст укажите целым числом';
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
  static const String deleteEquipmentItemConfirm = 'Удалить «{item}»?';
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
  static const String levelText = 'уровень';
  static const String requiresConcentration = 'Требуется концентрация';
  static const String ritual = 'Ритуал';
  static const String profile = 'Профиль';
  static const String profileSubtitle = 'Информация о вашем аккаунте';
  static const String profileSettingsTitle = 'Настройки профиля';
  static const String profileSettingsSubtitle =
      'Данные аккаунта и безопасность';
  static const String profileSettingsInfoTitle = 'Данные профиля';
  static const String profileSettingsInfoSubtitle = 'Имя, возраст и опыт';
  static const String profileSettingsAvatarTitle = 'Аватар';
  static const String profileSettingsAvatarSubtitle =
      'Изменить изображение профиля';
  static const String profileSettingsPasswordTitle = 'Пароль';
  static const String profileSettingsPasswordSubtitle =
      'Сменить пароль аккаунта';
  static const String profileSettingsRolesTitle = 'Роли';
  static const String profileSettingsRolesSubtitle = 'Игрок / Мастер';

  /// Однострочные подписи для списка настроек (без второй строки).
  static const String settingsRowEditProfile = 'Редактировать профиль';
  static const String settingsRowChangeAvatar = 'Изменить аватар';
  static const String settingsRowChangePassword = 'Сменить пароль';
  static const String settingsRowManageRoles = 'Настроить роли';
  static const String characters = 'Персонажи';
  static const String charactersFavoritesBadgeHint = 'Избранные персонажи';
  static const String charactersSubtitle = 'Список ваших персонажей';
  static const String friendsSubtitle = 'Список и заявки';
  static const String cannotRemoveLastRole =
      'Нельзя убрать последнюю роль. У вас должна быть хотя бы одна роль.';
  static const String roleUpdateError =
      'Не удалось изменить роль. Попробуйте снова.';
  static const String roleAdded = 'Роль "{role}" добавлена';
  static const String roleRemoved = 'Роль "{role}" удалена';
  static const String profileEditTitle = 'Редактирование профиля';
  static const String profileEditSubtitle = 'Измените данные вашего профиля';
  static const String passwordChangeTitle = 'Смена пароля';
  static const String profileAndPasswordUpdated = 'Профиль и пароль обновлены';
  static const String createFirstCharacterShort = 'Создай первого персонажа';
  static const String addFriendTitle = 'Добавить друга';
  static const String friendRequestSendFailed =
      'Не удалось отправить заявку в друзья';
  static const String friendRemoveFailed =
      'Не удалось удалить пользователя из друзей';
  static const String addFriendSubtitle = 'По логину пользователя';
  static const String noFriendsMessage = 'Пока нет друзей';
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

  /// Короткая подпись уровня на карточке персонажа в профиле.
  static String characterCardLevelShort(int level) => 'ур. $level';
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
  static const String characterCardMenuTooltip = 'Действия с персонажем';
  static const String characterCardMenuAddFavorite = 'В избранное';
  static const String characterCardMenuRemoveFavorite = 'Убрать из избранного';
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

  // Диалоги персонажа (редактор)
  static const String newAttack = 'Новая атака';
  static const String editAttack = 'Редактировать атаку';
  static const String currencyTitle = 'Деньги';
  static const String currencyCopper = 'Медные (ММ)';
  static const String currencySilver = 'Серебряные (СМ)';
  static const String currencyElectrum = 'Электрум (ЭМ)';
  static const String currencyGold = 'Золотые (ЗМ)';
  static const String currencyPlatinum = 'Платиновые (ПМ)';
  static const String equipmentNameLabel = 'Название предмета';
  static const String equipmentNameHint = 'Например: Меч +1';
  static const String attackNameLabel = 'Название';
  static const String attackAbilityShortLabel = 'Характеристика (STR/DEX)';
  static const String attackBonusOptionalLabel = 'Бонус атаки (опц.)';
  static const String attackBonusAutoHint =
      'Если пусто — считается автоматически';
  static const String damageLabel = 'Урон';
  static const String damageHintShort = 'например: 1d8+3';
  static const String damageTypeLabel = 'Тип урона';
  static const String damageTypeHintShort = 'колющий/рубящий/дробящий';
  static const String attackNotesLabel = 'Заметки';
  static const String defaultAttackName = 'Атака';

  // Общие UI
  static const String notificationsBarrierLabel = 'Уведомления';
  static const String notificationsPanelTitle = 'Уведомления';
  static const String notificationsMarkAllReadTooltip =
      'Отметить все прочитанными';
  static const String notificationsCloseTooltip = 'Закрыть';
  static const String notificationsEmptyTitle = 'Пока нет уведомлений';
  static const String notificationsEmptySubtitle =
      'Когда произойдут важные события, они появятся здесь.';
  static const String notificationsStatusNew = 'Новое';
  static const String notificationsStatusRead = 'Прочитано';
  static const String notificationsBellTooltip = 'Уведомления';
  static const String notificationFriendRequestTitle = 'Заявка в друзья';
  static const String notificationFriendRequestBody =
      '{name} хочет добавить вас в друзья';
  static const String notificationSessionInviteTitle = 'Приглашение в сессию';
  static const String notificationSessionInviteBody =
      'Сессия «{session}». Пригласил: {from}.';
  static const String notificationDmChatTitle = 'Чат';
  static const String partialDataWarning =
      'Часть данных может быть неактуальной. Потяни вниз или открой экран позже.';

  // Лобби сессии
  static const String participantsListHint =
      'Игроки, NPC и монстры в этой сессии';
  static const String lobbyEmptyParticipantsHint =
      'Пригласите игроков или добавьте NPC и монстров';
}
