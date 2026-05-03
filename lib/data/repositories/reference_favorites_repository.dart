import 'package:sqflite/sqflite.dart';

import '../db/db_constants.dart';
import '../db/db_helper.dart';
import '../../domain/models/reference/reference_favorite_model.dart';
import '../../domain/reference/search/reference_search_ranker.dart';

/// Repository for reference favorites (SQLite)
class ReferenceFavoritesRepository {
  /// Помощник для работы с базой данных
  final DBHelper _dbHelper = DBHelper.instance;

  /// Получает базу данных
  Future<Database> get _db async => _dbHelper.database;

  /// Создает или обновляет избранное
  Future<void> upsert(ReferenceFavorite favorite) async {
    final db = await _db;
    await db.insert(
      DbConstants.tableReferenceFavorites,
      favorite.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Удаляет избранное
  Future<void> remove({
    required String categoryId,
    required String itemId,
  }) async {
    final db = await _db;
    await db.delete(
      DbConstants.tableReferenceFavorites,
      where: 'category_id = ? AND item_id = ?',
      whereArgs: [categoryId, itemId],
    );
  }

  /// Проверяет, существует ли избранное
  Future<bool> exists({
    required String categoryId,
    required String itemId,
  }) async {
    final db = await _db;
    final rows = await db.query(
      DbConstants.tableReferenceFavorites,
      columns: const ['id'],
      where: 'category_id = ? AND item_id = ?',
      whereArgs: [categoryId, itemId],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  /// Получает все избранное
  /// При непустом [search] — умное ранжирование (те же правила, что и в справочнике)
  Future<List<ReferenceFavorite>> getAll({String? search}) async {
    final db = await _db;

    final q = search?.trim();
    final rows = q != null && q.isNotEmpty
        ? await db.query(
            DbConstants.tableReferenceFavorites,
            orderBy: 'added_at DESC',
            limit: 800,
          )
        : await db.query(
            DbConstants.tableReferenceFavorites,
            orderBy: 'added_at DESC',
          );

    var list = rows.map((r) => ReferenceFavorite.fromMap(r)).toList();

    if (q != null && q.isNotEmpty) {
      list = ReferenceSearchRanker.rankFavorites(list, q);
    }

    return list;
  }
}
