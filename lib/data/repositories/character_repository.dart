import '../db/db_helper.dart';
import '../../domain/models/character/character_model.dart';

/// Репозиторий для работы с персонажами.
class CharacterRepository {
  /// Помощник для работы с базой данных.
  final DBHelper _dbHelper = DBHelper.instance;
  int? _currentUserId;

  /// Устанавливает ID пользователя.
  void setUserId(int? userId) {
    _currentUserId = userId;
  }

  /// Получает все персонажи.
  Future<List<Character>> getAll() async {
    return _dbHelper.getAllCharacters(userId: _currentUserId);
  }

  /// Получает персонажа по ID.
  Future<Character?> getById(int id) async {
    return _dbHelper.getById(id, userId: _currentUserId);
  }

  /// Создает персонажа.
  Future<Character> create(Character character) async {
    final Character toWrite = _currentUserId != null
        ? character.copyWith(userId: _currentUserId)
        : character;
    return _dbHelper.insert(toWrite);
  }

  /// Обновляет персонажа.
  Future<void> update(Character character) async {
    if (character.id == null) {
      throw Exception('Cannot update character without ID');
    }
    final Character toWrite = _currentUserId != null
        ? character.copyWith(userId: _currentUserId)
        : character;
    await _dbHelper.update(toWrite);
  }

  Future<void> delete(int id) async {
    await _dbHelper.delete(id, userId: _currentUserId);
  }
}
