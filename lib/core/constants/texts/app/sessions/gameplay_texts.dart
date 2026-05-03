/// Строки экрана игрового стола
class GameplayTexts {
  GameplayTexts._();

  // Лобби до старта игры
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

  // Чат кампании
  static const String chat = 'Чат';
  static const String enterMessage = 'Введите сообщение...';
  static const String sendMessage = 'Отправить';
  static const String noMessages = 'Нет сообщений';
  static const String systemMessage = 'Системное сообщение';
  static const String diceRoll = 'Бросок кубика';

  // Экран инструмента «Кости»
  /// Инструмент «Кости»: короткая подсказка под заголовком (одна строка)
  static const String diceScreenSectionHint = 'Настрой кости, жми «Бросить»';

  // Журнал кампании (ручные записи)
  static const String journal = 'Журнал';
  static const String journalSubtitle = 'История кампании';
  static const String createJournalEntry = 'Создать запись';
  static const String createJournalEntryDialogSubtitle =
      'Добавьте событие, сцену или итог: запись появится в общем журнале кампании у всех участников.';
  static const String journalEntryCreateAction = 'Создать';
  static const String journalEntryTitle = 'Заголовок';
  static const String enterJournalTitle = 'Введите заголовок';
  static const String journalEntryDescription = 'Описание';
  static const String enterJournalDescription = 'Введите описание';
  static const String journalEntryLoot = 'Лут / Итоги';
  static const String enterJournalLoot =
      'Введите лут или итоги (необязательно)';
  static const String noJournalEntries = 'Журнал без записей';
  static const String createFirstJournalEntry = 'Создай первую запись';

  /// Фильтр списка журнала на игровом столе
  static const String journalFilterAll = 'Все';
  static const String journalFilterManual = 'Записи';
  static const String journalFilterNotes = 'Заметки';
  static const String journalFilterSystem = 'Система';

  static const String journalFilterEmptyCategory =
      'Нет записей для выбранного фильтра';
}
