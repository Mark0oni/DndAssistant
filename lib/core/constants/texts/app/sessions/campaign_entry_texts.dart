/// Строки экрана входа на вкладку «Кампании» (выбор роли, подсказка новичку)
class CampaignEntryTexts {
  CampaignEntryTexts._();

  // Заголовок и подзаголовок шага выбора роли
  /// Подзаголовок экрана «Игровой стол»: о чём этот шаг
  static const String entryScreenSectionTitle = 'Выбери свою роль';

  /// Части подзаголовка для [Text.rich]: выделение «Мастером» и «Игроком»
  static const String entryScreenSubtitleBecomeLead = 'Стань ';
  static const String entryScreenSubtitleBoldMaster = 'Мастером';
  static const String entryScreenSubtitleBetweenRoles = ' или ';
  static const String entryScreenSubtitleBoldPlayer = 'Игроком';
  static const String entryScreenSubtitleTail = ' или все сразу';

  /// Полная строка без разметки (тосты, семантика)
  static const String entryScreenSectionSubtitle =
      '$entryScreenSubtitleBecomeLead$entryScreenSubtitleBoldMaster$entryScreenSubtitleBetweenRoles$entryScreenSubtitleBoldPlayer$entryScreenSubtitleTail';

  // Подсказка для новичка (уровень «Новичок»)
  /// Блок для новичка (профиль с уровнем «Новичок»)
  static const String beginnerOfferTitle = 'Впервые знакомишься с игрой?';
  static const String beginnerOfferSubtitle =
      'Загляни в справочник с правилами или останься и отметь роли — как удобнее';
  static const String beginnerOpenReference = 'Открыть справочник';
  static const String beginnerStayHere = 'Остаться здесь';

  // Карточки «Мастер» / «Игрок»
  /// Подписи к карточкам ролей (коротко, дружески, на «ты»)
  static const String roleCardMasterHint =
      'Свои столы, лобби и создание кампаний';
  static const String roleCardPlayerHint =
      'Приглашения, чужие кампании и вход по коду';

  // Переход к списку кампаний
  /// Основное действие
  static const String continueToCampaignList = 'К списку кампаний';
}
