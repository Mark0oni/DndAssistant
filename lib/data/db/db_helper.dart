import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../../core/constants/app_strings.dart';
import '../../domain/models/character/character_model.dart';
import '../../domain/models/reference/spell_model.dart';
import '../../domain/models/reference/monster_model.dart';
import 'dart:convert';
import 'db_constants.dart';

/// Помощник для работы с базой данных
class DBHelper {
  /// Экземпляр DBHelper
  static final DBHelper instance = DBHelper._init();
  static Database? _database;

  DBHelper._init();

  /// Получает экземпляр базы данных
  Future<Database> get database async {
    _database ??= await _initDB('dnd_assistant.db');
    return _database!;
  }

  /// Инициализирует базу данных
  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: DbConstants.dbVersion,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
      onOpen: (db) async {
        await _ensureSchema(db);
      },
    );
  }

  /// Создает базу данных
  Future<void> _createDB(Database db, int version) async {
    await db.execute(DbConstants.createCharactersTable);
    await db.execute(DbConstants.createSessionsTable);
  }

  /// Обновляет базу данных
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    await _ensureSchema(db);
  }

  /// Убеждается, что схема базы данных соответствует текущей версии
  Future<void> _ensureSchema(Database db) async {
    // Проверки/добавление колонок схемы персонажей (миграции SQLite)
    final columns = await _getColumns(db, 'characters');

    Future<void> addCol(String name, String sqlTypeWithDefault) async {
      if (!columns.contains(name)) {
        await db.execute(
            'ALTER TABLE characters ADD COLUMN $name $sqlTypeWithDefault');
      }
    }

    await addCol('level', 'INTEGER NOT NULL DEFAULT 1');
    await addCol('experience', 'INTEGER NOT NULL DEFAULT 0');

    await addCol('race', "TEXT NOT NULL DEFAULT '${AppStrings.humanRaceDefault}'");
    await addCol(
      'characterClass',
      "TEXT NOT NULL DEFAULT '${AppStrings.fighterClassDefault}'",
    );
    await addCol('background', "TEXT NOT NULL DEFAULT '${AppStrings.dash}'");
    await addCol('alignment', "TEXT NOT NULL DEFAULT '${AppStrings.dash}'");

    await addCol('abilityScores',
        "TEXT NOT NULL DEFAULT '{\"str\":10,\"dex\":10,\"con\":10,\"int\":10,\"wis\":10,\"cha\":10}'");
    await addCol('inspiration', 'INTEGER DEFAULT 0');

    await addCol('maxHp', 'INTEGER DEFAULT 10');
    await addCol('currentHp', 'INTEGER DEFAULT 10');
    await addCol('armorClass', 'INTEGER DEFAULT 10');
    await addCol('speed', 'INTEGER DEFAULT 30');

    await addCol('savingThrows', "TEXT DEFAULT '{}'");
    await addCol('skills', "TEXT DEFAULT '{}'");
    await addCol('expertiseSkills', "TEXT DEFAULT '{}'");

    await addCol('deathSaveSuccess', 'INTEGER DEFAULT 0');
    await addCol('deathSaveFail', 'INTEGER DEFAULT 0');

    await addCol('hitDiceType', "TEXT DEFAULT 'd8'");
    await addCol('hitDiceUsed', 'INTEGER DEFAULT 0');

    await addCol('conditions', "TEXT DEFAULT '[]'");
    await addCol('attacks', "TEXT DEFAULT '[]'");
    await addCol('equipment', "TEXT DEFAULT '[]'");

    await addCol('currency',
        "TEXT DEFAULT '{\"cp\":0,\"sp\":0,\"ep\":0,\"gp\":0,\"pp\":0}'");

    await addCol('knownSpells', "TEXT DEFAULT '[]'");
    await addCol('spellSlots', "TEXT DEFAULT '{}'");
    await addCol('spellcastingAbility', "TEXT");

    await addCol('createdAt', 'INTEGER NOT NULL DEFAULT 0');
    await addCol('updatedAt', 'INTEGER NOT NULL DEFAULT 0');
    await addCol('userId', 'INTEGER');
    await addCol('isFavorite', 'INTEGER DEFAULT 0');
    await addCol('portraitUrl', 'TEXT');

    // Таблица сессий
    final tables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name='${DbConstants.tableSessions}'");
    if (tables.isEmpty) {
      await db.execute(DbConstants.createSessionsTable);
    }

    // Таблица заклинаний (кэш)
    final spellsTable = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name='${DbConstants.tableSpells}'");
    if (spellsTable.isEmpty) {
      await db.execute(DbConstants.createSpellsTable);
    }

    // Таблица монстров (кэш)
    final monstersTable = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name='${DbConstants.tableMonsters}'");
    if (monstersTable.isEmpty) {
      await db.execute(DbConstants.createMonstersTable);
    }

    // Таблица кэша справочника
    final referenceCacheTable = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name='${DbConstants.tableReferenceCache}'");
    if (referenceCacheTable.isEmpty) {
      await db.execute(DbConstants.createReferenceCacheTable);
    }

    // Таблица избранного справочника
    final referenceFavoritesTable = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name='${DbConstants.tableReferenceFavorites}'");
    if (referenceFavoritesTable.isEmpty) {
      await db.execute(DbConstants.createReferenceFavoritesTable);
    }
  }

  /// Получает список колонок таблицы
  Future<Set<String>> _getColumns(Database db, String table) async {
    final rows = await db.rawQuery('PRAGMA table_info($table)');
    final names = rows.map((r) => (r['name'] as String)).toSet();
    return names;
  }

  // CRUD персонажей
  Future<List<Character>> getAllCharacters({int? userId}) async {
    final db = await database;
    final result = await db.query(
      DbConstants.tableCharacters,
      where: userId != null ? '${DbConstants.colUserId} = ?' : null,
      whereArgs: userId != null ? [userId] : null,
      orderBy: 'isFavorite DESC, ${DbConstants.colName} COLLATE NOCASE ASC',
    );
    return result.map((json) => Character.fromMap(json)).toList();
  }

  /// Получает персонажа по ID
  Future<Character?> getById(int id, {int? userId}) async {
    final db = await database;
    String? where;
    List<Object?>? whereArgs;

    if (userId != null) {
      where = '${DbConstants.colId} = ? AND ${DbConstants.colUserId} = ?';
      whereArgs = [id, userId];
    } else {
      where = '${DbConstants.colId} = ?';
      whereArgs = [id];
    }

    final rows = await db.query(
      DbConstants.tableCharacters,
      where: where,
      whereArgs: whereArgs,
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Character.fromMap(rows.first);
  }

  /// Вставляет персонажа в базу данных
  Future<Character> insert(Character character) async {
    final db = await database;
    final map = Map<String, dynamic>.from(character.toMap());
    map.remove('id');
    map.removeWhere((_, v) => v == null);
    final id = await db.insert(
      DbConstants.tableCharacters,
      map,
    );
    return character.copyWith(id: id);
  }

  /// Обновляет персонажа в базу данных
  Future<int> update(Character character) async {
    final db = await database;
    return await db.update(
      DbConstants.tableCharacters,
      character.toMap(),
      where: '${DbConstants.colId} = ?',
      whereArgs: [character.id],
    );
  }

  /// Удаляет персонажа из базы данных
  Future<int> delete(int id, {int? userId}) async {
    final db = await database;
    String? where;
    List<Object?>? whereArgs;

    if (userId != null) {
      where = '${DbConstants.colId} = ? AND ${DbConstants.colUserId} = ?';
      whereArgs = [id, userId];
    } else {
      where = '${DbConstants.colId} = ?';
      whereArgs = [id];
    }

    return await db.delete(
      DbConstants.tableCharacters,
      where: where,
      whereArgs: whereArgs,
    );
  }

  // CRUD сессий (локально)
  Future<List<Map<String, dynamic>>> getAllSessions() async {
    final db = await database;
    return await db.query(
      DbConstants.tableSessions,
      orderBy: 'date DESC',
    );
  }

  Future<int> insertSession(Map<String, dynamic> row) async {
    final db = await database;
    return await db.insert(DbConstants.tableSessions, row);
  }

  Future<int> updateSession(Map<String, dynamic> row) async {
    final db = await database;
    return await db.update(
      DbConstants.tableSessions,
      row,
      where: '${DbConstants.colId} = ?',
      whereArgs: [row[DbConstants.colId]],
    );
  }

  Future<int> deleteSession(int id) async {
    final db = await database;
    return await db.delete(
      DbConstants.tableSessions,
      where: '${DbConstants.colId} = ?',
      whereArgs: [id],
    );
  }

  // Кэш справочника
  Future<void> cacheSpells(List<Spell> spells) async {
    final db = await database;
    final batch = db.batch();
    for (final s in spells) {
      batch.insert(
        DbConstants.tableSpells,
        {
          'slug': s.slug,
          'name': s.name,
          'level': s.level,
          'school': s.school,
          'json_data': jsonEncode({
            'slug': s.slug,
            'name': s.name,
            'desc': s.desc,
            'higher_level': s.higherLevel,
            'range': s.range,
            'components': s.components,
            'material': s.material,
            'ritual': s.ritual,
            'duration': s.duration,
            'concentration': s.concentration,
            'casting_time': s.castingTime,
            'level': s.level,
            'school': s.school,
            'dnd_class': s.dndClass,
          }),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<Spell>> getCachedSpells({String? query}) async {
    final db = await database;
    String? where;
    List<Object?>? args;

    if (query != null && query.isNotEmpty) {
      where = 'name LIKE ?';
      args = ['%$query%'];
    }

    final rows = await db.query(
      DbConstants.tableSpells,
      where: where,
      whereArgs: args,
      limit: 100,
    );
    return rows.map((r) {
      final json = jsonDecode(r['json_data'] as String);
      return Spell.fromJson(json);
    }).toList();
  }

  Future<void> cacheMonsters(List<Monster> monsters) async {
    final db = await database;
    final batch = db.batch();
    for (final m in monsters) {
      batch.insert(
        DbConstants.tableMonsters,
        {
          'slug': m.slug,
          'name': m.name,
          'type': m.type,
          'cr': m.challengeRating,
          'json_data': jsonEncode({
            'slug': m.slug,
            'name': m.name,
            'size': m.size,
            'type': m.type,
            'alignment': m.alignment,
            'armor_class': m.armorClass,
            'hit_points': m.hitPoints,
            'hit_dice': m.hitDice,
            'challenge_rating': m.challengeRating,
            'speed': m.speed,
            'strength': m.strength,
            'dexterity': m.dexterity,
            'constitution': m.constitution,
            'intelligence': m.intelligence,
            'wisdom': m.wisdom,
            'charisma': m.charisma,
          }),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<Monster>> getCachedMonsters({String? query}) async {
    final db = await database;
    String? where;
    List<Object?>? args;

    if (query != null && query.isNotEmpty) {
      where = 'name LIKE ?';
      args = ['%$query%'];
    }

    final rows = await db.query(
      DbConstants.tableMonsters,
      where: where,
      whereArgs: args,
      limit: 100,
    );
    return rows.map((r) {
      final json = jsonDecode(r['json_data'] as String);
      return Monster.fromJson(json);
    }).toList();
  }

  // Reference Cache (для переводов)

  /// Сохраняет переведенный элемент в кэш
  Future<void> cacheReferenceItem({
    required String type,
    required String slug,
    required String nameEn,
    required String nameRu,
    required Map<String, dynamic> jsonData,
    String source = 'open5e',
    String lang = 'ru',
  }) async {
    final db = await database;
    await db.insert(
      DbConstants.tableReferenceCache,
      {
        'type': type,
        'slug': slug,
        'source': source,
        'lang': lang,
        'name_en': nameEn,
        'name_ru': nameRu,
        'json': jsonEncode(jsonData),
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Получает переведенный элемент из кэша
  Future<Map<String, dynamic>?> getCachedReferenceItem({
    required String type,
    required String slug,
    String lang = 'ru',
  }) async {
    final db = await database;
    final rows = await db.query(
      DbConstants.tableReferenceCache,
      where: 'type = ? AND slug = ? AND lang = ?',
      whereArgs: [type, slug, lang],
      limit: 1,
    );

    if (rows.isEmpty) return null;

    final row = rows.first;
    return {
      'name_ru': row['name_ru'] as String?,
      'name_en': row['name_en'] as String?,
      'json': jsonDecode(row['json'] as String),
      'updated_at': row['updated_at'] as int,
    };
  }

  /// Получает список переведенных элементов из кэша
  Future<List<Map<String, dynamic>>> getCachedReferenceItems({
    required String type,
    String? search,
    String lang = 'ru',
    int? limit,
  }) async {
    final db = await database;
    String? where;
    List<Object?>? whereArgs;

    if (search != null && search.isNotEmpty) {
      // Разбиваем поиск на токены, чтобы каждый токен должен был встретиться
      // в одном из ключевых текстовых полей кеша
      final tokens = search
          .trim()
          .toLowerCase()
          .split(RegExp(r'\s+'))
          .where((token) => token.isNotEmpty)
          .toList(growable: false);
      if (tokens.isEmpty) {
        where = 'type = ? AND lang = ?';
        whereArgs = [type, lang];
      } else {
        final tokenClauses = List.generate(
          tokens.length,
          (_) => '(name_ru LIKE ? OR name_en LIKE ? OR slug LIKE ? OR json LIKE ?)',
        ).join(' AND ');

        where = 'type = ? AND lang = ? AND $tokenClauses';
        whereArgs = [type, lang];
        for (final token in tokens) {
          final pattern = '%$token%';
          whereArgs.addAll([pattern, pattern, pattern, pattern]);
        }
      }
    } else {
      where = 'type = ? AND lang = ?';
      whereArgs = [type, lang];
    }

    final rows = await db.query(
      DbConstants.tableReferenceCache,
      where: where,
      whereArgs: whereArgs,
      orderBy: 'name_ru ASC',
      limit: limit,
    );

    return rows.map((row) {
      return {
        'slug': row['slug'] as String,
        'name_ru': row['name_ru'] as String?,
        'name_en': row['name_en'] as String?,
        'json': jsonDecode(row['json'] as String),
        'updated_at': row['updated_at'] as int,
      };
    }).toList();
  }

  /// Кандидаты для умного поиска: строка попадает в выборку, если совпадает хотя бы один токен
  /// Дальнейшая фильтрация и ранжирование — на стороне приложения
  Future<List<Map<String, dynamic>>> getCachedReferenceSearchCandidates({
    required String type,
    required List<String> tokens,
    String lang = 'ru',
    int limit = 450,
  }) async {
    final db = await database;
    if (tokens.isEmpty) {
      return getCachedReferenceItems(type: type, search: null, lang: lang, limit: limit);
    }

    final orClauses = <String>[];
    final whereArgs = <Object?>[type, lang];

    for (final token in tokens) {
      if (token.length < 1) continue;
      final pattern = '%$token%';
      orClauses.add(
        '(name_ru LIKE ? OR name_en LIKE ? OR slug LIKE ? OR json LIKE ?)',
      );
      whereArgs.addAll([pattern, pattern, pattern, pattern]);
    }

    if (orClauses.isEmpty) {
      return getCachedReferenceItems(type: type, search: null, lang: lang, limit: limit);
    }

    final where = 'type = ? AND lang = ? AND (${orClauses.join(' OR ')})';

    final rows = await db.query(
      DbConstants.tableReferenceCache,
      where: where,
      whereArgs: whereArgs,
      orderBy: 'name_ru ASC',
      limit: limit,
    );

    return rows.map((row) {
      return {
        'slug': row['slug'] as String,
        'name_ru': row['name_ru'] as String?,
        'name_en': row['name_en'] as String?,
        'json': jsonDecode(row['json'] as String),
        'updated_at': row['updated_at'] as int,
      };
    }).toList();
  }

  /// Проверяет, есть ли элемент в кэше
  Future<bool> hasCachedReferenceItem({
    required String type,
    required String slug,
    String lang = 'ru',
  }) async {
    final db = await database;
    final rows = await db.query(
      DbConstants.tableReferenceCache,
      columns: ['id'],
      where: 'type = ? AND slug = ? AND lang = ?',
      whereArgs: [type, slug, lang],
      limit: 1,
    );
    return rows.isNotEmpty;
  }
}
