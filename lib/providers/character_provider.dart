import '../domain/models/character/character_model.dart';
import '../data/repositories/character_repository.dart';
import '../data/repositories/session_repository.dart';
import 'session_provider.dart';
import '../core/base_provider.dart';

class CharacterProvider extends BaseProvider {
  final CharacterRepository _repo = CharacterRepository();
  final SessionRepository _sessionRepo = SessionRepository();
  int? _userId;

  List<Character> _characters = [];

  List<Character> get characters => _characters;

  void setUserId(int? userId) {
    if (_userId != userId) {
      _userId = userId;
      _repo.setUserId(userId);
      _characters = [];
      notifyListeners();
    }
  }

  Future<void> loadAll() async {
    await executeWithLoading(() async {
      _characters = await _repo.getAll();
    });
  }

  Future<bool> add(Character character) async {
    final created = await execute(() async {
      final result = await _repo.create(character);
      _characters.add(result);
      notifyListeners();
      return result;
    });
    return created != null;
  }

  Future<bool> update(Character character) async {
    final result = await execute(() async {
      await _repo.update(character);
      final index = _characters.indexWhere((c) => c.id == character.id);
      if (index != -1) {
        _characters[index] = character;
      }
      notifyListeners();
      return character;
    });
    return result != null;
  }

  Future<bool> toggleFavorite(int characterId) async {
    final result = await execute(() async {
      final character = await _repo.getById(characterId);
      if (character == null) {
        return false;
      }

      final updatedCharacter = character.copyWith(
        isFavorite: !character.isFavorite,
      );
      await _repo.update(updatedCharacter);

      final index = _characters.indexWhere((c) => c.id == characterId);
      if (index != -1) {
        _characters[index] = updatedCharacter;
      }
      notifyListeners();
      return true;
    });
    return result != null;
  }

  Future<bool> updateCharacterId(int oldId, int newId) async {
    final result = await execute(() async {
      final character = await _repo.getById(oldId);
      if (character == null) {
        return false;
      }

      final updatedCharacter = character.copyWith(id: newId);
      final created = await _repo.create(updatedCharacter);

      try {
        await _repo.delete(oldId);
      } catch (e) {
        await _repo.delete(newId);
        rethrow;
      }

      final index = _characters.indexWhere((c) => c.id == oldId);
      if (index != -1) {
        _characters[index] = created;
      } else {
        _characters.add(created);
      }

      notifyListeners();
      return true;
    });
    return result != null;
  }

  Future<bool> delete(int id, {SessionProvider? sessionProvider}) async {
    final result = await execute(() async {
      final character = await _repo.getById(id);
      if (character == null) {
        return false;
      }

      if (sessionProvider != null && _userId != null) {
        try {
          await _removeCharacterFromSessions(id, character, sessionProvider);
        } catch (_) {
          // Игнорируем ошибки при удалении персонажа из сессий
        }
      }

      await _repo.delete(id);
      _characters.removeWhere((c) => c.id == id);
      notifyListeners();
      return true;
    });
    return result != null;
  }

  Future<void> _removeCharacterFromSessions(
    int localCharacterId,
    Character character,
    SessionProvider sessionProvider,
  ) async {
    await sessionProvider.loadSessions();

    for (final session in sessionProvider.sessions) {
      try {
        final participants =
            await sessionProvider.getSessionParticipants(session.id);

        for (final participant in participants) {
          if (participant.characterId == null) continue;
          if (participant.userId != _userId) continue;

          final participantCharacterId = participant.characterId!;

          bool shouldRemove = false;

          if (participantCharacterId == localCharacterId) {
            shouldRemove = true;
          } else if (participant.characterName == character.name) {
            try {
              final participantCharacter =
                  await getById(participantCharacterId);
              if (participantCharacter != null &&
                  participantCharacter.userId == _userId &&
                  participantCharacter.name == character.name &&
                  participantCharacter.race == character.race &&
                  participantCharacter.characterClass ==
                      character.characterClass &&
                  participantCharacter.level == character.level) {
                shouldRemove = true;
              }
            } catch (_) {}
          }

          if (shouldRemove) {
            await sessionProvider.deselectCharacter(
              sessionId: session.id,
              participantId: participant.id,
            );
          }
        }
      } catch (_) {}
    }
  }

  Future<Character?> getById(int id, {int? userId}) async {
    final result = await execute(() async {
      final originalUserId = _userId;
      if (userId != null) {
        _repo.setUserId(userId);
      } else {
        _repo.setUserId(null);
      }

      var character = await _repo.getById(id);

      if (character == null) {
        try {
          final serverData = await _sessionRepo.getCharacter(id);
          character = Character.fromMap(_convertServerDataToLocal(serverData));
          await _repo.create(character);
        } catch (e) {
          return null;
        }
      }

      _repo.setUserId(originalUserId);
      return character;
    });
    return result;
  }

  Map<String, dynamic> _convertServerDataToLocal(
      Map<String, dynamic> serverData) {
    return {
      'id': serverData['id'],
      'userId': serverData['user_id'],
      'name': serverData['name'],
      'level': serverData['level'],
      'experience': serverData['experience'],
      'race': serverData['race'],
      'characterClass': serverData['character_class'],
      'background': serverData['background'],
      'alignment': serverData['alignment'],
      'abilityScores': serverData['ability_scores'],
      'inspiration': serverData['inspiration'],
      'maxHp': serverData['max_hp'],
      'currentHp': serverData['current_hp'],
      'armorClass': serverData['armor_class'],
      'speed': serverData['speed'],
      'savingThrows': serverData['saving_throws'],
      'skills': serverData['skills'],
      'expertiseSkills': serverData['expertise_skills'],
      'deathSaveSuccess': serverData['death_save_success'],
      'deathSaveFail': serverData['death_save_fail'],
      'hitDiceType': serverData['hit_dice_type'],
      'hitDiceUsed': serverData['hit_dice_used'],
      'conditions': serverData['conditions'],
      'attacks': serverData['attacks'],
      'equipment': serverData['equipment'],
      'currency': serverData['currency'],
      'knownSpells': serverData['known_spells'],
      'spellSlots': serverData['spell_slots'],
      'spellcastingAbility': serverData['spellcasting_ability'],
      'createdAt': _parseDateTime(serverData['created_at']),
      'updatedAt': _parseDateTime(serverData['updated_at']) != 0
          ? _parseDateTime(serverData['updated_at'])
          : DateTime.now().millisecondsSinceEpoch,
      'isFavorite': serverData['is_favorite'] ?? 0,
    };
  }

  int _parseDateTime(dynamic dateValue) {
    if (dateValue == null) return 0;
    if (dateValue is int) return dateValue;
    if (dateValue is DateTime) return dateValue.millisecondsSinceEpoch;
    if (dateValue is String) {
      try {
        return DateTime.parse(dateValue).millisecondsSinceEpoch;
      } catch (_) {
        return 0;
      }
    }
    return 0;
  }
}
