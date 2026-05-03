/// Строки экрана справочника
class ReferenceTexts {
  ReferenceTexts._();

  // Категории и поиск по умолчанию
  static const String spells = 'Заклинания';
  static const String monsters = 'Монстры';
  static const String searchSpells = 'Поиск заклинаний';
  static const String searchMonsters = 'Поиск монстров';
  static const String nothingFound = 'Ничего не найдено';
  static const String referenceBrowseSubtitle =
      'Правила, монстры, заклинания и снаряжение в одном месте';

  // Ошибки и пустые состояния списков
  static const String referenceCategoriesLoadFailed =
      'Не удалось загрузить категории справочника';
  static const String referenceCategoriesEmptyTitle = 'Категорий пока нет';
  static const String referenceItemsEmptyTitle = 'Тут пока пусто';
  static const String referenceOfflineEmptyTitle =
      'Без сети новое не подтянуть';
  static const String referenceFavoritesEmptyTitle = 'В избранном пока пусто';
  static const String referenceAllItemsLoaded = 'Все элементы загружены';
  static const String referenceSortMenuTooltip = 'Сортировка списка';

  // Режимы сортировки
  static const String referenceSortDefault = 'Как в выдаче';
  static const String referenceSortName = 'По имени';
  static const String referenceSortSpellLevel = 'По уровню заклинания';
  static const String referenceDetailTranslatedNameLabel =
      'Оригинальное название (EN)';

  // Секции главного экрана справочника
  static const String referenceSectionFavoritesTitle = 'Избранное';
  static const String referenceSectionFavoritesSubtitle =
      'Быстрый доступ к сохранённым материалам справочника';
  static const String referenceSectionCoreRulesTitle = 'Основные правила';
  static const String referenceSectionCoreRulesSubtitle =
      'База для уверенного старта и быстрые подсказки по ключевым механикам игры';
  static const String referenceSectionCategoriesTitle = 'Категории справочника';
  static const String referenceSectionCategoriesSubtitle =
      'Полные разделы с правилами, существами, состояниями и другим полезным контентом';
  static const String referenceFavoritesCategoryName = 'Избранное';
  static const String referenceFavoritesCategoryDescription =
      'Ваши сохранённые элементы из всех разделов справочника';
  static const String referenceBeginnerRulesCategoryName = 'Основы D&D';
  static const String referenceBeginnerRulesCategoryDescription =
      'Все основные правила в одном месте';
  // Фильтры заклинаний и монстров
  static const String referenceFiltersSpellClass = 'Класс';
  static const String referenceFiltersSpellSchool = 'Школа';
  static const String referenceFiltersSpellRitual = 'Ритуал';
  static const String referenceFiltersSpellConcentration = 'Концентрация';
  static const String referenceFiltersMonsterSize = 'Размер';
  static const String referenceFiltersType = 'Тип';
  static const String referenceFiltersChallengeRating = 'Рейтинг опасности';
  static const String referenceFiltersAll = 'Все';
  static const String referenceFiltersYes = 'Да';
  static const String referenceFiltersNo = 'Нет';
  // Строки поиска по категориям
  static const String referenceSearchHintDefault = 'Поиск по справочнику...';
  static const String referenceSearchHintSpells =
      'Поиск заклинаний по названию и эффекту...';
  static const String referenceSearchHintMonsters =
      'Поиск монстров по названию, типу и способностям...';
  static const String referenceSearchHintEquipment =
      'Поиск снаряжения по названию, типу и свойствам...';
  static const String referenceSearchHintFeats =
      'Поиск умений по названию и условиям...';
  static const String referenceSearchHintConditions =
      'Поиск состояний по названию и эффектам...';
  static const String referenceSearchHintFavorites =
      'Поиск по избранным материалам...';
  static const String referenceSearchHintBeginnerRules =
      'Поиск по базовым правилам, терминам и примерам...';
  static const String referenceSortLearningOrder = 'По порядку обучения';
  static const String referenceSortRelevance = 'По релевантности';

  // Карточка элемента: общие секции
  static const String referenceSectionDescriptionTitle = 'Описание';
  static const String referenceSectionDescriptionSubtitle =
      'Основная информация';
  static const String referenceLoading = 'Загрузка...';
  static const String referenceError = 'Ошибка';
  static const String referenceItemNotFound = 'Элемент не найден';
  static const String referenceItemNotFoundOffline =
      'Элемент не найден в кэше. Подключитесь к интернету, чтобы загрузить его';

  // Тип специфичные блоки карточки (монстр, заклинание, предмет)
  static const String referenceCombatRulesTitle = 'Правила боя';
  static const String referenceCombatRulesSubtitle =
      'Инициатива, действия, атака и урон';
  static const String referenceMonsterTraitsTitle = 'Черты и особенности';
  static const String referenceMonsterTraitsSubtitle =
      'Языки, чувства, защиты и устойчивости';
  static const String referenceMonsterActionsTitle = 'Действия';
  static const String referenceMonsterActionsSubtitle =
      'Обычные и легендарные действия';
  static const String referenceSpellMetaTitle = 'Параметры заклинания';
  static const String referenceSpellMetaSubtitle =
      'Школа, компоненты, концентрация и ритуал';
  static const String referenceSpellTextsTitle = 'Текст заклинания';
  static const String referenceSpellTextsSubtitle =
      'Описание и усиление на высоких уровнях';
  static const String referenceEquipmentStatsTitle = 'Параметры предмета';
  static const String referenceEquipmentStatsSubtitle =
      'Тип, стоимость, вес, урон и связанные данные';
  static const String referenceEffectsTitle = 'Эффекты';
  static const String referenceEffectsSubtitle = 'Воздействие и ограничения';
  static const String referencePerceptionCommunicationTitle =
      'Восприятие и коммуникация';
  static const String referencePerceptionCommunicationSubtitle =
      'Чувства и языки существа';
  static const String referencePrerequisitesTitle = 'Предварительные условия';
  static const String referencePrerequisitesSubtitle =
      'Требования для получения';

  static const String referenceCategoryAdvancedSubtitle =
      'Дополнительная информация по элементу';

  // Краткие подписи к параметрам заклинания (мета-ряд в карточке)
  static const String castingTime = 'Время накладывания';
  static const String range = 'Дистанция';
  static const String components = 'Компоненты';
  static const String duration = 'Длительность';
}
