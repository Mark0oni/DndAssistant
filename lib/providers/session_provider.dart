import 'dart:async';

import '../domain/models/read/session_card_projection.dart';
import '../domain/models/session/session_model.dart';
import '../domain/models/session/session_participant_model.dart';
import '../domain/models/session/session_message_model.dart';
import '../domain/models/session/session_journal_model.dart';
import '../data/repositories/session_repository.dart';
import '../data/repositories/character_repository.dart';
import '../data/repositories/chat/firestore_chat_repository.dart';
import '../data/repositories/read/firestore_sessions_repository.dart';
import '../core/base_provider.dart';
import '../core/constants/app_strings.dart';
import '../core/utils/error_handler.dart';
import '../services/firebase_chat_auth_service.dart';
import 'character_provider.dart';
import '../domain/models/chat/conversation_ref.dart';
import '../domain/models/chat/conversation_settings.dart';

class SessionProvider extends BaseProvider {
  final SessionRepository _repo = SessionRepository();
  final CharacterRepository _characterRepo = CharacterRepository();
  final FirestoreSessionsRepository _readRepo = FirestoreSessionsRepository();

  int? _currentUserId;
  StreamSubscription<List<SessionCardProjection>>? _sessionsSub;
  StreamSubscription<List<SessionCardProjection>>? _availableSub;
  List<Session> _sessions = [];
  List<Session> _availableSessions = [];
  DateTime? _lastSessionsFetchedAt;
  DateTime? _lastAvailableFetchedAt;
  bool _isInitialLoading = false;
  bool _isRefreshing = false;
  int _sessionsRequestVersion = 0;
  int _availableRequestVersion = 0;
  int _sessionDataRevision = 0;
  bool _isFallbackSyncInProgress = false;

  List<Session> get sessions => _sessions;
  List<Session> get availableSessions => _availableSessions;
  bool get isInitialLoading => _isInitialLoading;
  bool get isRefreshing => _isRefreshing;
  DateTime? get lastSessionsFetchedAt => _lastSessionsFetchedAt;
  DateTime? get lastAvailableFetchedAt => _lastAvailableFetchedAt;
  int get sessionDataRevision => _sessionDataRevision;

  void setUserId(int? userId) {
    if (_currentUserId == userId) return;
    _currentUserId = userId;
    _sessionsSub?.cancel();
    _availableSub?.cancel();
    _sessionsSub = null;
    _availableSub = null;
    _sessions = [];
    _availableSessions = [];
    _lastSessionsFetchedAt = null;
    _lastAvailableFetchedAt = null;
    if (userId == null) {
      notifyListeners();
      return;
    }
    _bindSessionStreams();
  }

  Future<void> loadSessions({bool force = false}) async {
    if (_sessionsSub != null) {
      if (force) {
        _bindSessionStreams();
      }
      return;
    }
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
    if (_availableSub != null) {
      if (force) {
        _bindSessionStreams();
      }
      return;
    }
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
    if (_sessionsSub != null && _availableSub != null) return;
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
    int? maxPlayers,
  }) async {
    final result = await executeWithLoading(() async {
      final session = await _repo.createSession(
        name: name,
        description: description,
        allowJoinByCode: allowJoinByCode,
        maxPlayers: maxPlayers,
      );
      // Оптимистично добавляем в список сразу, чтобы UI обновился мгновенно
      if (_sessions.every((s) => s.id != session.id)) {
        _sessions = [session, ..._sessions];
        notifyListeners();
      }

      // Настройки чата кампании в Firestore (по возможности)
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
    int? maxPlayers,
  }) async {
    final result = await execute(() async {
      final updated = await _repo.updateSession(
        id: id,
        name: name,
        description: description,
        allowJoinByCode: allowJoinByCode,
        maxPlayers: maxPlayers,
      );
      _sessions = _sessions
          .map((s) => s.id == id ? updated : s)
          .toList(growable: false);
      _availableSessions = _availableSessions
          .map((s) => s.id == id ? updated : s)
          .toList(growable: false);
      notifyListeners();
      return true;
    });
    return result != null;
  }

  Future<bool> deleteSession(int id) async {
    final result = await execute(() async {
      await _repo.deleteSession(id);
      // Оптимистично удаляем из локального списка сразу, чтобы UI обновился мгновенно
      final nextSessions = _sessions.where((s) => s.id != id).toList();
      final nextAvailable =
          _availableSessions.where((s) => s.id != id).toList();
      final changed = nextSessions.length != _sessions.length ||
          nextAvailable.length != _availableSessions.length;
      _sessions = nextSessions;
      _availableSessions = nextAvailable;
      if (changed) notifyListeners();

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
      return true;
    });
    return result != null;
  }

  Future<bool> joinSession(String inviteCode) async {
    final result = await execute(() async {
      await _repo.joinSession(inviteCode);
      return true;
    });
    return result != null;
  }

  Future<bool> joinSessionById(int sessionId) async {
    final result = await execute(() async {
      await _repo.joinSessionById(sessionId);
      return true;
    });
    return result != null;
  }

  Future<bool> leaveSession(int sessionId) async {
    final result = await execute(() async {
      await _repo.leaveSession(sessionId);
      // Оптимистично убираем сессию из списка, чтобы UI обновился мгновенно
      final nextSessions = _sessions.where((s) => s.id != sessionId).toList();
      final nextAvailable =
          _availableSessions.where((s) => s.id != sessionId).toList();
      final changed = nextSessions.length != _sessions.length ||
          nextAvailable.length != _availableSessions.length;
      _sessions = nextSessions;
      _availableSessions = nextAvailable;
      if (changed) notifyListeners();

      return true;
    });
    return result != null;
  }

  Future<bool> acceptInvite(int sessionId) async {
    final result = await execute(() async {
      await _repo.acceptInvite(sessionId);
      _bumpSessionRevision();
      return true;
    });
    return result != null;
  }

  Future<bool> declineInvite(int sessionId) async {
    final result = await execute(() async {
      await _repo.declineInvite(sessionId);
      _bumpSessionRevision();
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
      return true;
    });
    return result != null;
  }

  // ЧАТ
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

  // ГОТОВНОСТЬ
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
      return true;
    });
    return result != null;
  }

  // НАЧАЛО ИГРЫ
  Future<bool> startGame(int sessionId) async {
    final result = await execute(() async {
      await _repo.startGame(sessionId);
      _bumpSessionRevision();
      return true;
    });
    return result != null;
  }

  Future<bool> stopSession({
    required int sessionId,
    String? reason,
  }) async {
    final result = await execute(() async {
      await _repo.stopSession(sessionId: sessionId, reason: reason);
      _bumpSessionRevision();
      return true;
    });
    return result != null;
  }

  Future<Map<String, dynamic>?> sendSessionAction({
    required int sessionId,
    required String actionType,
    int? participantId,
    bool requiresMasterApproval = false,
    Map<String, dynamic> payload = const {},
  }) async {
    final result = await execute(() async {
      return _repo.sendSessionAction(
        sessionId: sessionId,
        actionType: actionType,
        participantId: participantId,
        requiresMasterApproval: requiresMasterApproval,
        payload: payload,
      );
    });
    return result;
  }

  Future<Map<String, dynamic>?> sendQuickAction({
    required int sessionId,
    required String actionType,
    int? participantId,
    Map<String, dynamic> payload = const {},
  }) async {
    final result = await execute(() async {
      return _repo.sendSessionQuickAction(
        sessionId: sessionId,
        actionType: actionType,
        participantId: participantId,
        payload: payload,
      );
    });
    return result;
  }

  Future<Map<String, dynamic>?> rollSessionDice({
    required int sessionId,
    required String formula,
    String rollContext = 'generic',
    String advantageState = 'normal',
    String sourceType = 'manual',
    int? participantId,
    Map<String, dynamic> payload = const {},
  }) async {
    final result = await execute(() async {
      return _repo.rollSessionDice(
        sessionId: sessionId,
        formula: formula,
        rollContext: rollContext,
        advantageState: advantageState,
        sourceType: sourceType,
        participantId: participantId,
        payload: payload,
      );
    });
    return result;
  }

  // ЖУРНАЛ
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

  void _bindSessionStreams() {
    _bindSessionStreamsInternal();
  }

  Future<void> _bindSessionStreamsInternal() async {
    final userId = _currentUserId;
    if (userId == null) return;
    final firstLoad = _sessions.isEmpty && _availableSessions.isEmpty;

    await _sessionsSub?.cancel();
    await _availableSub?.cancel();
    _sessionsSub = null;
    _availableSub = null;

    _setLoadingPhase(
      firstLoad: firstLoad,
      loading: true,
    );

    try {
      await FirebaseChatAuthService.instance.startIfNeeded(expectedUserId: userId);
    } catch (e) {
      if (_currentUserId != userId) return;
      _setLoadingPhase(
        firstLoad: firstLoad,
        loading: false,
      );
      setError(ErrorHandler.message(e));
      return;
    }

    if (_currentUserId != userId) return;

    _sessionsSub = _readRepo.watchMySessions(userId: userId).listen(
      (cards) {
        _sessions = cards.map(_sessionFromCard).toList(growable: false);
        _lastSessionsFetchedAt = DateTime.now();
        _setLoadingPhase(
          firstLoad: firstLoad,
          loading: false,
        );
        notifyListeners();
      },
      onError: (e) {
        _setLoadingPhase(
          firstLoad: firstLoad,
          loading: false,
        );
        setError(ErrorHandler.message(e));
        _loadHttpFallbackForSessionLists();
      },
    );

    _availableSub = _readRepo.watchAvailableSessions(userId: userId).listen(
      (cards) {
        _availableSessions = cards.map(_sessionFromCard).toList(growable: false);
        _lastAvailableFetchedAt = DateTime.now();
        _setLoadingPhase(
          firstLoad: firstLoad,
          loading: false,
        );
        notifyListeners();
      },
      onError: (e) {
        _setLoadingPhase(
          firstLoad: firstLoad,
          loading: false,
        );
        setError(ErrorHandler.message(e));
        _loadHttpFallbackForSessionLists();
      },
    );
  }

  Future<void> _loadHttpFallbackForSessionLists() async {
    if (_isFallbackSyncInProgress) return;
    _isFallbackSyncInProgress = true;
    try {
      final sessions = await _repo.getSessions();
      final available = await _repo.getAvailableSessions();
      _sessions = sessions;
      _availableSessions = available;
      _lastSessionsFetchedAt = DateTime.now();
      _lastAvailableFetchedAt = DateTime.now();
      notifyListeners();
    } catch (_) {
      // Ошибки fallback оставляем в текущем error-состоянии провайдера
    } finally {
      _isFallbackSyncInProgress = false;
    }
  }

  Session _sessionFromCard(SessionCardProjection card) {
    return Session(
      id: card.sessionId,
      name: card.title,
      description: card.description.isEmpty ? null : card.description,
      masterId: card.masterId,
      masterName: card.masterName,
      masterAvatarUrl: card.masterAvatarUrl,
      masterFirebaseUid: card.masterFirebaseUid,
      inviteCode: card.code,
      allowJoinByCode: card.allowJoinByCode,
      isActive: card.isActive,
      createdAt: card.updatedAt ?? DateTime.now(),
      participantsCount: card.participantsCount,
      playerCount: card.playerCount,
      inviteStatus: card.inviteStatus,
      maxPlayers: card.maxPlayers,
    );
  }

  @override
  void dispose() {
    _sessionsSub?.cancel();
    _availableSub?.cancel();
    super.dispose();
  }
}
