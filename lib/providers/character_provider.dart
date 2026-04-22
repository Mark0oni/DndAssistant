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
  bool _isInitialLoading = false;
  bool _isRefreshing = false;
  DateTime? _lastFetchedAt;

  List<Character> get characters {
    final sorted = List<Character>.from(_characters);
    sorted.sort(_compareCharacters);
    return sorted;
  }
  bool get isInitialLoading => _isInitialLoading;
  bool get isRefreshing => _isRefreshing;
  DateTime? get lastFetchedAt => _lastFetchedAt;

  int _compareCharacters(Character a, Character b) {
    if (a.isFavorite != b.isFavorite) {
      return a.isFavorite ? -1 : 1;
    }
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  }

  void setUserId(int? userId) {
    if (_userId != userId) {
      _userId = userId;
      _repo.setUserId(userId);
      _characters = [];
      notifyListeners();
    }
  }

  Future<void> loadAll({bool force = false}) async {
    if (!force && _isFresh(_lastFetchedAt)) return;
    final firstLoad = _characters.isEmpty;
    _setLoadingPhase(firstLoad: firstLoad, loading: true);
    try {
      clearError();
      _characters = await _repo.getAll();
      _lastFetchedAt = DateTime.now();
      notifyListeners();
    } catch (e) {
      setError(e.toString());
    } finally {
      _setLoadingPhase(firstLoad: firstLoad, loading: false);
    }
  }

  Future<void> ensureFresh({Duration maxAge = const Duration(seconds: 20)}) async {
    if (_isFresh(_lastFetchedAt, maxAge: maxAge)) return;
    await loadAll(force: true);
  }

  Future<bool> add(Character character) async {
    final created = await execute(() async {
      final result = await _repo.create(character);
      _characters.add(result);
      _lastFetchedAt = DateTime.now();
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
      _lastFetchedAt = DateTime.now();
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
      _lastFetchedAt = DateTime.now();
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
      _lastFetchedAt = DateTime.now();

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
      _lastFetchedAt = DateTime.now();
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
      'portraitUrl': serverData['portrait_url'] ??
          serverData['portraitUrl'] ??
          serverData['avatar_url'],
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

  bool _isFresh(DateTime? moment, {Duration maxAge = const Duration(seconds: 20)}) {
    if (moment == null) return false;
    return DateTime.now().difference(moment) <= maxAge;
  }

  void _setLoadingPhase({required bool firstLoad, required bool loading}) {
    var changed = false;
    if (firstLoad) {
      if (_isInitialLoading != loading) {
        _isInitialLoading = loading;
        changed = true;
      }
    } else {
      if (_isRefreshing != loading) {
        _isRefreshing = loading;
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }
}
