/// Строки экрана редактора персонажа
class CharacterEditorTexts {
  CharacterEditorTexts._();

  // Подзаголовки секций на листе (навыки, атаки, магия, инвентарь)
  static const String skillsSubtitle = 'Управление навыками персонажа';
  static const String attacksSubtitle = 'Управление атаками';
  static const String magicSubtitle = 'Заклинания и магические способности';
  static const String inventorySubtitle = 'Предметы и деньги';
  static const String addMoney = 'Добавить деньги';
  static const String addItem = 'Добавить предмет';

  // Характеристики: point buy, диапазоны, подсказки
  /// Подпись к числовому диалогу (мин/задаются экраном)
  static String abilityValueRangeSubtitle(int min, int max) =>
      'Допустимые значения: $min–$max';

  static String pointBuyRemainingLabel(int remaining) =>
      'Очков можно потратить ещё $remaining из 27';

  static String pointBuyRemainingPillLabel(int remaining) =>
      'Очков осталось $remaining из 27';

  static String flexPresetPointsRemainingLabel(int n) =>
      'Не разложено по шести характеристикам очков ровно $n';

  static const String abilitiesResetPointBuyTooltip =
      'Вернуть все характеристики к стандартным значениям и снова получить 27 очков на распределение';

  static const String abilityBannerPhbCaption =
      'Очки которые ещё можно распределить';
  static const String abilityBannerPresetCaption = 'Свободно для распределения';

  static const String pointBuyMethodHint =
      'Распредели очки сам или воспользуйся готовыми наборами характеристик';

  // Здоровье, броня, заклинания, названия характеристик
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
  static const String strength = 'СИЛ';
  static const String dexterity = 'ЛОВ';
  static const String constitution = 'ТЕЛ';
  static const String intelligence = 'ИНТ';
  static const String wisdom = 'МДР';
  static const String charisma = 'ХАР';

  /// Краткая подпись (журнал кампании и др.)
  static const String hp = 'ОЗ';

  static const String enterName = 'Введите имя';

  // Список персонажей в профиле
  static const String characters = 'Персонажи';
  static const String charactersFavoritesBadgeHint = 'Избранные персонажи';
  static const String charactersSubtitle = 'Список ваших персонажей';
  static const String createFirstCharacterShort =
      'Здесь вы можете создать своего персонажа';
  static const String characterCreationOnlyForPlayers =
      'Создание персонажей доступно только игрокам';
  static const String newCharacter = 'Новый персонаж';
  static const String editCharacter = 'Редактировать персонажа';
  static const String characterCardMenuTooltip = 'Действия с персонажем';
  static const String characterCardMenuAddFavorite = 'В избранное';
  static const String characterCardMenuRemoveFavorite = 'Убрать из избранного';

  // Форма создания и редактирования: блоки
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
  static const String backgroundFull = 'Предыстория';
  static const String alignmentFull = 'Мировоззрение';
  static const String abilitiesTitle = 'Характеристики';
  static const String abilitiesSubtitleFlexible =
      'Тап по характеристике — изменить значение (1–20)';
  static const String abilitiesSubtitleEditSaved =
      'Тап по характеристике — изменить значение (1–20)';
  static const String statsSectionTitle = 'Показатели';
  static const String abilitiesSheetSubtitle = 'Базовые параметры персонажа';
  static const String savingThrowsSheetSubtitle =
      'Проверки стойкости к эффектам';
  static const String conditionsSheetSubtitle = 'Текущие состояния персонажа';
  static const String abilitiesRange = 'Характеристики (1–20)';
  static const String modifier = 'Модификатор';
  static const String createCharacter = 'Создать персонажа';

  // Атаки и снаряжение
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
  static const String attackAbilityShortLabel = 'Характеристика (СИЛ/ЛОВ)';
  static const String attackBonusOptionalLabel = 'Бонус атаки по желанию';
  static const String attackBonusAutoHint =
      'Если пусто — считается автоматически';
  static const String damageLabel = 'Урон';
  static const String damageHintShort = 'например: 1d8+3';
  static const String damageTypeLabel = 'Тип урона';
  static const String damageTypeHintShort = 'колющий/рубящий/дробящий';
  static const String attackNotesLabel = 'Заметки';
  static const String defaultAttackName = 'Атака';
  static const String characterNameLabel = 'Имя персонажа';
  static const String weaponProficiencyTitle = 'Владение оружием';
  static const String strengthShort = 'СИЛ';
  static const String dexterityShort = 'ЛОВ';
  static const String levelText = 'уровень';
  static const String levelPrefix = 'Уровень ';
  static const String levelShortPrefix = 'lvl';

  // Упрощённое первое создание персонажа (баннер)
  /// Режим быстрого первичного создания на упрощённой форме (подстрочник у [SectionToolbar])
  static const String characterCreationQuickBannerTitle =
      'Быстрый лист персонажа';
  static const String characterCreationQuickBannerSubtitle =
      'Имя, раса, класс и шесть чисел — за пару минут, все остальное можно настроить позже';

  /// Один дополнительный абзац в карточке под заголовком
  static const String characterCreationQuickBannerBody =
      'Навыки, атаки, магия и снаряжение можно настроить позже на основном листе персонажа';
}
