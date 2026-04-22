/// Константы для схемы базы данных
class DbConstants {
  DbConstants._();

  // Названия таблиц
  static const String tableCharacters = 'characters';
  static const String tableSessions = 'sessions';
  static const String tableSpells = 'spells';
  static const String tableMonsters = 'monsters';
  static const String tableReferenceCache = 'reference_cache';
  static const String tableReferenceFavorites = 'reference_favorites';

  // Версия БД
  static const int dbVersion = 10;

  // SQL для создания таблицы characters
  static const String createCharactersTable = '''
    CREATE TABLE characters (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      userId INTEGER,
      name TEXT NOT NULL,

      level INTEGER NOT NULL DEFAULT 1,
      experience INTEGER NOT NULL DEFAULT 0,

      race TEXT NOT NULL,
      characterClass TEXT NOT NULL,
      background TEXT NOT NULL,
      alignment TEXT NOT NULL,

      abilityScores TEXT NOT NULL,
      inspiration INTEGER DEFAULT 0,

      maxHp INTEGER DEFAULT 10,
      currentHp INTEGER DEFAULT 10,
      armorClass INTEGER DEFAULT 10,
      speed INTEGER DEFAULT 30,

      savingThrows TEXT DEFAULT '{}',
      skills TEXT DEFAULT '{}',
      expertiseSkills TEXT DEFAULT '{}',

      deathSaveSuccess INTEGER DEFAULT 0,
      deathSaveFail INTEGER DEFAULT 0,

      hitDiceType TEXT DEFAULT 'd8',
      hitDiceUsed INTEGER DEFAULT 0,

      conditions TEXT DEFAULT '[]',
      attacks TEXT DEFAULT '[]',

      equipment TEXT DEFAULT '[]',

      currency TEXT DEFAULT '{"cp":0,"sp":0,"ep":0,"gp":0,"pp":0}',

      knownSpells TEXT DEFAULT '[]',
      spellSlots TEXT DEFAULT '{}',
      spellcastingAbility TEXT,

      createdAt INTEGER NOT NULL,
      updatedAt INTEGER NOT NULL,

      isFavorite INTEGER DEFAULT 0,
      portraitUrl TEXT
    )
  ''';

  // SQL для создания таблицы sessions
  static const String createSessionsTable = '''
    CREATE TABLE sessions (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      description TEXT DEFAULT '',
      date INTEGER NOT NULL,
      isActive INTEGER DEFAULT 1,
      partyIds TEXT DEFAULT '[]',
      notes TEXT DEFAULT ''
    )
  ''';

  // SQL для создания таблицы spells
  static const String createSpellsTable = '''
    CREATE TABLE spells (
      slug TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      level TEXT,
      school TEXT,
      json_data TEXT
    )
  ''';

  // SQL для создания таблицы monsters
  static const String createMonstersTable = '''
    CREATE TABLE monsters (
      slug TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      type TEXT,
      cr TEXT,
      json_data TEXT
    )
  ''';

  // SQL для создания таблицы reference_cache (кэш переводов)
  static const String createReferenceCacheTable = '''
    CREATE TABLE reference_cache (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      type TEXT NOT NULL,
      slug TEXT NOT NULL,
      source TEXT NOT NULL DEFAULT 'open5e',
      lang TEXT NOT NULL DEFAULT 'ru',
      name_en TEXT,
      name_ru TEXT,
      json TEXT NOT NULL,
      updated_at INTEGER NOT NULL,
      UNIQUE(type, slug, lang)
    )
  ''';

  // SQL для создания таблицы reference_favorites (избранное справочника)
  static const String createReferenceFavoritesTable = '''
    CREATE TABLE reference_favorites (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      category_id TEXT NOT NULL,
      item_id TEXT NOT NULL,
      name TEXT,
      description TEXT,
      added_at INTEGER NOT NULL,
      UNIQUE(category_id, item_id)
    )
  ''';

  // Названия колонок для characters
  static const String colId = 'id';
  static const String colUserId = 'userId';
  static const String colName = 'name';
  static const String colLevel = 'level';
  static const String colExperience = 'experience';
  static const String colRace = 'race';
  static const String colCharacterClass = 'characterClass';
  static const String colBackground = 'background';
  static const String colAlignment = 'alignment';
  static const String colAbilityScores = 'abilityScores';
  static const String colInspiration = 'inspiration';
  static const String colMaxHp = 'maxHp';
  static const String colCurrentHp = 'currentHp';
  static const String colArmorClass = 'armorClass';
  static const String colSpeed = 'speed';
  static const String colSavingThrows = 'savingThrows';
  static const String colSkills = 'skills';
  static const String colExpertiseSkills = 'expertiseSkills';
  static const String colDeathSaveSuccess = 'deathSaveSuccess';
  static const String colDeathSaveFail = 'deathSaveFail';
  static const String colHitDiceType = 'hitDiceType';
  static const String colHitDiceUsed = 'hitDiceUsed';
  static const String colConditions = 'conditions';
  static const String colAttacks = 'attacks';
  static const String colEquipment = 'equipment';
  static const String colCurrency = 'currency';
  static const String colKnownSpells = 'knownSpells';
  static const String colSpellSlots = 'spellSlots';
  static const String colSpellcastingAbility = 'spellcastingAbility';
  static const String colCreatedAt = 'createdAt';
  static const String colUpdatedAt = 'updatedAt';
  static const String colPortraitUrl = 'portraitUrl';
}
