/// Заголовки категорий для системных записей журнала (тип `event:*` в SQL / Firestore)
class JournalEventTexts {
  JournalEventTexts._();

  // Заголовки для типов событий журнала (соответствие `event:*` на бэкенде)
  static const String fallback = 'Событие кампании';

  static const String sessionStarted = 'Старт игры';
  static const String sessionFinished = 'Конец кампании';
  static const String sessionModeChanged = 'Режим кампании';
  static const String participantReadyChanged = 'Готовность';
  static const String participantHpChanged = 'Здоровье';
  static const String participantCharacterSelected = 'Персонаж выбран';
  static const String participantCharacterCleared = 'Персонаж снят';
  static const String diceRoll = 'Бросок костей';
  static const String quickAction = 'Быстрое действие';
  static const String sessionAction = 'Игровое действие';
  static const String journalEntryCreated = 'Новая запись';

  static const String playerNoteEvent = 'Заметка игрока';
  static const String masterNoteEvent = 'Заметка мастера';
  static const String sceneEventNoteEvent = 'Событие сцены';

  /// Подзаголовки для [session_action] по полю `actionType` в payload
  static String headlineForSessionActionSubtype(String? actionType) {
    switch (actionType) {
      case 'player_note':
        return playerNoteEvent;
      case 'master_note':
        return masterNoteEvent;
      case 'scene_event_note':
        return sceneEventNoteEvent;
      default:
        return sessionAction;
    }
  }

  // Сопоставление кода события и строки для UI
  static String headlineFor(String? eventType) {
    switch (eventType) {
      case 'session_started':
        return sessionStarted;
      case 'session_finished':
        return sessionFinished;
      case 'session_mode_changed':
        return sessionModeChanged;
      case 'participant_ready_changed':
        return participantReadyChanged;
      case 'participant_hp_changed':
        return participantHpChanged;
      case 'participant_character_selected':
        return participantCharacterSelected;
      case 'participant_character_cleared':
        return participantCharacterCleared;
      case 'dice_roll':
        return diceRoll;
      case 'quick_action':
        return quickAction;
      case 'session_action':
        return sessionAction;
      case 'journal_entry_created':
        return journalEntryCreated;
      default:
        return fallback;
    }
  }
}
