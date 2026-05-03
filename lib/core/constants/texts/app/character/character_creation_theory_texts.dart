/// Строки подсказок при создании/редактировании персонажа — доступ через [AppStrings]
class CharacterCreationTheoryTexts {
  CharacterCreationTheoryTexts._();

  // Подсказки кнопок «?» на форме создания персонажа
  static const String helpTooltipBasicInfo =
      'Зачем нужны имя и уровень и как от этого отталкивается сила героя в партии — простыми словами';
  static const String helpTooltipRaceAndClass =
      'Что такое раса класс прошлое и мировоззрение и как это оживает за столом без лишних терминов';
  static const String helpTooltipAbilities =
      'Шесть чисел модификаторы плюс и минус и как быстро разложить значения если вы новичок';

  // Семантика подсказки для средств доступности
  static const String helpSemanticsHint =
      'Открыть пояснение по этому разделу формы персонажа';

  static const String theorySheetCloseButtonTooltip = 'Закрыть';

  // Нижний лист: блок «основы» (имя, уровень)
  static const String basicTheoryLeadTitle = 'С чего начать';
  static const String basicTheoryLeadSubtitle =
      'Коротко о том что полезно понять до заполнения листа персонажа';

  static const String basicBullet1 =
      'Имя — это прозвище вашего героя в общей истории его можно связать с миром и прошлым как вам нравится, но не забывайте что оно будет видно всем';
  static const String basicBullet2 =
      'Уровень от 1 - 20 показывает насколько герой могуществен во вселенной, которую создает мастер. На 1 уровне вы еще новичок, с каждым новым уровнем вам открываются новые способности и умения';
  static const String basicBullet3 =
      'От уровня растёт бонус мастерства, меняются опасности которые мастер ставит перед вами, не бойтесь все цифры растут вместе с вами';
  static const String basicBullet4 =
      'Здесь вы задаёте черновик листа персонажа: навыки, снаряжение и все остальное вы сможете позже настроить на полном листе';
  static const List<String> basicTheoryBullets = <String>[
    basicBullet1,
    basicBullet2,
    basicBullet3,
    basicBullet4,
  ];

  // Нижний лист: раса, класс, прошлое, мировоззрение
  static const String raceTheoryLeadTitle = 'Кто ваш герой';
  static const String raceTheoryLeadSubtitle =
      'Раса, класс, предыстория персонажа и то во что он верит';

  static const String raceBullet1 =
      'Раса - задаёт телосложение привычки и часто маленькие особые умения это опора для образа не абстрактные бонусы';
  static const String raceBullet2 =
      'Класс — главная роль в отряде от него зависит ваш стиль боя, умения и способности вне боя';
  static const String raceBullet3 =
      'Прошлые — приносит привычки контакты и иногда стартовый кусочек биографии что вы делали до этого приключения';
  static const String raceBullet4 =
      'Мировоззрение — моральная наклонность она не должна заковывать игру, это ориентир для вас и мастера когда герой сомневается';
  static const List<String> raceTheoryBullets = <String>[
    raceBullet1,
    raceBullet2,
    raceBullet3,
    raceBullet4,
  ];

  // Нижний лист: характеристики и модификаторы
  static const String abilitiesTheoryLeadTitle = 'Шесть характеристик';
  static const String abilitiesTheoryLeadSubtitle =
      'От этих чисел происходят все проверки ваших действий в игре';

  static const String abilitiesModifierBlock =
      'Каждый показатель отражает то насколько герой силён ловок или уперт на старте чаще встречаются значения примерно от 8 до 15\n\n'
      'Модификатор характеристики считают так возьмите показатель характеристики отнимите 10 и разделите на 2, округлив вниз\n'
      'Пример: 14 даёт + 2; 8 даёт -1';

  static const List<String> abilitiesAbbreviationsEmphasisBullets = <String>[
    'Сила — показатель грубой силы вашего персонажа, то насколько он силен и способен ли он открыть дверь простым толчком',
    'Ловкость — меткий выстрел, прыжок между препятствиями, точность и часть вашей защиты без тяжёлой брони',
    'Телосложение — выносливость, здоровье и сможет ли выдержать персонаж концентрацию на заклинании когда вас бьют',
    'Интеллект — знание языков, рассуждение, разгадывание загадок и книжная магия у волшебников',
    'Мудрость — замечаете ли вы засаду, понимание природы и интуитивная духовная магия',
    'Харизма — уверенность в голосе, убеждение, силовые традиции барда, колдуна и паладина часто живут здесь',
  ];

  static const String abilitiesDiceMethodsTitle =
      'Как разложить доступные очки по характеристикам';

  static const String abilitiesDiceNote =
      'Кнопка с готовыми наборами характеристик даёт понятную сетку для новичка, чтобы он мог быстро разложить очки';

  // Развёрнутый текст из справочника (сеть / Open5e)
  static const String supplementaryRulesSectionTitle = 'Данные из справочника';
  static const String supplementaryRulesSectionSubtitle =
      'При хорошем интернете здесь появится развёрнутая выдержка из правил для этого блока';

  static const String supplementaryRulesLoadFullButton =
      'Показать полный текст раздела';
  static const String supplementaryRulesLoadingFullHint =
      'Идёт загрузка полного текста';
  static const String supplementaryRulesFullLoadFailed =
      'Полную версию сейчас не удалось загрузить попробуйте ещё раз когда связь будет стабильнее';

  static const String supplementaryRulesLoadingHint =
      'Подгружаем отрывок из справочника для этого раздела';

  static const String supplementaryRulesUnavailable =
      'Дополнительный текст с сервера сейчас недоступен когда сеть вернётся нажмите ещё раз сверху остаётся короткая выжимка которой уже можно пользоваться';

  static const String supplementaryRulesFootnote =
      'Приложение может показывать только часть текста чтобы всё поместилось на экран телефона';
}
