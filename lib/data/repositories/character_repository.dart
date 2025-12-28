import '../db/db_helper.dart';
import '../../domain/models/character/character_model.dart';

class CharacterRepository {
  final DBHelper _dbHelper = DBHelper.instance;
  int? _currentUserId;

  void setUserId(int? userId) {
    _currentUserId = userId;
  }

  Future<List<Character>> getAll() async {
    return _dbHelper.getAllCharacters(userId: _currentUserId);
  }

  Future<Character?> getById(int id) async {
    return _dbHelper.getById(id, userId: _currentUserId);
  }

  Future<Character> create(Character character) async {
    final characterWithUserId = character.userId != null
        ? character
        : character.copyWith(userId: _currentUserId);
    return _dbHelper.insert(characterWithUserId);
  }

  Future<void> update(Character character) async {
    if (character.id == null)
      throw Exception('Cannot update character without ID');
    final characterWithUserId = character.userId != null
        ? character
        : character.copyWith(userId: _currentUserId);
    await _dbHelper.update(characterWithUserId);
  }

  Future<void> delete(int id) async {
    await _dbHelper.delete(id, userId: _currentUserId);
  }
}
