import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/character_model.dart';

class DBHelper {
  static final DBHelper instance = DBHelper._init();
  static Database? _database;

  DBHelper._init();

  Future<Database> get database async {
    _database ??= await _initDB('dnd_assistant.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 4,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
      onOpen: (db) async {
        await _ensureSchema(db);
      },
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE characters (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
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
        updatedAt INTEGER NOT NULL
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    await _ensureSchema(db);
  }

  Future<void> _ensureSchema(Database db) async {
    final columns = await _getColumns(db, 'characters');

    Future<void> addCol(String name, String sqlTypeWithDefault) async {
      if (!columns.contains(name)) {
        await db.execute(
            'ALTER TABLE characters ADD COLUMN $name $sqlTypeWithDefault');
      }
    }

    await addCol('level', 'INTEGER NOT NULL DEFAULT 1');
    await addCol('experience', 'INTEGER NOT NULL DEFAULT 0');

    await addCol('race', "TEXT NOT NULL DEFAULT 'Человек'");
    await addCol('characterClass', "TEXT NOT NULL DEFAULT 'Воин'");
    await addCol('background', "TEXT NOT NULL DEFAULT '—'");
    await addCol('alignment', "TEXT NOT NULL DEFAULT '—'");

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
  }

  Future<Set<String>> _getColumns(Database db, String table) async {
    final rows = await db.rawQuery('PRAGMA table_info($table)');
    final names = rows.map((r) => (r['name'] as String)).toSet();
    return names;
  }

  // --- CRUD ---
  Future<List<Character>> getAllCharacters() async {
    final db = await database;
    final result = await db.query('characters', orderBy: 'name ASC');
    return result.map((json) => Character.fromMap(json)).toList();
  }

  Future<Character?> getById(int id) async {
    final db = await database;
    final rows = await db.query('characters',
        where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return Character.fromMap(rows.first);
  }

  Future<Character> insert(Character character) async {
    final db = await database;
    final id = await db.insert('characters', character.toMap());
    return character.copyWith(id: id);
  }

  Future<int> update(Character character) async {
    final db = await database;
    return await db.update(
      'characters',
      character.toMap(),
      where: 'id = ?',
      whereArgs: [character.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await database;
    return await db.delete('characters', where: 'id = ?', whereArgs: [id]);
  }
}
