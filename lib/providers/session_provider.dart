import 'dart:async';

import '../domain/models/session/session_model.dart';
import '../domain/models/session/session_participant_model.dart';
import '../domain/models/session/session_message_model.dart';
import '../domain/models/session/session_journal_model.dart';
import '../data/repositories/session_repository.dart';
import '../data/repositories/character_repository.dart';
import '../data/repositories/chat/firestore_chat_repository.dart';
import '../core/base_provider.dart';
import '../core/constants/app_strings.dart';
import '../core/utils/error_handler.dart';
import '../services/in_app_notifications/in_app_notifications_scheduler.dart';
import 'character_provider.dart';
import '../domain/models/chat/conversation_ref.dart';
import '../domain/models/chat/conversation_settings.dart';

class SessionProvider extends BaseProvider {
  final SessionRepository _repo = SessionRepository();
  final CharacterRepository _characterRepo = CharacterRepository();

  List<Session> _sessions = [];
  List<Session> _availableSessions = [];
  DateTime? _lastSessionsFetchedAt;
  DateTime? _lastAvailableFetchedAt;
  bool _isInitialLoading = false;
  bool _isRefreshing = false;
  int _sessionsRequestVersion = 0;
  int _availableRequestVersion = 0;
  int _sessionDataRevision = 0;

  List<Session> get sessions => _sessions;
  List<Session> get availableSessions => _availableSessions;
  bool get isInitialLoading => _isInitialLoading;
  bool get isRefreshing => _isRefreshing;
  DateTime? get lastSessionsFetchedAt => _lastSessionsFetchedAt;
  DateTime? get lastAvailableFetchedAt => _lastAvailableFetchedAt;
  int get sessionDataRevision => _sessionDataRevision;

  Future<void> loadSessions({bool force = false}) async {
    if (!force && _isFresh(_lastSessionsFetchedAt)) return;
    final int requestVersion = ++_sessionsRequestVersion;
    final bool firstLoad = _sessions.isEmpty;
    _setLoadingPhase(firstLoad: firstLoad, loading: true);
    try {
      clearError();
      final next = await _repo.getSessions();
      if (requestVersion != _sessionsRequestVersion) return;
      _sessions = next;
      _lastSessionsFetchedAt = DateTime.now();
      notifyListeners();
    } catch (e) {
      setError(ErrorHandler.message(e));
    } finally {
      if (requestVersion == _sessionsRequestVersion) {
        _setLoadingPhase(firstLoad: firstLoad, loading: false);
      }
    }
  }

  Future<void> loadAvailableSessions({bool force = false}) async {
    if (!force && _isFresh(_lastAvailableFetchedAt)) return;
    final int requestVersion = ++_availableRequestVersion;
    final bool firstLoad = _availableSessions.isEmpty;
    _setLoadingPhase(firstLoad: firstLoad, loading: true);
    try {
      clearError();
      final next = await _repo.getAvailableSessions();
      if (requestVersion != _availableRequestVersion) return;
      _availableSessions = next;
      _lastAvailableFetchedAt = DateTime.now();
      notifyListeners();
    } catch (e) {
      setError(ErrorHandler.message(e));
    } finally {
      if (requestVersion == _availableRequestVersion) {
        _setLoadingPhase(firstLoad: firstLoad, loading: false);
      }
    }
  }

  Future<void> ensureFresh({Duration maxAge = const Duration(seconds: 20)}) async {
    final now = DateTime.now();
    final sessionsFresh = _lastSessionsFetchedAt != null &&
        now.difference(_lastSessionsFetchedAt!) <= maxAge;
    final availableFresh = _lastAvailableFetchedAt != null &&
        now.difference(_lastAvailableFetchedAt!) <= maxAge;
    if (!sessionsFresh) {
      await loadSessions(force: true);
    }
    if (!availableFresh) {
      await loadAvailableSessions(force: true);
    }
  }

  Future<Session?> createSession({
    required String name,
    String? description,
    required bool allowJoinByCode,
    bool showRoleLevelInChatMessages = true,
  }) async {
    final result = await executeWithLoading(() async {
      final session = await _repo.createSession(
        name: name,
        description: description,
        allowJoinByCode: allowJoinByCode,
      );
      // Оптимистично добавляем в список сразу, чтобы UI обновился мгновенно.
      if (_sessions.every((s) => s.id != session.id)) {
        _sessions = [session, ..._sessions];
        notifyListeners();
      }

      // Фоновая синхронизация (подтянет актуальные поля и порядок).
      unawaited(loadSessions(force: true));

      // Настройки чата кампании в Firestore (по возможности).
      try {
        final chatRepo = FirestoreChatRepository();
        await chatRepo.ensureConversationExists(
          conversation: ConversationRef.campaign(sessionId: session.id),
          memberUserIds: [session.masterId],
          settings: ConversationSettings(
            showRoleLevelInMessages: showRoleLevelInChatMessages,
          ),
        );
      } catch (_) {}
      return session;
    });
    return result;
  }

  Future<bool> updateSession({
    required int id,
    String? name,
    String? description,
    bool? allowJoinByCode,
  }) async {
    final result = await execute(() async {
      await _repo.updateSession(
        id: id,
        name: name,
        description: description,
        allowJoinByCode: allowJoinByCode,
      );
      await loadSessions(force: true);
      return true;
    });
    return result != null;
  }

  Future<bool> deleteSession(int id) async {
    final result = await execute(() async {
      await _repo.deleteSession(id);
      // Оптимистично удаляем из локального списка сразу, чтобы UI обновился мгновенно.
      final nextSessions = _sessions.where((s) => s.id != id).toList();
      final nextAvailable =
          _availableSessions.where((s) => s.id != id).toList();
      final changed = nextSessions.length != _sessions.length ||
          nextAvailable.length != _availableSessions.length;
      _sessions = nextSessions;
      _availableSessions = nextAvailable;
      if (changed) notifyListeners();

      // Фоновая синхронизация с сервером (на случай если что-то еще изменилось).
      unawaited(loadSessions(force: true));
      unawaited(loadAvailableSessions(force: true));
      InAppNotificationsScheduler.instance.schedule();
      return true;
    });
    return result != null;
  }

  Future<bool> inviteFriend({
    required int sessionId,
    required int friendId,
  }) async {
    final result = await execute(() async {
      await _repo.inviteFriend(
        sessionId: sessionId,
        friendId: friendId,
      );
      InAppNotificationsScheduler.instance.schedule();
      return true;
    });
    return result != null;
  }

  Future<bool> joinSession(String inviteCode) async {
    final result = await execute(() async {
      await _repo.joinSession(inviteCode);
      await loadSessions(force: true);
      await loadAvailableSessions(force: true);
      InAppNotificationsScheduler.instance.schedule();
      return true;
    });
    return result != null;
  }

  Future<bool> joinSessionById(int sessionId) async {
    final result = await execute(() async {
      await _repo.joinSessionById(sessionId);
      await loadSessions(force: true);
      await loadAvailableSessions(force: true);
      InAppNotificationsScheduler.instance.schedule();
      return true;
    });
    return result != null;
  }

  Future<bool> leaveSession(int sessionId) async {
    final result = await execute(() async {
      await _repo.leaveSession(sessionId);
      // Оптимистично убираем сессию из списка, чтобы UI обновился мгновенно.
      final nextSessions = _sessions.where((s) => s.id != sessionId).toList();
      final nextAvailable =
          _availableSessions.where((s) => s.id != sessionId).toList();
      final changed = nextSessions.length != _sessions.length ||
          nextAvailable.length != _availableSessions.length;
      _sessions = nextSessions;
      _availableSessions = nextAvailable;
      if (changed) notifyListeners();

      // Синхронизируемся с сервером в фоне (и обновляем доступные, т.к. после выхода
      // сессия может стать доступной по коду/дружбе).
      unawaited(loadSessions(force: true));
      unawaited(loadAvailableSessions(force: true));
      InAppNotificationsScheduler.instance.schedule();
      return true;
    });
    return result != null;
  }

  Future<bool> removeParticipant({
    required int sessionId,
    required int participantId,
  }) async {
    final result = await execute(() async {
      await _repo.removeParticipant(
        sessionId: sessionId,
        participantId: participantId,
      );
      _bumpSessionRevision();
      unawaited(loadSessions(force: true));
      unawaited(loadAvailableSessions(force: true));
      return true;
    });
    return result != null;
  }

  Future<List<SessionParticipant>> getSessionParticipants(int sessionId) async {
    final result = await execute(() async {
      return await _repo.getSessionParticipants(sessionId);
    });
    return result ?? [];
  }

  Future<SessionParticipant?> getCurrentTurn(int sessionId) async {
    final result = await execute(() async {
      return await _repo.getCurrentTurn(sessionId);
    });
    return result;
  }

  Future<int> getCurrentRound(int sessionId) async {
    final result = await execute(() async {
      return await _repo.getCurrentRound(sessionId);
    });
    return result ?? 1;
  }

  Future<bool> addParticipant({
    required int sessionId,
    required String role,
    required String name,
    required int hp,
    required int ac,
    required int initiative,
  }) async {
    final result = await execute(() async {
      await _repo.addParticipant(
        sessionId: sessionId,
        role: role,
        name: name,
        hp: hp,
        ac: ac,
        initiative: initiative,
      );
      _bumpSessionRevision();
      unawaited(loadSessions(force: true));
      return true;
    });
    return result != null;
  }

  Future<bool> takeTurn({
    required int sessionId,
    required int participantId,
    required String action,
  }) async {
    final result = await execute(() async {
      await _repo.takeTurn(
        sessionId: sessionId,
        participantId: participantId,
        action: action,
      );
      _bumpSessionRevision();
      return true;
    });
    return result != null;
  }

  Future<bool> nextTurn(int sessionId) async {
    final result = await execute(() async {
      await _repo.nextTurn(sessionId);
      _bumpSessionRevision();
      return true;
    });
    return result != null;
  }

  Future<bool> updateParticipantHp({
    required int sessionId,
    required int participantId,
    required int newHp,
  }) async {
    final result = await execute(() async {
      await _repo.updateParticipantHp(
        sessionId: sessionId,
        participantId: participantId,
        newHp: newHp,
      );
      _bumpSessionRevision();
      return true;
    });
    return result != null;
  }

  Future<bool> selectCharacter({
    required int sessionId,
    required int participantId,
    required int characterId,
    CharacterProvider? characterProvider,
  }) async {
    final result = await execute(() async {
      final character = await _characterRepo.getById(characterId);
      if (character == null) {
        throw Exception(AppStrings.characterNotFound);
      }

      // Синхронизируем персонажа с сервером (создаем или обновляем в MySQL)
      final serverCharacterId = await _repo.syncCharacter(character.toMap());

      if (serverCharacterId != characterId && characterProvider != null) {
        await characterProvider.updateCharacterId(
            characterId, serverCharacterId);
      }

      await _repo.selectCharacter(
        sessionId: sessionId,
        participantId: participantId,
        characterId: serverCharacterId,
      );
      _bumpSessionRevision();
      unawaited(loadSessions(force: true));
      return true;
    });
    return result != null;
  }

  Future<bool> deselectCharacter({
    required int sessionId,
    required int participantId,
  }) async {
    final result = await execute(() async {
      await _repo.deselectCharacter(
        sessionId: sessionId,
        participantId: participantId,
      );
      _bumpSessionRevision();
      unawaited(loadSessions(force: true));
      return true;
    });
    return result != null;
  }

  // === ЧАТ ===
  Future<List<SessionMessage>> getSessionMessages(int sessionId) async {
    final result = await execute(() async {
      return await _repo.getSessionMessages(sessionId);
    });
    return result ?? [];
  }

  Future<bool> sendMessage({
    required int sessionId,
    required String message,
  }) async {
    final result = await execute(() async {
      await _repo.sendMessage(
        sessionId: sessionId,
        message: message,
      );
      return true;
    });
    return result != null;
  }

  Future<bool> sendDiceRoll({
    required int sessionId,
    required int diceValue,
    required String diceType,
    int? modifier,
  }) async {
    final result = await execute(() async {
      await _repo.sendDiceRoll(
        sessionId: sessionId,
        diceValue: diceValue,
        diceType: diceType,
        modifier: modifier,
      );
      return true;
    });
    return result != null;
  }

  // === ГОТОВНОСТЬ ===
  Future<bool> setParticipantReady({
    required int sessionId,
    required bool isReady,
  }) async {
    final result = await execute(() async {
      await _repo.setParticipantReady(
        sessionId: sessionId,
        isReady: isReady,
      );
      _bumpSessionRevision();
      unawaited(loadSessions(force: true));
      return true;
    });
    return result != null;
  }

  // === НАЧАЛО ИГРЫ ===
  Future<bool> startGame(int sessionId) async {
    final result = await execute(() async {
      await _repo.startGame(sessionId);
      _bumpSessionRevision();
      unawaited(loadSessions(force: true));
      return true;
    });
    return result != null;
  }

  Future<bool> endCombat(int sessionId) async {
    final result = await execute(() async {
      await _repo.endCombat(sessionId);
      _bumpSessionRevision();
      unawaited(loadSessions(force: true));
      return true;
    });
    return result != null;
  }

  // === ЖУРНАЛ ===
  Future<List<SessionJournal>> getSessionJournal(int sessionId) async {
    final result = await execute(() async {
      return await _repo.getSessionJournal(sessionId);
    });
    return result ?? [];
  }

  Future<bool> createJournalEntry({
    required int sessionId,
    required String title,
    required String description,
    String? loot,
  }) async {
    final result = await execute(() async {
      await _repo.createJournalEntry(
        sessionId: sessionId,
        title: title,
        description: description,
        loot: loot,
      );
      return true;
    });
    return result != null;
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

  void _bumpSessionRevision() {
    _sessionDataRevision++;
    notifyListeners();
  }
}
