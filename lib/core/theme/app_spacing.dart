import 'package:flutter/material.dart';

/// Отступы: токены внутренних полей и зазоров между элементами
class AppSpacing {
  AppSpacing._();

  // Базовые внутренние отступы
  static const EdgeInsets screen = EdgeInsets.all(24);
  static const EdgeInsets large = EdgeInsets.all(20);
  static const EdgeInsets medium = EdgeInsets.all(16);
  static const EdgeInsets small = EdgeInsets.all(12);
  static const EdgeInsets tiny = EdgeInsets.all(8);
  static const EdgeInsets all10 = EdgeInsets.all(10);
  static const EdgeInsets all14 = EdgeInsets.all(14);
  static const EdgeInsets all18 = EdgeInsets.all(18);
  static const EdgeInsets all6 = EdgeInsets.all(6);

  static const EdgeInsets horizontalMedium = EdgeInsets.symmetric(horizontal: 12);
  static const EdgeInsets horizontalSmall =
      EdgeInsets.symmetric(horizontal: 12, vertical: 8);
  static const EdgeInsets verticalMedium = EdgeInsets.symmetric(vertical: 14);

  // Диалоги: отступы
  static const EdgeInsets dialog = EdgeInsets.all(24);
  static const EdgeInsets dialogContent = EdgeInsets.all(32);
  static const EdgeInsets dialogBottom = EdgeInsets.fromLTRB(24, 0, 24, 24);

  /// Область детей [ExpansionTile] (типичный паттерн M3)
  static const EdgeInsets expansionTileChildrenPadding =
      EdgeInsets.fromLTRB(16, 0, 16, 16);

  // Бейджи / чипы: отступы
  static const EdgeInsets horizontalBadge =
      EdgeInsets.symmetric(horizontal: 14, vertical: 8);
  static const EdgeInsets badgeSmall =
      EdgeInsets.symmetric(horizontal: 10, vertical: 5);

  // Вертикальные зазоры
  static const SizedBox gap1 = SizedBox(height: 1);
  static const SizedBox gap2 = SizedBox(height: 2);
  static const SizedBox gap3 = SizedBox(height: 3);
  static const SizedBox gap4 = SizedBox(height: 4);
  static const SizedBox gap6 = SizedBox(height: 6);
  static const SizedBox gap8 = SizedBox(height: 8);
  static const SizedBox gap10 = SizedBox(height: 10);
  static const SizedBox gap12 = SizedBox(height: 12);
  static const SizedBox gap14 = SizedBox(height: 14);
  static const SizedBox gap16 = SizedBox(height: 16);
  static const SizedBox gap18 = SizedBox(height: 18);
  static const SizedBox gap20 = SizedBox(height: 20);
  static const SizedBox gap24 = SizedBox(height: 24);
  static const SizedBox gap32 = SizedBox(height: 32);
  static const SizedBox gap48 = SizedBox(height: 48);

  static const SizedBox w4 = SizedBox(width: 4);
  static const SizedBox w6 = SizedBox(width: 6);
  static const SizedBox w8 = SizedBox(width: 8);
  static const SizedBox w10 = SizedBox(width: 10);
  static const SizedBox w12 = SizedBox(width: 12);
  static const SizedBox w16 = SizedBox(width: 16);
  static const SizedBox w24 = SizedBox(width: 24);

  /// Плотный padding ячеек в компактных сетках (например характеристики)
  static const EdgeInsets gridCellTight =
      EdgeInsets.symmetric(vertical: 6, horizontal: 4);

  /// Текст модификатора / микрочипа внутри плиток статов
  static const EdgeInsets modifierPill =
      EdgeInsets.symmetric(horizontal: 6, vertical: 2);

  /// Внутренний отступ маленьких квадратных кнопок с иконкой
  static const EdgeInsets inkIconInset = EdgeInsets.all(3);

  /// Чуть больший inset для кнопок-степперов 32×32 с иконкой
  static const EdgeInsets inkIconInsetMedium = EdgeInsets.all(4);

  /// Панель уровня / компактного степпера статов
  static const EdgeInsets levelStepperPanel =
      EdgeInsets.symmetric(vertical: 8, horizontal: 6);

  /// Область текста в [DropdownButtonFormField]
  static const EdgeInsets dropdownFieldContent =
      EdgeInsets.symmetric(horizontal: 12, vertical: 12);

  /// Горизонтальный inset префикса / суффикса иконки
  static const EdgeInsets symmetricH8 = EdgeInsets.symmetric(horizontal: 8);

  /// Вертикальный padding строки выпадающего меню
  static const EdgeInsets dropdownMenuItemVertical =
      EdgeInsets.symmetric(vertical: 8);

  /// Отступ шеврона / иконки справа в полях формы
  static const EdgeInsets trailingIconInset = EdgeInsets.only(right: 8);

  /// Действия справа в AppBar (избранное, поделиться и т.д.)
  static const EdgeInsets padTrailing12 = EdgeInsets.only(right: 12);

  /// Маленький индикатор прогресса в строке (18×18)
  static const double progressBoxSize = 18;

  /// Оверлей прогресса на аватаре / превью (24×24)
  static const double overlayProgressSize = 24;

  /// Плитка персонажа в профиле: фиксированная ширина колонки имени под аватаром
  static const double characterTileNameWidth = 90;

  /// Отступ под крупные заголовки секций (например шапка листа персонажа)
  static const EdgeInsets marginBottom24 = EdgeInsets.only(bottom: 24);

  /// Тонкая полоса-разделитель над подсекцией
  static const EdgeInsets marginSymmetricV12 =
      EdgeInsets.symmetric(vertical: 12);

  /// Плотный чип-модификатор в компактных сетках статов
  static const EdgeInsets modifierChipDense =
      EdgeInsets.symmetric(horizontal: 7, vertical: 3);

  /// Строка списка с маркером (отступ для точки слева)
  static const EdgeInsets listBulletMargin = EdgeInsets.only(top: 8, right: 12);

  /// Зона нажатия строки роли / чекбокса
  static const EdgeInsets roleRowTapPadding =
      EdgeInsets.symmetric(vertical: 8, horizontal: 4);

  /// Зазоры сетки (числа, не [SizedBox])
  static const double gridGap6 = 6;
  static const double gridGap12 = 12;

  /// Плотный блок статов / результата (например итог броска внутри карточки)
  static const EdgeInsets symmetricH16V16 =
      EdgeInsets.symmetric(horizontal: 16, vertical: 16);

  /// Поле ввода: горизонтально 16, вертикально 12
  static const EdgeInsets symmetricH16V12 =
      EdgeInsets.symmetric(horizontal: 16, vertical: 12);

  /// Вертикальный padding строк чата / системных сообщений
  static const EdgeInsets padV6 = EdgeInsets.symmetric(vertical: 6);

  /// Вертикальный padding секционных / системных строк
  static const EdgeInsets padV8 = EdgeInsets.symmetric(vertical: 8);

  /// Отступ снизу под список под карточкой (например история)
  static const EdgeInsets padBottom12 = EdgeInsets.only(bottom: 12);

  static const EdgeInsets padBottom16 = EdgeInsets.only(bottom: 16);

  static const EdgeInsets padBottom8 = EdgeInsets.only(bottom: 8);

  static const EdgeInsets padBottom10 = EdgeInsets.only(bottom: 10);

  /// Отступ ручки перетаскивания bottom sheet
  static const EdgeInsets sheetHandleMarginTop = EdgeInsets.only(top: 12);

  /// Вертикальный зазор между ручкой закрытия и первым блоком контента
  /// (общий для подсказок и прочих bottom sheet с той же ручкой)
  static const double sheetHandleToContentGap = 18;

  /// Компактная «таблетка» счётчика / меты (гориз. 12, верт. 6)
  static const EdgeInsets symmetricH12V6 =
      EdgeInsets.symmetric(horizontal: 12, vertical: 6);

  /// Плотная строка списка (например плотные чипы)
  static const EdgeInsets symmetricH12V10 =
      EdgeInsets.symmetric(horizontal: 12, vertical: 10);

  /// Зона значения степпера (гориз. 12, верт. 8)
  static const EdgeInsets symmetricH12V8 =
      EdgeInsets.symmetric(horizontal: 12, vertical: 8);

  /// Крупное числовое поле (выбор числа)
  static const EdgeInsets symmetricH32V16 =
      EdgeInsets.symmetric(horizontal: 32, vertical: 16);

  /// Высота основной кнопки формы (создание / правка персонажа)
  static const double formPrimaryButtonHeight = 54;

  /// Компактная кнопка с иконкой в карточке персонажа сессии (смена персонажа)
  static const double sessionCharacterSwapButtonWidth = 56;
  static const double sessionCharacterSwapButtonHeight = 48;

  /// Промо / заглушка на вспомогательном экране
  static const EdgeInsets symmetricH24V20 =
      EdgeInsets.symmetric(horizontal: 24, vertical: 20);

  /// Секции настроек — плотные карточки-строки
  static const EdgeInsets symmetricH20V16 =
      EdgeInsets.symmetric(horizontal: 20, vertical: 16);

  /// Настройки — компактные строки (например переключатель темы)
  static const EdgeInsets symmetricH20V12 =
      EdgeInsets.symmetric(horizontal: 20, vertical: 12);

  /// Строка устройства / метаданных списка
  static const EdgeInsets symmetricH14V12 =
      EdgeInsets.symmetric(horizontal: 14, vertical: 12);

  /// Отступ сверху под индикатор загрузки под полями
  static const EdgeInsets padTop16 = EdgeInsets.only(top: 16);

  /// Небольшой отступ над вторичной подсказкой
  static const EdgeInsets padTop6 = EdgeInsets.only(top: 6);

  /// Маленький бейдж внутри пузырька сообщения
  static const EdgeInsets pillBadgeTight =
      EdgeInsets.symmetric(horizontal: 8, vertical: 4);

  /// Панель уведомлений: чип непрочитанных
  static const EdgeInsets symmetricH10V6 =
      EdgeInsets.symmetric(horizontal: 10, vertical: 6);

  /// Панель уведомлений: padding контента списка
  static const EdgeInsets notificationsPanelListPadding =
      EdgeInsets.fromLTRB(16, 10, 16, 16);

  /// Панель уведомлений: padding строки заголовка
  static const EdgeInsets notificationsPanelHeaderPadding =
      EdgeInsets.fromLTRB(16, 16, 10, 12);

  /// Плотный верхний inset для маленьких точек статуса
  static const EdgeInsets padTop4 = EdgeInsets.only(top: 4);

  /// Внутренняя строка [SectionHeader] (заголовок + подзаголовок, при необходимости — действие справа)
  static const EdgeInsets sectionHeaderInner =
      EdgeInsets.symmetric(horizontal: 16, vertical: 14);

  /// Пространство под полосой-разделителем в [SectionHeader] (старый «тяжёлый» заголовок)
  static const EdgeInsets marginBottom12 = EdgeInsets.only(bottom: 12);

  /// Пространство под блоком заголовка в [SectionHeader] (старый «тяжёлый» заголовок)
  static const EdgeInsets marginBottom6 = EdgeInsets.only(bottom: 6);
}

