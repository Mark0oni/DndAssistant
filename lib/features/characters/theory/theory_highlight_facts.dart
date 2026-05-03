import '../../../core/widgets/theory_key_highlights.dart';
import 'character_creation_theory_kind.dart';
import 'character_sheet_theory_kind.dart';

/// Заголовок полосы «выделено для новичка» (без финальной точки в UI)
class TheoryHighlightSectionLabels {
  TheoryHighlightSectionLabels._();

  static const String takeaway = 'Самое главное';
}

/// Акцентные карточки для листа теории (создание персонажа).
/// Формулировки ближе к смыслу SRD/Open5e, без канцелярита «одной строкой из словаря».
class TheoryHighlightFactsCreation {
  TheoryHighlightFactsCreation._();

  static List<TheoryKeyHighlightFact> forKind(
      CharacterCreationTheoryKind kind) {
    switch (kind) {
      case CharacterCreationTheoryKind.basicInfo:
        return const [
          TheoryKeyHighlightFact(
            badgeLabel: '1–20',
            headline: 'Уровень персонажа',
            subline:
                'Уровень — это показатель вашего могущества во всленной, которую создает мастер. Каждый новый уровень открывает персонажу новые классовые умения и способности',
          ),
          TheoryKeyHighlightFact(
            badgeLabel: 'Имя',
            headline: 'Прозвище вашегоперсонажа',
            subline:
                'Используйте любое имя или прозвище за которым легко удержать образ, именно так к вам будут обращаться все кто встретится с вами в вашем приключении',
          ),
        ];
      case CharacterCreationTheoryKind.raceAndClass:
        return const [
          TheoryKeyHighlightFact(
            badgeLabel: 'Класс',
            headline: 'Роль персонажа в отряде',
            subline:
                'Класс задаёт вашу «профессию героя», именно от него будет происходить большая часть бросков в бою, а также список умений, которые вы получаете с повышением уровня',
          ),
          TheoryKeyHighlightFact(
            badgeLabel: 'Раса',
            headline: 'Происхождение и внешность',
            subline:
                'Раса задаёт вашу внешность, особенности и привычки, а во многом и вашу предысторию. Это основа вашего образа, не абстрактные бонусы или свойства',
          ),
        ];
      case CharacterCreationTheoryKind.abilities:
        return const [
          TheoryKeyHighlightFact(
            badgeLabel: '6',
            headline: 'Основные характеристики',
            subline:
                'Показтели которые напрямую влияют на ваши действия в игре, от них считаются почти все модификаторы навыков и спасбросков на листе персонажа',
          ),
          TheoryKeyHighlightFact(
            badgeLabel: '(Хар-ка-10)/2',
            headline: 'Модификатор характеристики',
            subline:
                'Модификатор характеристики показывает то насколько герой силён, ловок или уперт на старте. Он считается так: возьмите показатель хар-ки - 10 и разделите на 2, округлив вниз. Пример: 14 даёт + 2; 8 даёт -1',
          ),
          TheoryKeyHighlightFact(
            badgeLabel: '8–20',
            headline: 'Диапазон значений характеристик',
            subline:
                'Чем выше показатель характеристики, тем выше лучше ваш персонаж будет в этой области. Чаще всего значения примерно от 8 (минимум) до 20 (максимум)',
          ),
        ];
    }
  }
}

/// Акцентные карточки для теории блоков детального листа персонажа.
class TheoryHighlightFactsSheet {
  TheoryHighlightFactsSheet._();

  static List<TheoryKeyHighlightFact> forKind(CharacterSheetTheoryKind kind) {
    switch (kind) {
      case CharacterSheetTheoryKind.skills:
        return const [
          TheoryKeyHighlightFact(
            badgeLabel: '1d20',
            headline: 'Проверка характеристики или навыка',
            subline:
                'Формула: 1d20 + Мод. Хар-ки (модификатор характеристики) + БМ (бонус мастерства), если вы владеете. Итоговый результат сравнивают с КС (сложность задачи)',
          ),
          TheoryKeyHighlightFact(
            badgeLabel: '+БМ',
            headline: 'Бонус мастерства',
            subline:
                'БМ (бонус мастерства) — число, которое растёт с уровнем. Добавляйте его к тем показателям характеристик, которыми владеет ваш персонаж',
          ),
          TheoryKeyHighlightFact(
            badgeLabel: '10 + Мод. МДР',
            headline: 'Пассивная внимательность',
            subline:
                'Пас. Вн. (пассивная внимательность) обычно считается как 10 + мод. МДР (модификатор мудрости) + БМ (бонус мастерства), пассивная внимательность решает заметили ли вы врага или опасность, мастер может тихо сравнить это число со скрытым врагом',
          ),
        ];
      case CharacterSheetTheoryKind.attacks:
        return const [
          TheoryKeyHighlightFact(
            badgeLabel: '1d20',
            headline: 'Проверка попадания',
            subline:
                '1d20 + БА (бонус атаки) ≥ КД цели (класс доспеха цели) решает попал ли ваш персонаж по цели',
          ),
          TheoryKeyHighlightFact(
            badgeLabel: 'NdN + Мод. Хар-ки',
            headline: 'Вычисление урона',
            subline:
                'После того как ваш персонаж попал по цели, вычисляется урон: NdN + Мод. Хар-ки (модификатор характеристики, который использовался для атаки (СИЛ/ЛОВ)), результат вычитается из ОЗ цели (очки здоровья цели)',
          ),
        ];
      case CharacterSheetTheoryKind.magic:
        return const [
          TheoryKeyHighlightFact(
            badgeLabel: '8+БМ+Мод. Хар-ки',
            headline: 'Сложность заклинания',
            subline:
                'КС = 8 + БМ + Мод. Хар-ки (модификатор характеристики, который используется для заклинания (ИНТ/МДР/ХАР — зависит от класса))',
          ),
          TheoryKeyHighlightFact(
            badgeLabel: 'Ячейки',
            headline: 'Слоты по уровню круга',
            subline:
                'Подготовленное заклинание можно сотворить тратой ячейки того же или более высокого круга, что написано в карточке заклинания',
          ),
        ];
      case CharacterSheetTheoryKind.inventory:
        return const [
          TheoryKeyHighlightFact(
            badgeLabel: 'М*10',
            headline: 'Монеты считаются ступенями десяти',
            subline: '10 ММ - 1 СМ, 10 СМ - 1 ЗМ (часто так в ценах и добыче)',
          ),
          TheoryKeyHighlightFact(
            badgeLabel: 'Предмет*Вес',
            headline: 'Предметы и их вес',
            subline:
                'Строки снаряжения здесь ваш личный «инвентарь сцены», полные свойства нужны книге игроку или тексту предмета в приложении когда вы хотите использовать эффект, вес считается в килограммах',
          ),
        ];
      case CharacterSheetTheoryKind.battleStats:
        return const [
          TheoryKeyHighlightFact(
            badgeLabel: 'КД',
            headline: 'Класс доспеха',
            subline:
                'Чтобы проверить попал ли по вам персонаж, нужно бросить 1d20 + БА (бонус атаки) и сравнить результат с КД (класс доспеха цели). КД часто считается как 10 + Мод. ЛОВ (модификатор ловкости) + броня/щит (по правилам вашего доспеха)',
          ),
          TheoryKeyHighlightFact(
            badgeLabel: '30 ФТ',
            headline: 'Скорость перемещения',
            subline:
                'Скорость перемещения показывает сколько футов вы можете пройти за один ход на клеточной карте. Одна клетка равна 5 футам',
          ),
          TheoryKeyHighlightFact(
            badgeLabel: 'ОЗ',
            headline: 'Очки здоровья',
            subline:
                'ОЗ: текущие/максимум. Текущие уменьшаются от урона; максимум растёт с повышением уровня персонажа + Мод. ТЕЛ (модификатор телосложения), отдых и лечение восстанавливают текущие очки здоровья',
          ),
        ];
      case CharacterSheetTheoryKind.savingThrows:
        return const [
          TheoryKeyHighlightFact(
            badgeLabel: '1d20',
            headline: 'Спасение от заклинания или ловушки',
            subline:
                '1d20 + Мод. Хар-ки (модификатор характеристики) + БМ (бонус мастерства), если вы владеете. Итоговый результат сравнивают с КС (сложность задачи)',
          ),
          TheoryKeyHighlightFact(
            badgeLabel: '+БМ',
            headline: 'Владение добавляет уверенность',
            subline:
                'Если в спасброске есть владение — добавляете тот же БМ (бонус мастерства), что и в навыках',
          ),
        ];
      case CharacterSheetTheoryKind.conditions:
        return const [
          TheoryKeyHighlightFact(
            badgeLabel: 'Состояние',
            headline: 'Отметки состояний',
            subline:
                'Состояния описывают ограничения и эффекты: какие проверки/атаки меняются, как двигается цель и когда состояние заканчивается',
          ),
        ];
      case CharacterSheetTheoryKind.proficiencyAndPassive:
        return const [
          TheoryKeyHighlightFact(
            badgeLabel: '+2(4,6) БМ',
            headline: 'Повышение БМ',
            subline:
                'БМ (бонус мастерства) растёт с повышением уровня персонажа и добавляется к атакам, навыкам и спасброскам там, где у вас есть владение',
          ),
          TheoryKeyHighlightFact(
            badgeLabel: '10+Мод. МДР',
            headline: 'Пассивная внимательность',
            subline:
                'Пас. Вн. (пассивная внимательность) обычно считается как 10 + мод. МДР (модификатор мудрости) + БМ (бонус мастерства), если вы не кидали кости, мастер может тихо сравнить это число со скрытым врагом, пассивная внимательность решает заметили ли вы врага или опасность',
          ),
        ];
    }
  }
}
