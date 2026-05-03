import 'texts/app/shared/common_texts.dart';
import 'texts/app/shared/error_texts.dart';
import 'texts/app/shared/navigation_texts.dart';
import 'texts/app/shared/ui_texts.dart';
import 'texts/app/auth/auth_texts.dart';
import 'texts/app/auth/registration_texts.dart';
import 'texts/app/character/character_creation_theory_texts.dart';
import 'texts/app/character/character_editor_texts.dart';
import 'texts/app/character/character_sheet_theory_texts.dart';
import 'texts/app/character/character_texts.dart';
import 'texts/app/friends/friend_texts.dart';
import 'texts/app/friends/friend_ui_texts.dart';
import 'texts/app/sessions/campaign_entry_texts.dart';
import 'texts/app/sessions/gameplay_texts.dart';
import 'texts/app/sessions/journal_event_texts.dart';
import 'texts/app/sessions/session_texts.dart';
import 'texts/app/sessions/session_ui_texts.dart';
import 'texts/app/reference/reference_texts.dart';
import 'texts/app/settings/profile_texts.dart';
import 'texts/app/settings/settings_texts.dart';
import 'texts/app/notifications/notification_texts.dart';
import 'texts/app/user/user_level_texts.dart';

/// Строковые константы приложения
class AppStrings {
  AppStrings._();

  // Общие
  static const String cancel = CommonTexts.cancel;
  static const String ok = CommonTexts.ok;
  static const String delete = CommonTexts.delete;
  static const String edit = CommonTexts.edit;
  static const String add = CommonTexts.add;
  static const String send = CommonTexts.send;
  static const String error = CommonTexts.error;
  static const String retry = CommonTexts.retry;
  static const String selected = CommonTexts.selected;
  static const String clear = CommonTexts.clear;
  static const String scrollToTop = 'Наверх';
  static const String dash = CommonTexts.dash;
  static const String max = CommonTexts.max;
  static const String used = CommonTexts.used;
  static const String bonus = CommonTexts.bonus;
  static const String ability = CommonTexts.ability;

  // Навигация
  static const String home = NavigationTexts.home;
  static const String game = NavigationTexts.game;
  static const String dice = NavigationTexts.dice;
  static const String reference = NavigationTexts.reference;
  static const String settings = SettingsTexts.settings;

  // Авторизация
  static const String loginTitle = AuthTexts.loginTitle;
  static const String login = AuthTexts.login;
  static const String registration = AuthTexts.registration;
  static const String username = AuthTexts.username;
  static const String password = AuthTexts.password;
  static const String confirmPassword = AuthTexts.confirmPassword;
  static const String enterUsername = AuthTexts.enterUsername;
  static const String enterPassword = AuthTexts.enterPassword;
  static const String forgotPassword = AuthTexts.forgotPassword;
  static const String forgotPasswordTitle = AuthTexts.forgotPasswordTitle;
  static const String forgotAccessTitle = AuthTexts.forgotAccessTitle;
  static const String forgotAccessSubtitle = AuthTexts.forgotAccessSubtitle;
  static const String forgotCheckEmailButton = AuthTexts.forgotCheckEmailButton;
  static const String forgotEmailNotFound = AuthTexts.forgotEmailNotFound;
  static const String forgotEmailVerified = AuthTexts.forgotEmailVerified;
  static const String forgotResetTokenMissing =
      AuthTexts.forgotResetTokenMissing;
  static const String forgotPasswordHintTitle =
      AuthTexts.forgotPasswordHintTitle;
  static const String forgotPasswordHintSubtitle =
      AuthTexts.forgotPasswordHintSubtitle;
  static const String requestResetToken = AuthTexts.requestResetToken;
  static const String saveNewPassword = AuthTexts.saveNewPassword;
  static const String forgotPasswordSubtitle = AuthTexts.forgotPasswordSubtitle;
  static const String resetPasswordTitle = AuthTexts.resetPasswordTitle;
  static const String resetTokenLabel = AuthTexts.resetTokenLabel;
  static const String resetTokenHint = AuthTexts.resetTokenHint;
  static const String passwordResetRequestSent =
      AuthTexts.passwordResetRequestSent;
  static const String passwordResetSuccess = AuthTexts.passwordResetSuccess;
  static const String haveResetCode = AuthTexts.haveResetCode;
  static const String minPasswordLength = AuthTexts.minPasswordLength;

  // Опыт и роли (уровень игры в профиле)
  static const String beginner = UserLevelTexts.beginner;
  static const String amateur = UserLevelTexts.amateur;
  static const String experienced = UserLevelTexts.experienced;
  static const String player = UserLevelTexts.player;
  static const String master = UserLevelTexts.master;

  // Персонажи
  static const String noCharactersMessage = CharacterTexts.noCharactersMessage;
  static const String createFirstCharacter =
      CharacterTexts.createFirstCharacter;
  static const String character = 'Персонаж';
  static const String characterInfo = CharacterTexts.characterInfo;
  static const String level = CharacterTexts.level;
  static const String proficiencyBonus = CharacterTexts.proficiencyBonus;
  static const String background = CharacterTexts.background;
  static const String alignment = CharacterTexts.alignment;
  static const String passivePerception = CharacterTexts.passivePerception;
  static const String armorClass = CharacterTexts.armorClass;
  static const String speed = CharacterTexts.speed;
  static const String hitPoints = CharacterTexts.hitPoints;
  static const String hitDice = CharacterTexts.hitDice;
  static const String abilities = CharacterTexts.abilities;
  static const String savingThrows = CharacterTexts.savingThrows;
  static const String humanRaceDefault = 'Человек';
  static const String fighterClassDefault = 'Воин';
  static const String conditions = CharacterTexts.conditions;
  static const String overview = CharacterTexts.overview;
  static const String skills = CharacterTexts.skills;
  static const String skillsSubtitle = CharacterEditorTexts.skillsSubtitle;
  static const String attacks = CharacterTexts.attacks;
  static const String attacksSubtitle = CharacterEditorTexts.attacksSubtitle;
  static const String magic = CharacterTexts.magic;
  static const String magicSubtitle = CharacterEditorTexts.magicSubtitle;
  static const String inventory = CharacterTexts.inventory;
  static const String inventorySubtitle =
      CharacterEditorTexts.inventorySubtitle;
  static const String raceHuman = 'Человек';
  static const String raceElf = 'Эльф';
  static const String raceDwarf = 'Дворф';
  static const String raceHalfling = 'Полурослик';
  static const String raceGnome = 'Гном';
  static const String raceDragonborn = 'Драконорождённый';
  static const String raceHalfElf = 'Полуэльф';
  static const String raceHalfOrc = 'Полуорк';
  static const String raceTiefling = 'Тифлинг';
  static const String classBarbarian = 'Варвар';
  static const String classBard = 'Бард';
  static const String classCleric = 'Жрец';
  static const String classDruid = 'Друид';
  static const String classMonk = 'Монах';
  static const String classPaladin = 'Паладин';
  static const String classRanger = 'Следопыт';
  static const String classRogue = 'Плут';
  static const String classSorcerer = 'Чародей';
  static const String classWarlock = 'Колдун';
  static const String classWizard = 'Волшебник';
  static const String backgroundAcolyte = 'Аколит';
  static const String backgroundCriminal = 'Преступник';
  static const String backgroundFolkHero = 'Народный герой';
  static const String backgroundNoble = 'Благородный';
  static const String backgroundOutlander = 'Чужеземец';
  static const String backgroundSage = 'Мудрец';
  static const String backgroundSoldier = 'Солдат';
  static const String backgroundUrchin = 'Бродяга';
  static const String alignmentLawfulGood = 'Законопослушный добрый';
  static const String alignmentNeutralGood = 'Нейтральный добрый';
  static const String alignmentChaoticGood = 'Хаотичный добрый';
  static const String alignmentLawfulNeutral = 'Законопослушный нейтральный';
  static const String alignmentTrueNeutral = 'Истинно нейтральный';
  static const String alignmentChaoticNeutral = 'Хаотичный нейтральный';
  static const String alignmentLawfulEvil = 'Законопослушный злой';
  static const String alignmentNeutralEvil = 'Нейтральный злой';
  static const String alignmentChaoticEvil = 'Хаотичный злой';
  static const String skillAcrobatics = 'Акробатика';
  static const String skillArcana = 'Анализ';
  static const String skillAthletics = 'Атлетика';
  static const String skillPerception = 'Внимательность';
  static const String skillSurvival = 'Выживание';
  static const String skillPerformance = 'Выступление';
  static const String skillIntimidation = 'Запугивание';
  static const String skillHistory = 'История';
  static const String skillSleightOfHand = 'Ловкость рук';
  static const String skillMagic = 'Магия';
  static const String skillMedicine = 'Медицина';
  static const String skillDeception = 'Обман';
  static const String skillNature = 'Природа';
  static const String skillInsight = 'Проницательность';
  static const String skillReligion = 'Религия';
  static const String skillStealth = 'Скрытность';
  static const String skillPersuasion = 'Убеждение';
  static const String skillAnimalHandling = 'Уход за животными';
  static const String conditionBlinded = 'Ослеплён';
  static const String conditionStunned = 'Оглушён';
  static const String conditionCharmed = 'Очарован';
  static const String conditionFrightened = 'Испуган';
  static const String conditionGrappled = 'Захвачен';
  static const String conditionRestrained = 'Опутан';
  static const String conditionParalyzed = 'Парализован';
  static const String conditionPoisoned = 'Отравлен';
  static const String conditionPetrified = 'Окаменевший';
  static const String conditionProne = 'Сбит с ног';
  static const String conditionUnconscious = 'Без сознания';
  static const String conditionInvisible = 'Невидим';
  static const String conditionIncapacitated = 'Обездвижен';
  static const List<String> abilityNamesRuOrdered = [
    strength,
    dexterity,
    constitution,
    intelligence,
    wisdom,
    charisma,
  ];
  static const List<String> racesRu = [
    raceHuman,
    raceElf,
    raceDwarf,
    raceHalfling,
    raceGnome,
    raceDragonborn,
    raceHalfElf,
    raceHalfOrc,
    raceTiefling,
  ];
  static const List<String> classesRu = [
    classBarbarian,
    classBard,
    classCleric,
    classDruid,
    fighterClassDefault,
    classMonk,
    classPaladin,
    classRanger,
    classRogue,
    classSorcerer,
    classWarlock,
    classWizard,
  ];
  static const List<String> backgroundsRu = [
    dash,
    backgroundAcolyte,
    backgroundCriminal,
    backgroundFolkHero,
    backgroundNoble,
    backgroundOutlander,
    backgroundSage,
    backgroundSoldier,
    backgroundUrchin,
  ];
  static const List<String> alignmentsRu = [
    dash,
    alignmentLawfulGood,
    alignmentNeutralGood,
    alignmentChaoticGood,
    alignmentLawfulNeutral,
    alignmentTrueNeutral,
    alignmentChaoticNeutral,
    alignmentLawfulEvil,
    alignmentNeutralEvil,
    alignmentChaoticEvil,
  ];
  static const String addMoney = CharacterEditorTexts.addMoney;
  static const String addItem = CharacterEditorTexts.addItem;
  static const String proficiency = CharacterEditorTexts.proficiency;
  static const String expertise = CharacterEditorTexts.expertise;
  static const String maxHp = CharacterEditorTexts.maxHp;
  static const String currentHp = CharacterEditorTexts.currentHp;
  static const String armorClassFull = CharacterEditorTexts.armorClassFull;
  static const String hitDiceUsed = CharacterEditorTexts.hitDiceUsed;
  static const String spellSlotsLevel = CharacterEditorTexts.spellSlotsLevel;
  static const String spellLevel = CharacterEditorTexts.spellLevel;
  static const String spellcastingAbility =
      CharacterEditorTexts.spellcastingAbility;
  static const String spellModifier = CharacterEditorTexts.spellModifier;
  static const String spellAttack = CharacterEditorTexts.spellAttack;
  static const String noAttacks = 'Атак пока нет';
  static const String noItems = 'Сумка пока пуста';
  static const String currencyPlatinumLabel = 'Платиновые монеты';
  static const String currencyGoldLabel = 'Золотые монеты';
  static const String currencyElectrumLabel = 'Электрумовые монеты';
  static const String currencySilverLabel = 'Серебряные монеты';
  static const String currencyCopperLabel = 'Медные монеты';
  static const String currencyPlatinumShort = 'ПМ';
  static const String currencyGoldShort = 'ЗМ';
  static const String currencyElectrumShort = 'ЭМ';
  static const String currencySilverShort = 'СМ';
  static const String currencyCopperShort = 'ММ';

  // Характеристики
  static const String strength = CharacterEditorTexts.strength;
  static const String dexterity = CharacterEditorTexts.dexterity;
  static const String constitution = CharacterEditorTexts.constitution;
  static const String intelligence = CharacterEditorTexts.intelligence;
  static const String wisdom = CharacterEditorTexts.wisdom;
  static const String charisma = CharacterEditorTexts.charisma;

  // Сессии
  static const String noSessions = SessionTexts.noSessions;
  static const String createFirstSession = SessionTexts.createFirstSession;
  static const String notInvitedToSessions = SessionTexts.notInvitedToSessions;
  static const String joinByCode = SessionTexts.joinByCode;
  static const String createSessionTitle = SessionTexts.createSessionTitle;
  static const String createSessionSubtitle =
      SessionTexts.createSessionSubtitle;
  static const String sessionName = SessionTexts.sessionName;
  static const String enterSessionName = SessionTexts.enterSessionName;
  static const String sessionDescription = SessionTexts.sessionDescription;
  static const String sessionDescriptionHint =
      SessionTexts.sessionDescriptionHint;
  static const String publicSession = SessionTexts.publicSession;
  static const String allowJoinByCode = SessionTexts.allowJoinByCode;
  static const String inviteFriends = SessionTexts.inviteFriends;
  static const String selectFriendsToInvite =
      SessionUiTexts.selectFriendsToInvite;
  static const String friendsInviteListHint =
      SessionUiTexts.friendsInviteListHint;
  static const String noFriendsToInvite = SessionUiTexts.noFriendsToInvite;
  static const String addFriendsToInvite = SessionUiTexts.addFriendsToInvite;
  static const String createSession = SessionTexts.createSession;
  static const String sessionCreated = SessionTexts.sessionCreated;
  static const String sessionCreatedSuccess =
      SessionTexts.sessionCreatedSuccess;
  static const String sessionCreationError = SessionTexts.sessionCreationError;
  static const String privateSessionNeedsFriendInvite =
      SessionTexts.privateSessionNeedsFriendInvite;
  static const String sessionChatRoleLevelTitle =
      SessionUiTexts.sessionChatRoleLevelTitle;
  static const String sessionChatRoleLevelSubtitle =
      SessionUiTexts.sessionChatRoleLevelSubtitle;
  static const String unavailable = SessionUiTexts.unavailable;
  static const String onlyMastersCanCreate =
      SessionUiTexts.onlyMastersCanCreate;
  static const String onlyMasterCanCreate = SessionUiTexts.onlyMasterCanCreate;
  static const String deleteSession = SessionTexts.deleteSession;
  static const String sessionMaxPlayersLabel = 'Максимум игроков';
  static const String sessionPlayersCountLabel =
      'Количество игроков в кампании: {count}';
  static const String deleteSessionQuestion =
      SessionUiTexts.deleteSessionQuestion;

  /// Короткий заголовок подтверждения (тело диалога не нужно)
  static const String deleteSessionConfirmTitle =
      SessionUiTexts.deleteSessionConfirmTitle;
  static const String sessionDeleted = SessionUiTexts.sessionDeleted;
  static const String leaveSession = SessionTexts.leaveSession;
  static const String leaveSessionConfirmTitle =
      SessionUiTexts.leaveSessionConfirmTitle;
  static const String sessionLeft = SessionUiTexts.sessionLeft;
  static const String invitationCodeCopied =
      SessionUiTexts.invitationCodeCopied;
  static const String public = SessionUiTexts.public;
  static const String private = SessionUiTexts.private;
  static const String inviteCodeTooltip = SessionUiTexts.inviteCodeTooltip;
  static const String noParticipants = SessionUiTexts.noParticipants;
  static const String joinByCodeTitle = SessionUiTexts.joinByCodeTitle;
  static const String enterInviteCode = SessionUiTexts.enterInviteCode;
  static const String inviteCode = SessionTexts.inviteCode;
  static const String enterSessionCode = SessionUiTexts.enterSessionCode;
  static const String join = SessionTexts.join;
  static const String sessionJoinedSuccess = SessionTexts.sessionJoinedSuccess;
  static const String sessionJoinFailed = SessionTexts.sessionJoinFailed;
  static const String openLobbyButton = SessionTexts.openLobbyButton;
  static const String participantRemovedFromSession =
      SessionUiTexts.participantRemovedFromSession;
  static const String kickedFromSession = SessionUiTexts.kickedFromSession;
  static const String lobbyTitle = SessionUiTexts.lobbyTitle;
  static const String lobbyReadyRequiresCharacter =
      SessionUiTexts.lobbyReadyRequiresCharacter;
  static const String participantRemoveFailed =
      SessionUiTexts.participantRemoveFailed;
  static const String participantRemoveGenericError =
      SessionUiTexts.participantRemoveGenericError;
  static const String removeParticipantDialogTitle =
      SessionUiTexts.removeParticipantDialogTitle;
  static const String removeParticipantDialogSubtitle =
      SessionUiTexts.removeParticipantDialogSubtitle;
  static const String removeParticipantConfirmTitle =
      SessionUiTexts.removeParticipantConfirmTitle;
  static const String noRemovableParticipantsMessage =
      SessionUiTexts.noRemovableParticipantsMessage;
  static const String removeParticipantFromSessionToolbarTooltip =
      SessionUiTexts.removeParticipantFromSessionToolbarTooltip;
  static const String characterSelectedForSession =
      SessionUiTexts.characterSelectedForSession;
  static const String lobbyCharacterPillNotSelected =
      SessionUiTexts.lobbyCharacterPillNotSelected;
  static const String characterNotFound = SessionUiTexts.characterNotFound;
  static const String adventureLabel = 'Кампания';
  static const String lobbyGoToSession = 'Перейти в экран кампании';
  static const String lobbyReadyUpdateError = 'Не удалось обновить готовность';
  static const String lobbyReadyStatusEnabled = 'поставил';
  static const String lobbyReadyStatusDisabled = 'снял';
  static const String lobbyReadyStatusMessage =
      '{username} {status} статус готовности';
  static const String lobbyMasterStartedSessionMessage =
      'Мастер запустил кампанию, переходим к игре';
  static const String retryButton = 'Повторить';
  static const String sessionPresenceTitle = 'Присутствие в кампании';
  static const String sessionPresenceOnline = 'Онлайн: {online} из {total}';
  static const String quickActionAttack = 'Атака';
  static const String quickActionDamage = 'Урон';
  static const String quickActionSkill = 'Навык';
  static const String quickActionSavingThrow = 'Спасбросок';
  static const String diceRollsLabel = 'Кости: {rolls}';
  static const String actionTypeLabel = 'Тип действия';
  static const String actionTypePlayerNote = 'Заметка игрока';
  static const String actionTypeMasterNote = 'Заметка мастера';
  static const String actionTypeSkillRequest = 'Запрос проверки навыка';
  static const String actionTypeSavingThrowRequest = 'Запрос спасброска';
  static const String actionTypeSceneEventNote = 'Заметка сцены/события';
  static const String actionComposerHint = 'Опишите действие или решение';
  static const String actionComposerHintPlayerNote =
      SessionUiTexts.actionComposerHintPlayerNote;
  static const String actionComposerHintMasterNote =
      SessionUiTexts.actionComposerHintMasterNote;
  static const String systemPlayerNote = SessionUiTexts.systemPlayerNote;
  static const String systemMasterNote = SessionUiTexts.systemMasterNote;
  static const String actionSending = 'Отправка...';
  static const String actionSend = 'Отправить действие';
  static const String masterBadge = 'Мастер';
  static const String sessionsTitle = NavigationTexts.game;
  static const String campaignTitle = SessionTexts.createdCampaignsSectionTitle;
  static const String createdCampaignsSectionTitle =
      SessionTexts.createdCampaignsSectionTitle;
  static const String availableCampaignsSectionTitle =
      SessionTexts.availableCampaignsSectionTitle;
  static const String yourCampaignsSectionHint =
      SessionTexts.yourCampaignsSectionHint;
  static const String availableCampaignsSectionHint =
      SessionTexts.availableCampaignsSectionHint;

  /// Экран входа во вкладку «Игровой стол» (первое посещение)
  static const String campaignEntrySectionTitle =
      CampaignEntryTexts.entryScreenSectionTitle;
  static const String campaignEntrySectionSubtitle =
      CampaignEntryTexts.entryScreenSectionSubtitle;
  static const String campaignEntryBeginnerOfferTitle =
      CampaignEntryTexts.beginnerOfferTitle;
  static const String campaignEntryBeginnerOfferSubtitle =
      CampaignEntryTexts.beginnerOfferSubtitle;
  static const String campaignEntryBeginnerOpenReference =
      CampaignEntryTexts.beginnerOpenReference;
  static const String campaignEntryBeginnerStay =
      CampaignEntryTexts.beginnerStayHere;
  static const String campaignEntryRoleMasterHint =
      CampaignEntryTexts.roleCardMasterHint;
  static const String campaignEntryRolePlayerHint =
      CampaignEntryTexts.roleCardPlayerHint;
  static const String campaignEntryContinueToCampaignList =
      CampaignEntryTexts.continueToCampaignList;

  static const String sessionsToolSubtitle =
      'Кампании и игровой стол, вход по коду';
  static const String diceToolSubtitle = 'Быстрые броски костей';
  static const String diceScreenSectionHint =
      GameplayTexts.diceScreenSectionHint;
  static const String movementWalk = 'Ходьба';
  static const String movementFly = 'Полет';
  static const String movementSwim = 'Плавание';
  static const String movementClimb = 'Лазание';
  static const String movementBurrow = 'Рытье';
  static const String systemSenderName = 'Система';
  static const String characterSheetLabel = 'Лист персонажа';
  static const String interactionNarration =
      SessionUiTexts.interactionNarration;
  static const String interactionActions = SessionUiTexts.interactionActions;
  static const String interactionQuickActions = interactionActions;
  static const String stopSessionButton = SessionUiTexts.stopSessionButton;
  static const String rawNameKeyRu = 'название';
  static const String rawNameKeyRuAlt = 'имя';
  static const String rawDescriptionKeyRu = 'описание';
  static const String apiBaseUrlMissing =
      'API_BASE_URL не настроен. Запусти приложение с --dart-define=API_BASE_URL=...';
  static const String characterIdResolveFailed =
      'Не удалось определить id персонажа';
  static const String accessTokenMissing = 'Не получен accessToken';
  static const String refreshTokenMissing = 'Не получен refreshToken';
  static const String firebaseAuthNotEnabled =
      'Firebase Authentication не включен для проекта dnd-assistant-markoni. Открой Firebase Console -> Authentication -> Get started.';
  static const String routeNotFound = 'Маршрут не найден: {routeName}';
  static const String translateServerEmptyResponse =
      'Пустой ответ от сервера перевода';
  static const String noInternetTranslate = 'Нет подключения к интернету';
  static const String translateErrorPrefix = 'Ошибка при переводе: ';
  static const String realtimeConnectFailed =
      'Не удалось подключиться к realtime. Попробуйте ещё раз.';
  static const String roleMaster = 'Роль: мастер';
  static const String roleMasterShort = 'Мастер';
  static const String rolePlayer = 'Роль: игрок';
  static const String rolePlayerShort = 'Игрок';
  static const String systemModeChanged = 'Режим кампании: {mode}';
  static const String tabDice = 'Кости';
  static const String tabChat = 'Чат';
  static const String tabJournal = 'Журнал';
  static const String systemQuickAction = 'Быстрое действие: {action}';
  static const String systemAction = 'Действие: {action}';
  static const String chatLoading = 'Загрузка чата…';
  static const String createdAdventuresTitle = 'Созданные кампании';
  static const String yourCampaignsSubtitle =
      SessionTexts.createdCampaignsSectionTitle;
  static const String availableAdventuresTitle = 'Доступные кампании';
  static const String availableAdventuresSubtitle =
      'Кампании с приглашением и открытые';
  static const String hpShort = 'ХП';
  static const String acShort = 'КД';

  // Быстрые подсказки (quick reference)
  static const String quickRefSectionRolls = 'Броски';
  static const String quickRefSectionSpells = 'Заклинания';
  static const String quickRefSectionCombat = 'Бой';
  static const String quickRefSectionResources = 'Ресурсы';
  static const String quickRefSectionConditions = 'Состояния';
  static const String quickRefSectionOnline = 'Онлайн-игра';
  static const String quickRefSectionChecklists = 'Чек-листы';

  static const String quickRefTitleAdvantage = 'Преимущество и помеха';
  static const String quickRefBodyAdvantage =
      'При преимуществе бросайте 2d20 и берите больший результат. При помехе — меньший. Преимущество и помеха обычно взаимно отменяются.';

  static const String quickRefTitleConcentration = 'Концентрация';
  static const String quickRefBodyConcentration =
      'Можно поддерживать только одно заклинание концентрации одновременно. При получении урона делайте спасбросок Телосложения: СЛ 10 или половина урона (что выше).';

  static const String quickRefTitleCover = 'Укрытие';
  static const String quickRefBodyCover =
      'Половинное укрытие даёт +2 к КД и спасброскам Ловкости. Три четверти — +5. Полное укрытие обычно делает цель недоступной для атаки.';

  static const String quickRefTitleOpportunityAttack = 'Провоцированная атака';
  static const String quickRefBodyOpportunityAttack =
      'Если существо покидает вашу досягаемость, вы можете потратить реакцию на одну рукопашную атаку. Перемещение с действием Отход не провоцирует такую атаку.';

  static const String quickRefTitleRest = 'Короткий и длинный отдых';
  static const String quickRefBodyRest =
      'Короткий отдых длится не менее 1 часа и позволяет тратить кости хитов. Длинный отдых длится не менее 8 часов и восстанавливает очки здоровья и часть ресурсов.';

  static const String quickRefTitleCheckAttackSave =
      'Проверка, атака и спасбросок';
  static const String quickRefBodyCheckAttackSave =
      'Проверка характеристики сравнивается со СЛ. Атака сравнивается с КД цели. Спасбросок делает цель против СЛ эффекта.';

  static const String quickRefTitleDcAc = 'СЛ и КД';
  static const String quickRefBodyDcAc =
      'СЛ (сложность) — порог для успешной проверки или спасброска. КД — порог, который нужно достичь или превысить броском атаки.';

  static const String quickRefTitleTurnOptions = 'Что можно сделать в ход';
  static const String quickRefBodyTurnOptions =
      'Обычно в ход доступны перемещение, одно действие и, при наличии, бонусное действие. Реакция доступна вне очереди, когда срабатывает условие.';

  static const String quickRefTitleDisengage = 'Действие Отход';
  static const String quickRefBodyDisengage =
      'Если в этот ход вы используете Отход, ваше перемещение не провоцирует атаки по возможности до конца хода.';

  static const String quickRefTitleCastingInCombat = 'Каст в бою';
  static const String quickRefBodyCastingInCombat =
      'Учитывайте время накладывания и компоненты. Если заклинание требует концентрации, любой новый эффект концентрации завершит предыдущий.';

  static const String quickRefTitleSpellSave = 'СЛ спасброска заклинания';
  static const String quickRefBodySpellSave =
      'Обычно СЛ заклинания = 8 + бонус мастерства + модификатор базовой характеристики заклинателя.';

  static const String quickRefTitleReadCondition = 'Как читать состояние';
  static const String quickRefBodyReadCondition =
      'Состояние описывает ограничения и эффекты: какие проверки/атаки меняются, как двигается цель и когда состояние заканчивается.';

  static const String quickRefTitleProne = 'Сбит с ног (Prone)';
  static const String quickRefBodyProne =
      'Лежащая цель получает помеху на атаки. Атаки по ней вблизи обычно с преимуществом, а дальние — с помехой. Подъём обычно стоит половину скорости.';

  static const String quickRefTitleGrappledRestrained = 'Схвачен и опутан';
  static const String quickRefBodyGrappledRestrained =
      'Схвачен: скорость становится 0. Опутан: скорость 0, помеха на атаки, а атаки по цели часто с преимуществом.';

  static const String quickRefTitleOnlineEtiquette = 'Этикет онлайн-сессии';
  static const String quickRefBodyOnlineEtiquette =
      'Говорите по очереди, отмечайте важные действия в чате и заранее предупреждайте об AFK, чтобы сохранять темп игры.';

  static const String quickRefTitleJournalNotes = 'Заметки в журнале';
  static const String quickRefBodyJournalNotes =
      'Фиксируйте квесты, добычу и важные решения группы. Короткие структурированные записи упрощают продолжение сессии.';

  static const String quickRefTitleTurnChecklist = 'Чек-лист хода';
  static const String quickRefBodyTurnChecklist =
      'Перед завершением хода проверьте: перемещение, действие, бонусное действие, реакцию и длительные эффекты.';

  static const String quickRefTitleUnknownRoll = 'Если не знаете, что бросать';
  static const String quickRefBodyUnknownRoll =
      'Опишите намерение Мастеру. Обычно он подскажет характеристику или навык и назначит СЛ проверки.';

  // Друзья
  static const String friend = FriendTexts.friend;
  static const String online = FriendTexts.online;
  static const String away = FriendTexts.away;
  static const String offline = FriendTexts.offline;
  static const String lastSeenPrefix = FriendTexts.lastSeenPrefix;
  static const String friendSingular = FriendTexts.friendSingular;
  static const String friends2 = FriendTexts.friends2;
  static const String friends5 = FriendTexts.friends5;
  static const String accept = FriendTexts.accept;
  static const String decline = FriendTexts.decline;
  static const String friendRequestAccepted =
      FriendUiTexts.friendRequestAccepted;
  static const String friendRequestRejected =
      FriendUiTexts.friendRequestRejected;
  static const String friendRequestCancelled =
      FriendUiTexts.friendRequestCancelled;

  // Справочник
  static const String spells = ReferenceTexts.spells;
  static const String monsters = ReferenceTexts.monsters;
  static const String searchSpells = ReferenceTexts.searchSpells;
  static const String searchMonsters = ReferenceTexts.searchMonsters;
  static const String nothingFound = ReferenceTexts.nothingFound;
  static const String referenceBrowseSubtitle =
      ReferenceTexts.referenceBrowseSubtitle;
  static const String referenceCategoriesLoadFailed =
      ReferenceTexts.referenceCategoriesLoadFailed;
  static const String referenceCategoriesEmptyTitle =
      ReferenceTexts.referenceCategoriesEmptyTitle;
  static const String referenceItemsEmptyTitle =
      ReferenceTexts.referenceItemsEmptyTitle;
  static const String referenceOfflineEmptyTitle =
      ReferenceTexts.referenceOfflineEmptyTitle;
  static const String referenceFavoritesEmptyTitle =
      ReferenceTexts.referenceFavoritesEmptyTitle;
  static const String referenceAllItemsLoaded =
      ReferenceTexts.referenceAllItemsLoaded;
  static const String referenceSortMenuTooltip =
      ReferenceTexts.referenceSortMenuTooltip;
  static const String referenceSortDefault =
      ReferenceTexts.referenceSortDefault;
  static const String referenceSortName = ReferenceTexts.referenceSortName;
  static const String referenceSortSpellLevel =
      ReferenceTexts.referenceSortSpellLevel;
  static const String referenceSortLearningOrder =
      ReferenceTexts.referenceSortLearningOrder;
  static const String referenceSortRelevance =
      ReferenceTexts.referenceSortRelevance;
  static const String referenceDetailTranslatedNameLabel =
      ReferenceTexts.referenceDetailTranslatedNameLabel;
  static const String referenceSectionFavoritesTitle =
      ReferenceTexts.referenceSectionFavoritesTitle;
  static const String referenceSectionFavoritesSubtitle =
      ReferenceTexts.referenceSectionFavoritesSubtitle;
  static const String referenceSectionCoreRulesTitle =
      ReferenceTexts.referenceSectionCoreRulesTitle;
  static const String referenceSectionCoreRulesSubtitle =
      ReferenceTexts.referenceSectionCoreRulesSubtitle;
  static const String referenceSectionCategoriesTitle =
      ReferenceTexts.referenceSectionCategoriesTitle;
  static const String referenceSectionCategoriesSubtitle =
      ReferenceTexts.referenceSectionCategoriesSubtitle;
  static const String referenceFavoritesCategoryName =
      ReferenceTexts.referenceFavoritesCategoryName;
  static const String referenceFavoritesCategoryDescription =
      ReferenceTexts.referenceFavoritesCategoryDescription;
  static const String referenceBeginnerRulesCategoryName =
      ReferenceTexts.referenceBeginnerRulesCategoryName;
  static const String referenceBeginnerRulesCategoryDescription =
      ReferenceTexts.referenceBeginnerRulesCategoryDescription;
  static const String referenceFiltersSpellClass =
      ReferenceTexts.referenceFiltersSpellClass;
  static const String referenceFiltersSpellSchool =
      ReferenceTexts.referenceFiltersSpellSchool;
  static const String referenceFiltersSpellRitual =
      ReferenceTexts.referenceFiltersSpellRitual;
  static const String referenceFiltersSpellConcentration =
      ReferenceTexts.referenceFiltersSpellConcentration;
  static const String referenceFiltersMonsterSize =
      ReferenceTexts.referenceFiltersMonsterSize;
  static const String referenceFiltersType =
      ReferenceTexts.referenceFiltersType;
  static const String referenceFiltersChallengeRating =
      ReferenceTexts.referenceFiltersChallengeRating;
  static const String referenceFiltersAll = ReferenceTexts.referenceFiltersAll;
  static const String referenceFiltersYes = ReferenceTexts.referenceFiltersYes;
  static const String referenceFiltersNo = ReferenceTexts.referenceFiltersNo;
  static const String referenceSearchHintDefault =
      ReferenceTexts.referenceSearchHintDefault;
  static const String referenceSearchHintSpells =
      ReferenceTexts.referenceSearchHintSpells;
  static const String referenceSearchHintMonsters =
      ReferenceTexts.referenceSearchHintMonsters;
  static const String referenceSearchHintEquipment =
      ReferenceTexts.referenceSearchHintEquipment;
  static const String referenceSearchHintFeats =
      ReferenceTexts.referenceSearchHintFeats;
  static const String referenceSearchHintConditions =
      ReferenceTexts.referenceSearchHintConditions;
  static const String referenceSearchHintFavorites =
      ReferenceTexts.referenceSearchHintFavorites;
  static const String referenceSearchHintBeginnerRules =
      ReferenceTexts.referenceSearchHintBeginnerRules;
  static const String referenceSectionDescriptionTitle =
      ReferenceTexts.referenceSectionDescriptionTitle;
  static const String referenceSectionDescriptionSubtitle =
      ReferenceTexts.referenceSectionDescriptionSubtitle;
  static const String referenceLoading = ReferenceTexts.referenceLoading;
  static const String referenceError = ReferenceTexts.referenceError;
  static const String referenceItemNotFound =
      ReferenceTexts.referenceItemNotFound;
  static const String referenceItemNotFoundOffline =
      ReferenceTexts.referenceItemNotFoundOffline;
  static const String referenceCombatRulesTitle =
      ReferenceTexts.referenceCombatRulesTitle;
  static const String referenceCombatRulesSubtitle =
      ReferenceTexts.referenceCombatRulesSubtitle;
  static const String referenceMonsterTraitsTitle =
      ReferenceTexts.referenceMonsterTraitsTitle;
  static const String referenceMonsterTraitsSubtitle =
      ReferenceTexts.referenceMonsterTraitsSubtitle;
  static const String referenceMonsterActionsTitle =
      ReferenceTexts.referenceMonsterActionsTitle;
  static const String referenceMonsterActionsSubtitle =
      ReferenceTexts.referenceMonsterActionsSubtitle;
  static const String referenceSpellMetaTitle =
      ReferenceTexts.referenceSpellMetaTitle;
  static const String referenceSpellMetaSubtitle =
      ReferenceTexts.referenceSpellMetaSubtitle;
  static const String referenceSpellTextsTitle =
      ReferenceTexts.referenceSpellTextsTitle;
  static const String referenceSpellTextsSubtitle =
      ReferenceTexts.referenceSpellTextsSubtitle;
  static const String referenceEquipmentStatsTitle =
      ReferenceTexts.referenceEquipmentStatsTitle;
  static const String referenceEquipmentStatsSubtitle =
      ReferenceTexts.referenceEquipmentStatsSubtitle;
  static const String levelShort = 'Уровень';
  static const String schoolShort = 'Школа';
  static const String typeShort = 'Тип';
  static const String challengeRatingShort = 'КР';
  static const String referenceAbilityStrength = 'Сила';
  static const String referenceAbilityDexterity = 'Ловкость';
  static const String referenceAbilityConstitution = 'Телосложение';
  static const String referenceAbilityIntelligence = 'Интеллект';
  static const String referenceAbilityWisdom = 'Мудрость';
  static const String referenceAbilityCharisma = 'Харизма';
  static const String referenceAbilityStrengthShort = 'СИЛ';
  static const String referenceAbilityDexterityShort = 'ЛОВ';
  static const String referenceAbilityConstitutionShort = 'ТЕЛ';
  static const String referenceAbilityIntelligenceShort = 'ИНТ';
  static const String referenceAbilityWisdomShort = 'МУД';
  static const String referenceAbilityCharismaShort = 'ХАР';
  static const String referenceCastingTime = 'Время накладывания';
  static const String referenceRange = 'Дистанция';
  static const String referenceComponents = 'Компоненты';
  static const String referenceDuration = 'Длительность';
  static const String referenceConcentration = 'Концентрация';
  static const String referenceRitual = 'Ритуал';
  static const String referenceSize = 'Размер';
  static const String referenceClass = 'Класс';
  static const String referenceAlignment = 'Мировоззрение';
  static const String referenceArmorClass = 'Класс доспеха';
  static const String referenceHitPoints = 'Очки здоровья';
  static const String referenceHitDice = 'Кости хитов';
  static const String referenceSpeed = 'Скорость';
  static const String referenceChallengeRating = 'Рейтинг опасности';
  static const String referenceSenses = 'Чувства';
  static const String referenceLanguages = 'Языки';
  static const String referenceDamageResistances = 'Сопротивления';
  static const String referenceDamageImmunities = 'Иммунитеты';
  static const String referenceConditionImmunities = 'Иммунитеты к состояниям';
  static const String referenceCost = 'Стоимость';
  static const String referenceWeight = 'Вес';
  static const String referenceDamage = 'Урон';
  static const String referenceArmorFormula = 'Формула КД';
  static const String referenceStrengthRequirement = 'Требование силы';
  static const String referenceStealthDisadvantage = 'Помеха на Скрытность';
  static const String referenceProperties = 'Свойства';
  static const String referenceAbilities = 'Характеристики';
  static const Map<String, String> referenceHumanKeyMap = {
    'name': 'Название',
    'description': 'Описание',
    'desc': 'Описание',
    'text': 'Текст',
    'document title': 'Источник',
    'document url': 'Ссылка на источник',
    'document license url': 'Лицензия источника',
    'challenge xp': 'Опыт за опасность',
    'challenge rating xp': 'Опыт за опасность',
    'armor desc': 'Тип брони',
    'saving throws': 'Спасброски',
    'damage vulnerabilities': 'Уязвимости к урону',
    'damage resistances': 'Сопротивления урону',
    'damage immunities': 'Иммунитеты к урону',
    'condition immunities': 'Иммунитеты к состояниям',
    'special abilities': 'Особые способности',
    'bonus actions': 'Бонусные действия',
    'legendary actions': 'Легендарные действия',
    'reactions': 'Реакции',
    'actions': 'Действия',
    'image url': 'Изображение',
    'dnd class': 'Класс',
    'casting time': 'Время накладывания',
    'higher level': 'На высших уровнях',
    'damage type': 'Тип урона',
    'strength requirement': 'Требование силы',
    'stealth disadvantage': 'Помеха на скрытность',
    'base ac': 'Базовый КД',
    'ac string': 'Формула КД',
  };
  static const Map<String, String> referenceHumanValueMap = {
    'walk': 'ходьба',
    'fly': 'полет',
    'swim': 'плавание',
    'climb': 'лазание',
    'burrow': 'рытье',
    'aberration': 'аберрация',
    'beast': 'зверь',
    'celestial': 'небожитель',
    'construct': 'конструкт',
    'dragon': 'дракон',
    'elemental': 'элементаль',
    'fey': 'фей',
    'fiend': 'исчадие',
    'giant': 'великан',
    'humanoid': 'гуманоид',
    'monstrosity': 'монстр',
    'ooze': 'слизь',
    'plant': 'растение',
    'undead': 'нежить',
    'tiny': 'крошечный',
    'small': 'маленький',
    'medium': 'средний',
    'large': 'большой',
    'huge': 'огромный',
    'gargantuan': 'громадный',
  };
  static const String internetKeyword = 'интернет';
  static const String levelsSuffix = 'уровни';
  static const String levelSuffix = 'уровень';
  static const String schoolsSuffix = 'школы';
  static const String classesSuffix = 'классы';
  static const String typesSuffix = 'типы';
  static const String sizesSuffix = 'размеры';
  static const String referenceEffectsTitle =
      ReferenceTexts.referenceEffectsTitle;
  static const String referenceEffectsSubtitle =
      ReferenceTexts.referenceEffectsSubtitle;
  static const String referencePerceptionCommunicationTitle =
      ReferenceTexts.referencePerceptionCommunicationTitle;
  static const String referencePerceptionCommunicationSubtitle =
      ReferenceTexts.referencePerceptionCommunicationSubtitle;
  static const String referencePrerequisitesTitle =
      ReferenceTexts.referencePrerequisitesTitle;
  static const String referencePrerequisitesSubtitle =
      ReferenceTexts.referencePrerequisitesSubtitle;
  static const String referenceCategoryAdvancedSubtitle =
      ReferenceTexts.referenceCategoryAdvancedSubtitle;
  static const String castingTime = ReferenceTexts.castingTime;
  static const String range = ReferenceTexts.range;
  static const String components = ReferenceTexts.components;
  static const String duration = ReferenceTexts.duration;

  // Ошибки
  static const String errorOccurred = ErrorTexts.errorOccurred;
  static const String errorHttp400 = ErrorTexts.errorHttp400;
  static const String errorHttp401 = ErrorTexts.errorHttp401;
  static const String errorHttp403 = ErrorTexts.errorHttp403;
  static const String errorHttp404 = ErrorTexts.errorHttp404;
  static const String errorHttp500 = ErrorTexts.errorHttp500;
  static const String serverError = ErrorTexts.serverError;
  static const String unauthorized = ErrorTexts.unauthorized;
  static const String sessionExpired = ErrorTexts.sessionExpired;
  static const String invalidToken = ErrorTexts.invalidToken;
  static const String methodNotSupported = ErrorTexts.methodNotSupported;
  static const String noInternetConnection = ErrorTexts.noInternetConnection;
  static const String serverNotResponding = ErrorTexts.serverNotResponding;
  static const String invalidServerResponse = ErrorTexts.invalidServerResponse;
  static const String failedToLoadOffline = ErrorTexts.failedToLoadOffline;
  static const String unknownReferenceCategory =
      'Неизвестная категория: {categoryId}';

  // Всплывающие уведомления (плашка под вырезом камеры)
  static const String toastSuccessTitle = UiTexts.toastSuccessTitle;
  static const String toastErrorTitle = UiTexts.toastErrorTitle;
  static const String toastWarningTitle = UiTexts.toastWarningTitle;
  static const String toastInfoTitle = UiTexts.toastInfoTitle;

  // Общие модальные диалоги (подписи / кнопки)
  static const String numericPickerSubtitle = UiTexts.numericPickerSubtitle;
  static const String numericRange = UiTexts.numericRange;
  static const String dialogDone = UiTexts.dialogDone;

  // Настройки
  static const String darkTheme = SettingsTexts.darkTheme;
  static const String logoutFromAccount = SettingsTexts.logoutFromAccount;
  static const String appCopyrightNotice = SettingsTexts.appCopyrightNotice;
  static const String settingsAppearanceTitle =
      SettingsTexts.settingsAppearanceTitle;
  static const String settingsAppearanceSubtitle =
      SettingsTexts.settingsAppearanceSubtitle;
  static const String settingsAccountTitle = SettingsTexts.settingsAccountTitle;
  static const String settingsAccountSubtitle =
      SettingsTexts.settingsAccountSubtitle;
  static const String logoutError = SettingsTexts.logoutError;
  static const String appVersion = SettingsTexts.appVersion;
  static const String roleRequired = UiTexts.roleRequired;
  static const String imageTooLarge = UiTexts.imageTooLarge;
  static const String imageTooLargeAfterProcessing =
      UiTexts.imageTooLargeAfterProcessing;
  static const String register = AuthTexts.register;
  static const String cannotSelectCharacter = UiTexts.cannotSelectCharacter;

  // Регистрация
  static const String passwordsDoNotMatch =
      RegistrationTexts.passwordsDoNotMatch;
  static const String realName = RegistrationTexts.realName;
  static const String age = RegistrationTexts.age;
  static const String ageRange = RegistrationTexts.ageRange;
  static const String experience = RegistrationTexts.experience;
  static const String selectOption = RegistrationTexts.selectOption;
  static const String role = RegistrationTexts.role;
  static const String registerTitle = AuthTexts.registerTitle;
  static const String registerSubtitle = AuthTexts.registerSubtitle;
  static const String emailLabel = RegistrationTexts.emailLabel;
  static const String emailRequired = RegistrationTexts.emailRequired;
  static const String emailInvalid = RegistrationTexts.emailInvalid;
  static const String birthDateLabel = RegistrationTexts.birthDateLabel;
  static const String birthDateHint = RegistrationTexts.birthDateHint;
  static const String birthDateInvalid = RegistrationTexts.birthDateInvalid;
  static const String usernameTaken = RegistrationTexts.usernameTaken;
  static const String passwordLatinRequired =
      RegistrationTexts.passwordLatinRequired;
  static const String registerPasswordHintTitle =
      RegistrationTexts.registerPasswordHintTitle;
  static const String registerPasswordHintSubtitle =
      RegistrationTexts.registerPasswordHintSubtitle;
  static const String registerExperienceHintTitle =
      RegistrationTexts.registerExperienceHintTitle;
  static const String registerExperienceHintSubtitle =
      RegistrationTexts.registerExperienceHintSubtitle;
  static const String registerRoleHintTitle =
      RegistrationTexts.registerRoleHintTitle;
  static const String registerRoleHintSubtitle =
      RegistrationTexts.registerRoleHintSubtitle;

  // Сессии детали
  static const String participants = SessionUiTexts.participants;
  static const String changeCharacterTitle =
      SessionUiTexts.changeCharacterTitle;
  static const String changeCharacterConfirm =
      SessionUiTexts.changeCharacterConfirm;
  static const String characterLoadError = SessionUiTexts.characterLoadError;

  // Друзья
  static const String friends = FriendTexts.friends;
  static const String mutualFriends = FriendUiTexts.mutualFriends;
  static const String friendsFilterAll = FriendUiTexts.friendsFilterAll;
  static const String friendsFilterOnline = FriendUiTexts.friendsFilterOnline;
  static const String noFriendsOnline = FriendUiTexts.noFriendsOnline;
  static const String noFriends = FriendUiTexts.noFriends;
  static const String avatarUpdated = FriendUiTexts.avatarUpdated;
  static const String avatar = FriendUiTexts.avatar;
  static const String changeAvatar = FriendUiTexts.changeAvatar;
  static const String details = FriendUiTexts.details;
  static const String friendProfileSendMessage =
      FriendUiTexts.friendProfileSendMessage;
  static const String editProfile = FriendUiTexts.editProfile;
  static const String addFriend = FriendTexts.addFriend;
  static const String enterFriendLogin = FriendTexts.enterFriendLogin;
  static const String friendLogin = FriendTexts.friendLogin;

  // Лобби
  static const String lobby = GameplayTexts.lobby;
  static const String lobbySubtitle = GameplayTexts.lobbySubtitle;
  static const String ready = GameplayTexts.ready;
  static const String notReady = GameplayTexts.notReady;
  static const String markAsReady = GameplayTexts.markAsReady;
  static const String markAsNotReady = GameplayTexts.markAsNotReady;
  static const String startGame = GameplayTexts.startGame;
  static const String allPlayersReady = GameplayTexts.allPlayersReady;
  static const String waitingForPlayers = GameplayTexts.waitingForPlayers;
  static const String cannotStartGame = GameplayTexts.cannotStartGame;

  // Чат
  static const String chat = GameplayTexts.chat;
  static const String enterMessage = GameplayTexts.enterMessage;
  static const String sendMessage = GameplayTexts.sendMessage;
  static const String noMessages = GameplayTexts.noMessages;
  static const String systemMessage = GameplayTexts.systemMessage;
  static const String diceRoll = GameplayTexts.diceRoll;
  static const String chatRetryTap = 'Нажми, чтобы повторить';
  static const String chatRollFallbackLabel = 'Бросок';
  static const String chatLevelShortLabel = 'lvl';
  static const String chatEnableNotifications = 'Включить уведомления';
  static const String chatDisableNotifications = 'Выключить уведомления';
  static const String chatFilterAll = 'Все';
  static const String chatFilterChat = 'Чат';
  static const String chatFilterSystem = 'Система';
  static const String chatFilterDice = 'Броски';
  static const String chatNoMessagesYet = 'Сообщений пока нет';
  static const String chatOpenCharacterEditFailed =
      'Не удалось открыть персонажа для редактирования';
  static const String chatOpenCharacterSheetFailed =
      'Не удалось открыть лист персонажа';
  static const String chatNoCharacterToSend = 'Нет персонажа для отправки';
  static const String sendCharacterSheetTooltip = 'Отправить лист персонажа';
  static const String speedFeetShort = 'фт';
  static const String spellSlotsTitle = 'Ячейки заклинаний';
  static const String spellSlotCellLabel = 'Ячейка {level}';
  static const String perceptionSkill = 'Внимательность';
  static const String loginAccountTitle = 'Вход в аккаунт';
  static const String loginAccountSubtitle =
      'Введите обязательные поля, чтобы продолжить';
  static const String diceResultTotalLabel = 'Итого: ';
  static const String diceReadyToRoll = 'Готов к броску';
  static const String diceRollSetupHint =
      'Выбери куб, количество и модификатор.';
  static const String diceRolledLabel = 'Выпало: {value}';
  static const String rolesSelectAtLeastOne =
      'Должна быть выбрана хотя бы одна роль';
  static const String diceCountLabel = 'Кубов';
  static const String diceModifierLabel = 'Модиф.';
  static const String diceRolling = 'Бросаем...';
  static const String diceThrow = 'Бросить';
  static const String diceHistoryTitle = 'История';
  static const String diceHistoryEmptyHint =
      'Сделай первый бросок — здесь появятся результаты.';
  static const String diceHistoryMore =
      'Ещё {count}… (прокрути экран, чтобы увидеть всё)';

  // Журнал
  static const String journal = GameplayTexts.journal;
  static const String journalSubtitle = GameplayTexts.journalSubtitle;
  static const String createJournalEntry = GameplayTexts.createJournalEntry;
  static const String createJournalEntryDialogSubtitle =
      GameplayTexts.createJournalEntryDialogSubtitle;
  static const String journalEntryCreateAction =
      GameplayTexts.journalEntryCreateAction;
  static const String journalEntryTitle = GameplayTexts.journalEntryTitle;
  static const String enterJournalTitle = GameplayTexts.enterJournalTitle;
  static const String journalEntryDescription =
      GameplayTexts.journalEntryDescription;
  static const String enterJournalDescription =
      GameplayTexts.enterJournalDescription;
  static const String journalEntryLoot = GameplayTexts.journalEntryLoot;
  static const String enterJournalLoot = GameplayTexts.enterJournalLoot;
  static const String noJournalEntries = GameplayTexts.noJournalEntries;
  static const String createFirstJournalEntry =
      GameplayTexts.createFirstJournalEntry;
  static const String journalFilterAll = GameplayTexts.journalFilterAll;
  static const String journalFilterManual = GameplayTexts.journalFilterManual;
  static const String journalFilterNotes = GameplayTexts.journalFilterNotes;
  static const String journalFilterSystem = GameplayTexts.journalFilterSystem;
  static const String journalFilterEmptyCategory =
      GameplayTexts.journalFilterEmptyCategory;
  static const String journalCampaignNoteSectionTitle =
      SessionUiTexts.journalCampaignNoteSectionTitle;
  static const String journalCampaignNoteSectionSubtitle =
      SessionUiTexts.journalCampaignNoteSectionSubtitle;

  static String journalEventHeadline(String? eventType) =>
      JournalEventTexts.headlineFor(eventType);

  static const String journalTimeToday = SessionUiTexts.journalTimeToday;
  static const String journalTimeYesterday =
      SessionUiTexts.journalTimeYesterday;
  static const String journalTimeDaysAgo = SessionUiTexts.journalTimeDaysAgo;

  static const String lobbyReadinessSectionTitle =
      SessionUiTexts.lobbyReadinessSectionTitle;
  static const String lobbyPlaySectionTitle =
      SessionUiTexts.lobbyPlaySectionTitle;
  static const String lobbyViewCharacterSheet =
      SessionUiTexts.lobbyViewCharacterSheet;
  static const String lobbyParticipantActive =
      SessionUiTexts.lobbyParticipantActive;
  static const String lobbyParticipantInactive =
      SessionUiTexts.lobbyParticipantInactive;

  static const String hp = CharacterEditorTexts.hp;
  static const String enterName = CharacterEditorTexts.enterName;

  // Выбор персонажа
  static const String selectCharacter = CharacterTexts.selectCharacter;
  static const String selectCharacterForSession =
      CharacterTexts.selectCharacterForSession;
  static const String choose = CharacterTexts.choose;
  static const String noCharacters = CharacterTexts.noCharacters;
  static const String createCharacterInSection =
      CharacterTexts.createCharacterInSection;

  // Приветствие
  static const String lightTheme = UiTexts.lightTheme;
  static const String appName = UiTexts.appName;
  static const String appDescription = UiTexts.appDescription;

  // Сообщения об ошибках и успехе
  static const String errorPrefix = UiTexts.errorPrefix;
  static const String profileUpdateError = ProfileTexts.profileUpdateError;
  static const String profileUpdated = ProfileTexts.profileUpdated;
  static const String usernameCannotBeEmpty = UiTexts.usernameCannotBeEmpty;
  static const String save = UiTexts.save;
  static const String requestSent = UiTexts.requestSent;
  static const String requestAccepted = UiTexts.requestAccepted;
  static const String requestDeclined = UiTexts.requestDeclined;
  static const String requestCancelled = UiTexts.requestCancelled;
  static const String enterOldPassword = UiTexts.enterOldPassword;
  static const String enterNewPassword = UiTexts.enterNewPassword;
  static const String newPasswordMinLength = UiTexts.newPasswordMinLength;
  static const String repeatNewPassword = UiTexts.repeatNewPassword;
  static const String passwordsDoNotMatchError =
      UiTexts.passwordsDoNotMatchError;
  static const String passwordChangeError = UiTexts.passwordChangeError;
  static const String newPasswordMustDifferFromOld =
      UiTexts.newPasswordMustDifferFromOld;
  static const String ageMustBeInteger = UiTexts.ageMustBeInteger;
  static const String deleteQuestion = UiTexts.deleteQuestion;
  static const String deleteCharacterQuestion = UiTexts.deleteCharacterQuestion;
  static const String friendRemoved = FriendUiTexts.friendRemoved;
  static const String userRemovedFromFriends =
      FriendUiTexts.userRemovedFromFriends;
  static const String saveError = UiTexts.saveError;
  static const String unavailableTitle = UiTexts.unavailableTitle;
  static const String deleteItemQuestion = UiTexts.deleteItemQuestion;
  static const String deleteEquipmentItemConfirm =
      UiTexts.deleteEquipmentItemConfirm;
  static const String deleteFromFriendsQuestion =
      UiTexts.deleteFromFriendsQuestion;
  static const String invalidFriendId = FriendUiTexts.invalidFriendId;
  static const String deleteAction = UiTexts.deleteAction;
  static const String addTooltip = UiTexts.addTooltip;
  static const String joinByCodeTooltip = UiTexts.joinByCodeTooltip;
  static const String editProfileTooltip = UiTexts.editProfileTooltip;
  static const String standardArrayTooltip = UiTexts.standardArrayTooltip;
  static const String roll4d6Tooltip = UiTexts.roll4d6Tooltip;
  static const String enterSessionCodePlaceholder =
      SessionUiTexts.enterSessionCodePlaceholder;
  static const String friendLoginPlaceholder =
      FriendUiTexts.friendLoginPlaceholder;
  static const String addFriendAlreadyFriend =
      FriendUiTexts.addFriendAlreadyFriend;
  static const String addFriendAlreadyPending =
      FriendUiTexts.addFriendAlreadyPending;
  static const String addFriendCannotAddSelf =
      FriendUiTexts.addFriendCannotAddSelf;
  static const String characterNameLabel =
      CharacterEditorTexts.characterNameLabel;
  static const String oldPasswordLabel = UiTexts.oldPasswordLabel;
  static const String newPasswordLabel = UiTexts.newPasswordLabel;
  static const String repeatPasswordLabel = UiTexts.repeatPasswordLabel;
  static const String usernameLabel = UiTexts.usernameLabel;
  static const String inviteCodeLabel = SessionUiTexts.inviteCodeLabel;
  static const String sessionJoinBlockedActive =
      SessionUiTexts.sessionJoinBlockedActive;
  static const String inviteDeclinedSuccess =
      SessionUiTexts.inviteDeclinedSuccess;
  static const String sessionStatusScheduled =
      SessionUiTexts.sessionStatusScheduled;
  static const String sessionStatusRunning =
      SessionUiTexts.sessionStatusRunning;
  static const String sessionJoinButtonRunning =
      SessionUiTexts.sessionJoinButtonRunning;
  static const String participantsSlotsLabel =
      SessionUiTexts.participantsSlotsLabel;
  static const String sessionTilePlayersCountCompact =
      SessionUiTexts.sessionTilePlayersCountCompact;
  static const String sessionTileCampaignAuthorLabel =
      SessionUiTexts.sessionTileCampaignAuthorLabel;
  static const String lobbyPlayersLimitTitle =
      SessionUiTexts.lobbyPlayersLimitTitle;
  static const String lobbyPlayersLimitSubtitle =
      SessionUiTexts.lobbyPlayersLimitSubtitle;
  static const String lobbyPlayersMaxLabel =
      SessionUiTexts.lobbyPlayersMaxLabel;
  static const String lobbyStartSessionFailed =
      SessionUiTexts.lobbyStartSessionFailed;
  static const String lobbyGameAlreadyRunning =
      SessionUiTexts.lobbyGameAlreadyRunning;
  static const String lobbyStreamPermissionHint =
      SessionUiTexts.lobbyStreamPermissionHint;
  static const String chatSelectCharacterTitle =
      SessionUiTexts.chatSelectCharacterTitle;
  static const String chatSelectCharacterSubtitle =
      SessionUiTexts.chatSelectCharacterSubtitle;
  static const String chatNoCharactersYet = SessionUiTexts.chatNoCharactersYet;
  static const String characterNotSelectedForSession =
      SessionUiTexts.characterNotSelectedForSession;
  static const String lobbyReadyButton = SessionUiTexts.lobbyReadyButton;
  static const String lobbyNotReadyButton = SessionUiTexts.lobbyNotReadyButton;
  static const String lobbyPrepareButton = SessionUiTexts.lobbyPrepareButton;
  static const String lobbySelectCharacterButton =
      SessionUiTexts.lobbySelectCharacterButton;
  static const String lobbyChangeCharacterButton =
      SessionUiTexts.lobbyChangeCharacterButton;
  static const String kickParticipantTooltip =
      SessionUiTexts.kickParticipantTooltip;

  static const String addParticipantsTitle =
      SessionUiTexts.addParticipantsTitle;
  static const String addParticipantsFromFriendsTitle =
      SessionUiTexts.addParticipantsFromFriendsTitle;
  static const String addParticipantsFromFriendsSubtitle =
      SessionUiTexts.addParticipantsFromFriendsSubtitle;

  static const String addParticipantsBlockFriendsTitle =
      SessionUiTexts.addParticipantsBlockFriendsTitle;
  static const String addParticipantsBlockFriendsSubtitle =
      SessionUiTexts.addParticipantsBlockFriendsSubtitle;

  static const String lobbyCampaignDescriptionEmpty =
      SessionUiTexts.lobbyCampaignDescriptionEmpty;
  static const String lobbyParticipantCharacterOwner =
      SessionUiTexts.lobbyParticipantCharacterOwner;
  static const String lobbyPlayersLimitButtonLabel =
      SessionUiTexts.lobbyPlayersLimitButtonLabel;
  static const String lobbyMasterChangedPlayerCap =
      SessionUiTexts.lobbyMasterChangedPlayerCap;
  static const String lobbySavePlayerCapFailed =
      SessionUiTexts.lobbySavePlayerCapFailed;
  static const String weaponProficiencyTitle =
      CharacterEditorTexts.weaponProficiencyTitle;
  static const String strengthShort = CharacterEditorTexts.strengthShort;
  static const String dexterityShort = CharacterEditorTexts.dexterityShort;
  static const String levelText = CharacterEditorTexts.levelText;
  static const String requiresConcentration = UiTexts.requiresConcentration;
  static const String ritual = UiTexts.ritual;
  static const String rolePendingPlaceholderShort =
      ProfileTexts.rolePendingPlaceholderShort;
  static const String rolesLockedUntilGameTableToast =
      SettingsTexts.rolesLockedUntilGameTableToast;
  static const String rolesLockedUntilGameTableDetail =
      SettingsTexts.rolesLockedUntilGameTableDetail;

  static const String profile = ProfileTexts.profile;
  static const String profileSubtitle = ProfileTexts.profileSubtitle;
  static const String profileSettingsTitle = SettingsTexts.profileSettingsTitle;
  static const String profileSettingsSubtitle =
      SettingsTexts.profileSettingsSubtitle;
  static const String profileSettingsInfoTitle =
      SettingsTexts.profileSettingsInfoTitle;
  static const String profileSettingsInfoSubtitle =
      SettingsTexts.profileSettingsInfoSubtitle;
  static const String profileSettingsPasswordTitle =
      SettingsTexts.profileSettingsPasswordTitle;
  static const String profileSettingsPasswordSubtitle =
      SettingsTexts.profileSettingsPasswordSubtitle;
  static const String profileSettingsRolesTitle =
      SettingsTexts.profileSettingsRolesTitle;
  static const String profileSettingsRolesSubtitle =
      SettingsTexts.profileSettingsRolesSubtitle;

  /// Однострочные подписи для списка настроек (без второй строки)
  static const String settingsRowEditProfile =
      SettingsTexts.settingsRowEditProfile;
  static const String settingsRowChangePassword =
      SettingsTexts.settingsRowChangePassword;
  static const String settingsRowManageRoles =
      SettingsTexts.settingsRowManageRoles;
  static const String characters = CharacterEditorTexts.characters;
  static const String charactersFavoritesBadgeHint =
      CharacterEditorTexts.charactersFavoritesBadgeHint;
  static const String charactersSubtitle =
      CharacterEditorTexts.charactersSubtitle;
  static const String cannotRemoveLastRole = UiTexts.cannotRemoveLastRole;
  static const String roleUpdateError = UiTexts.roleUpdateError;
  static const String roleAdded = UiTexts.roleAdded;
  static const String roleRemoved = UiTexts.roleRemoved;
  static const String profileEditTitle = ProfileTexts.profileEditTitle;
  static const String profileEditSubtitle = ProfileTexts.profileEditSubtitle;
  static const String passwordChangeTitle = ProfileTexts.passwordChangeTitle;
  static const String profileAndPasswordUpdated =
      ProfileTexts.profileAndPasswordUpdated;
  static const String createFirstCharacterShort =
      CharacterEditorTexts.createFirstCharacterShort;
  static const String addFriendTitle = FriendUiTexts.addFriendTitle;
  static const String friendRequestSendFailed =
      FriendUiTexts.friendRequestSendFailed;
  static const String friendRemoveFailed = FriendUiTexts.friendRemoveFailed;
  static const String addFriendSubtitle = FriendUiTexts.addFriendSubtitle;
  static const String registrationDate = ProfileTexts.registrationDate;
  static const String deleting = FriendUiTexts.deleting;
  static const String incomingRequests = FriendUiTexts.incomingRequests;
  static const String outgoingRequests = FriendUiTexts.outgoingRequests;
  static const String levelPrefix = CharacterEditorTexts.levelPrefix;

  /// Короткая подпись уровня на карточке персонажа в профиле
  static String characterCardLevelShort(int level) =>
      '${CharacterEditorTexts.levelShortPrefix} $level';
  static const String enterCode = SessionUiTexts.enterCode;
  static const String saveErrorPrefix = UiTexts.saveErrorPrefix;
  static const String characterCreationOnlyForPlayers =
      CharacterEditorTexts.characterCreationOnlyForPlayers;
  static const String newCharacter = CharacterEditorTexts.newCharacter;
  static const String editCharacter = CharacterEditorTexts.editCharacter;
  static const String characterCardMenuTooltip =
      CharacterEditorTexts.characterCardMenuTooltip;
  static const String characterCardMenuAddFavorite =
      CharacterEditorTexts.characterCardMenuAddFavorite;
  static const String characterCardMenuRemoveFavorite =
      CharacterEditorTexts.characterCardMenuRemoveFavorite;
  static const String basicInfo = CharacterEditorTexts.basicInfo;
  static const String basicInfoSubtitle =
      CharacterEditorTexts.basicInfoSubtitle;
  static const String levelRange = CharacterEditorTexts.levelRange;
  static const String raceAndClass = CharacterEditorTexts.raceAndClass;
  static const String raceAndClassSubtitle =
      CharacterEditorTexts.raceAndClassSubtitle;
  static const String race = CharacterEditorTexts.race;
  static const String selectRace = CharacterEditorTexts.selectRace;
  static const String characterClass = CharacterEditorTexts.characterClass;
  static const String selectClass = CharacterEditorTexts.selectClass;
  static const String backgroundFull = CharacterEditorTexts.backgroundFull;
  static const String alignmentFull = CharacterEditorTexts.alignmentFull;
  static const String abilitiesTitle = CharacterEditorTexts.abilitiesTitle;
  static const String abilitiesSubtitle =
      CharacterEditorTexts.abilitiesSubtitleFlexible;
  static const String abilitiesSubtitleEditSaved =
      CharacterEditorTexts.abilitiesSubtitleEditSaved;

  static String pointBuyRemainingPill(int remaining) =>
      CharacterEditorTexts.pointBuyRemainingPillLabel(remaining);

  static const String abilitiesResetPointBuyTooltip =
      CharacterEditorTexts.abilitiesResetPointBuyTooltip;
  static const String statsSectionTitle =
      CharacterEditorTexts.statsSectionTitle;
  static const String abilitiesSheetSubtitle =
      CharacterEditorTexts.abilitiesSheetSubtitle;
  static const String savingThrowsSheetSubtitle =
      CharacterEditorTexts.savingThrowsSheetSubtitle;
  static const String conditionsSheetSubtitle =
      CharacterEditorTexts.conditionsSheetSubtitle;
  static const String abilitiesRange = CharacterEditorTexts.abilitiesRange;
  static const String modifier = CharacterEditorTexts.modifier;
  static const String createCharacter = CharacterEditorTexts.createCharacter;

  /// Подсказки создания персонажа (лист теории формы и tooltips «?»)
  static const String characterCreationTheoryHelpTooltipBasicInfo =
      CharacterCreationTheoryTexts.helpTooltipBasicInfo;
  static const String characterCreationTheoryHelpTooltipRaceAndClass =
      CharacterCreationTheoryTexts.helpTooltipRaceAndClass;
  static const String characterCreationTheoryHelpTooltipAbilities =
      CharacterCreationTheoryTexts.helpTooltipAbilities;
  static const String characterCreationTheoryHelpSemanticsHint =
      CharacterCreationTheoryTexts.helpSemanticsHint;
  static const String characterCreationTheorySheetCloseTooltip =
      CharacterCreationTheoryTexts.theorySheetCloseButtonTooltip;

  static const String characterCreationTheoryBasicLeadTitle =
      CharacterCreationTheoryTexts.basicTheoryLeadTitle;
  static const String characterCreationTheoryBasicLeadSubtitle =
      CharacterCreationTheoryTexts.basicTheoryLeadSubtitle;
  static const List<String> characterCreationTheoryBasicBullets =
      CharacterCreationTheoryTexts.basicTheoryBullets;

  static const String characterCreationTheoryRaceLeadTitle =
      CharacterCreationTheoryTexts.raceTheoryLeadTitle;
  static const String characterCreationTheoryRaceLeadSubtitle =
      CharacterCreationTheoryTexts.raceTheoryLeadSubtitle;
  static const List<String> characterCreationTheoryRaceBullets =
      CharacterCreationTheoryTexts.raceTheoryBullets;

  static const String characterCreationTheoryAbilitiesLeadTitle =
      CharacterCreationTheoryTexts.abilitiesTheoryLeadTitle;
  static const String characterCreationTheoryAbilitiesLeadSubtitle =
      CharacterCreationTheoryTexts.abilitiesTheoryLeadSubtitle;
  static const String characterCreationTheoryAbilitiesModifierBlock =
      CharacterCreationTheoryTexts.abilitiesModifierBlock;
  static const List<String> characterCreationTheoryAbilitiesAbbrevBullets =
      CharacterCreationTheoryTexts.abilitiesAbbreviationsEmphasisBullets;
  static const String characterCreationTheoryAbilitiesDiceTitle =
      CharacterCreationTheoryTexts.abilitiesDiceMethodsTitle;
  static const String characterCreationTheoryAbilitiesDiceNote =
      CharacterCreationTheoryTexts.abilitiesDiceNote;

  static const String characterCreationTheorySupplementaryTitle =
      CharacterCreationTheoryTexts.supplementaryRulesSectionTitle;
  static const String characterCreationTheorySupplementarySubtitle =
      CharacterCreationTheoryTexts.supplementaryRulesSectionSubtitle;
  static const String characterCreationTheorySupplementaryLoading =
      CharacterCreationTheoryTexts.supplementaryRulesLoadingHint;
  static const String characterCreationTheorySupplementaryUnavailable =
      CharacterCreationTheoryTexts.supplementaryRulesUnavailable;
  static const String characterCreationTheorySupplementaryFootnote =
      CharacterCreationTheoryTexts.supplementaryRulesFootnote;
  static const String characterCreationTheorySupplementaryLoadFullButton =
      CharacterCreationTheoryTexts.supplementaryRulesLoadFullButton;
  static const String characterCreationTheorySupplementaryLoadingFullHint =
      CharacterCreationTheoryTexts.supplementaryRulesLoadingFullHint;
  static const String characterCreationTheorySupplementaryFullLoadFailed =
      CharacterCreationTheoryTexts.supplementaryRulesFullLoadFailed;

  /// Короткая подсказка что упрощённая форма — только первый шаг
  static const String characterCreationQuickBannerTitle =
      CharacterEditorTexts.characterCreationQuickBannerTitle;
  static const String characterCreationQuickBannerSubtitle =
      CharacterEditorTexts.characterCreationQuickBannerSubtitle;
  static const String characterCreationQuickBannerBody =
      CharacterEditorTexts.characterCreationQuickBannerBody;

  /// Подсказки по блокам листа персонажа
  static const String characterSheetTheoryHelpTooltipSkills =
      CharacterSheetTheoryTexts.helpTooltipSkills;
  static const String characterSheetTheoryHelpTooltipAttacks =
      CharacterSheetTheoryTexts.helpTooltipAttacks;
  static const String characterSheetTheoryHelpTooltipMagic =
      CharacterSheetTheoryTexts.helpTooltipMagic;
  static const String characterSheetTheoryHelpTooltipInventory =
      CharacterSheetTheoryTexts.helpTooltipInventory;

  static const String characterSheetTheorySkillsLeadTitle =
      CharacterSheetTheoryTexts.skillsLeadTitle;
  static const String characterSheetTheorySkillsLeadSubtitle =
      CharacterSheetTheoryTexts.skillsLeadSubtitle;
  static const List<String> characterSheetTheorySkillsBullets =
      CharacterSheetTheoryTexts.skillsBullets;

  static const String characterSheetTheoryAttacksLeadTitle =
      CharacterSheetTheoryTexts.attacksLeadTitle;
  static const String characterSheetTheoryAttacksLeadSubtitle =
      CharacterSheetTheoryTexts.attacksLeadSubtitle;
  static const List<String> characterSheetTheoryAttacksBullets =
      CharacterSheetTheoryTexts.attacksBullets;

  static const String characterSheetTheoryMagicLeadTitle =
      CharacterSheetTheoryTexts.magicLeadTitle;
  static const String characterSheetTheoryMagicLeadSubtitle =
      CharacterSheetTheoryTexts.magicLeadSubtitle;
  static const List<String> characterSheetTheoryMagicBullets =
      CharacterSheetTheoryTexts.magicBullets;

  static const String characterSheetTheoryInventoryLeadTitle =
      CharacterSheetTheoryTexts.inventoryLeadTitle;
  static const String characterSheetTheoryInventoryLeadSubtitle =
      CharacterSheetTheoryTexts.inventoryLeadSubtitle;
  static const List<String> characterSheetTheoryInventoryBullets =
      CharacterSheetTheoryTexts.inventoryBullets;

  // Диалоги персонажа (редактор)
  static const String newAttack = CharacterEditorTexts.newAttack;
  static const String editAttack = CharacterEditorTexts.editAttack;
  static const String currencyTitle = CharacterEditorTexts.currencyTitle;
  static const String currencyCopper = CharacterEditorTexts.currencyCopper;
  static const String currencySilver = CharacterEditorTexts.currencySilver;
  static const String currencyElectrum = CharacterEditorTexts.currencyElectrum;
  static const String currencyGold = CharacterEditorTexts.currencyGold;
  static const String currencyPlatinum = CharacterEditorTexts.currencyPlatinum;
  static const String equipmentNameLabel =
      CharacterEditorTexts.equipmentNameLabel;
  static const String equipmentNameHint =
      CharacterEditorTexts.equipmentNameHint;
  static const String attackNameLabel = CharacterEditorTexts.attackNameLabel;
  static const String attackAbilityShortLabel =
      CharacterEditorTexts.attackAbilityShortLabel;
  static const String attackBonusOptionalLabel =
      CharacterEditorTexts.attackBonusOptionalLabel;
  static const String attackBonusAutoHint =
      CharacterEditorTexts.attackBonusAutoHint;
  static const String damageLabel = CharacterEditorTexts.damageLabel;
  static const String damageHintShort = CharacterEditorTexts.damageHintShort;
  static const String damageTypeLabel = CharacterEditorTexts.damageTypeLabel;
  static const String damageTypeHintShort =
      CharacterEditorTexts.damageTypeHintShort;
  static const String attackNotesLabel = CharacterEditorTexts.attackNotesLabel;
  static const String defaultAttackName =
      CharacterEditorTexts.defaultAttackName;

  // Общие UI
  static const String notificationsPanelTitle =
      NotificationTexts.notificationsPanelTitle;
  static const String notificationsMarkAllReadTooltip =
      NotificationTexts.notificationsMarkAllReadTooltip;
  static const String notificationsClearAllTooltip =
      NotificationTexts.notificationsClearAllTooltip;
  static const String notificationsEmptyTitle =
      NotificationTexts.notificationsEmptyTitle;
  static const String notificationsEmptySubtitle =
      NotificationTexts.notificationsEmptySubtitle;
  static const String notificationsStatusNew =
      NotificationTexts.notificationsStatusNew;
  static const String notificationsStatusRead =
      NotificationTexts.notificationsStatusRead;
  static const String notificationsBellTooltip =
      NotificationTexts.notificationsBellTooltip;
  static const String notificationSessionInviteTitle =
      NotificationTexts.notificationSessionInviteTitle;
  static const String notificationDmChatTitle =
      NotificationTexts.notificationDmChatTitle;
  static const String notificationGenericUserName =
      NotificationTexts.notificationGenericUserName;
  static const String notificationGenericPlayerName =
      NotificationTexts.notificationGenericPlayerName;
  static const String notificationChatTitle =
      NotificationTexts.notificationChatTitle;
  static const String notificationAdventureFallback =
      NotificationTexts.notificationAdventureFallback;
  static const String notificationOpenChatFailed =
      NotificationTexts.notificationOpenChatFailed;
  static const String notificationUnknownSession =
      NotificationTexts.notificationUnknownSession;
  static const String notificationInviteBodyTemplate =
      NotificationTexts.notificationInviteBodyTemplate;
  static const String notificationInviteActionText =
      NotificationTexts.notificationInviteActionText;
  static const String notificationChatDmBodyTemplate =
      NotificationTexts.notificationChatDmBodyTemplate;
  static const String notificationChatCampaignBodyTemplate =
      NotificationTexts.notificationChatCampaignBodyTemplate;
  static const String notificationChatCampaignPrefix =
      NotificationTexts.notificationChatCampaignPrefix;
  static const String partialDataWarning = NotificationTexts.partialDataWarning;

  static String notificationInviteBody({
    required String inviter,
    required String session,
  }) {
    return notificationInviteBodyTemplate
        .replaceAll('{inviter}', inviter)
        .replaceAll('{session}', session);
  }

  static String notificationChatDmBody(String sender) {
    return notificationChatDmBodyTemplate.replaceAll('{sender}', sender);
  }

  static String notificationChatCampaignBody(String session) {
    return notificationChatCampaignBodyTemplate.replaceAll(
        '{session}', session);
  }
}
