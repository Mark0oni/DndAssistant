import '../../domain/models/session/session_invite_model.dart';
import '../../domain/models/session/session_model.dart';
import '../../domain/models/session/session_participant_model.dart';
import '../../domain/models/session/session_message_model.dart';
import '../../domain/models/session/session_journal_model.dart';
import '../api/api_service.dart';

class SessionRepository {
  Future<List<Session>> getSessions() async {
    final list = await ApiService.getSessions();
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => Session.fromMap(e))
        .toList();
  }

  Future<List<Session>> getAvailableSessions() async {
    final list = await ApiService.getAvailableSessions();
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => Session.fromMap(e))
        .toList();
  }

  Future<List<SessionInvite>> getSessionInvites() async {
    final list = await ApiService.getSessionInvites();
    return list
        .whereType<Map<String, dynamic>>()
        .map(SessionInvite.fromMap)
        .where((e) => e.sessionId > 0)
        .toList();
  }

  Future<Session> createSession({
    required String name,
    String? description,
    required bool allowJoinByCode,
  }) async {
    final data = await ApiService.createSession({
      'name': name,
      if (description != null && description.isNotEmpty)
        'description': description,
      'allowJoinByCode': allowJoinByCode,
    });
    return Session.fromMap(data);
  }

  Future<Session> updateSession({
    required int id,
    String? name,
    String? description,
    bool? allowJoinByCode,
  }) async {
    final data = await ApiService.updateSession(id, {
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (allowJoinByCode != null) 'allowJoinByCode': allowJoinByCode,
    });
    return Session.fromMap(data);
  }

  Future<void> deleteSession(int id) async {
    await ApiService.deleteSession(id);
  }

  Future<void> inviteFriend({
    required int sessionId,
    required int friendId,
  }) async {
    await ApiService.inviteFriend(sessionId, friendId);
  }

  Future<void> joinSession(String inviteCode) async {
    await ApiService.joinSession(inviteCode);
  }

  Future<void> joinSessionById(int sessionId) async {
    await ApiService.joinSessionById(sessionId);
  }

  Future<void> leaveSession(int sessionId) async {
    await ApiService.leaveSession(sessionId);
  }

  Future<void> removeParticipant({
    required int sessionId,
    required int participantId,
  }) async {
    await ApiService.removeParticipant(
      sessionId: sessionId,
      participantId: participantId,
    );
  }

  Future<List<SessionParticipant>> getSessionParticipants(int sessionId) async {
    final list = await ApiService.getSessionParticipants(sessionId);
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => SessionParticipant.fromMap(e))
        .toList();
  }

  Future<SessionParticipant?> getCurrentTurn(int sessionId) async {
    final data = await ApiService.getCurrentTurn(sessionId);
    if (data == null) return null;
    return SessionParticipant.fromMap(data);
  }

  Future<int> getCurrentRound(int sessionId) async {
    final data = await ApiService.getCurrentRound(sessionId);
    return data['round'] as int? ?? 1;
  }

  Future<void> addParticipant({
    required int sessionId,
    required String role,
    required String name,
    required int hp,
    required int ac,
    required int initiative,
  }) async {
    await ApiService.addParticipant(
      sessionId: sessionId,
      role: role,
      name: name,
      hp: hp,
      ac: ac,
      initiative: initiative,
    );
  }

  Future<void> takeTurn({
    required int sessionId,
    required int participantId,
    required String action,
  }) async {
    await ApiService.takeTurn(
      sessionId: sessionId,
      participantId: participantId,
      action: action,
    );
  }

  Future<void> nextTurn(int sessionId) async {
    await ApiService.nextTurn(sessionId);
  }

  Future<void> updateParticipantHp({
    required int sessionId,
    required int participantId,
    required int newHp,
  }) async {
    await ApiService.updateParticipantHp(
      sessionId: sessionId,
      participantId: participantId,
      newHp: newHp,
    );
  }

  Future<int> syncCharacter(Map<String, dynamic> characterData) async {
    return await ApiService.syncCharacter(characterData);
  }

  Future<Map<String, dynamic>> getCharacter(int characterId) async {
    return await ApiService.getCharacter(characterId);
  }

  Future<void> selectCharacter({
    required int sessionId,
    required int participantId,
    required int characterId,
  }) async {
    await ApiService.selectCharacter(
      sessionId: sessionId,
      participantId: participantId,
      characterId: characterId,
    );
  }

  Future<void> deselectCharacter({
    required int sessionId,
    required int participantId,
  }) async {
    await ApiService.deselectCharacter(
      sessionId: sessionId,
      participantId: participantId,
    );
  }

  // === ЧАТ ===
  Future<List<SessionMessage>> getSessionMessages(int sessionId) async {
    final list = await ApiService.getSessionMessages(sessionId);
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => SessionMessage.fromMap(e))
        .toList();
  }

  Future<SessionMessage> sendMessage({
    required int sessionId,
    required String message,
  }) async {
    final data = await ApiService.sendMessage(
      sessionId: sessionId,
      message: message,
    );
    return SessionMessage.fromMap(data);
  }

  Future<SessionMessage> sendDiceRoll({
    required int sessionId,
    required int diceValue,
    required String diceType,
    int? modifier,
  }) async {
    final data = await ApiService.sendDiceRoll(
      sessionId: sessionId,
      diceValue: diceValue,
      diceType: diceType,
      modifier: modifier,
    );
    return SessionMessage.fromMap(data);
  }

  // === ГОТОВНОСТЬ ===
  Future<void> setParticipantReady({
    required int sessionId,
    required bool isReady,
  }) async {
    await ApiService.setParticipantReady(
      sessionId: sessionId,
      isReady: isReady,
    );
  }

  // === НАЧАЛО ИГРЫ ===
  Future<void> startGame(int sessionId) async {
    await ApiService.startGame(sessionId);
  }

  Future<void> endCombat(int sessionId) async {
    await ApiService.endCombat(sessionId);
  }

  // === ЖУРНАЛ ===
  Future<List<SessionJournal>> getSessionJournal(int sessionId) async {
    final list = await ApiService.getSessionJournal(sessionId);
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => SessionJournal.fromMap(e))
        .toList();
  }

  Future<SessionJournal> createJournalEntry({
    required int sessionId,
    required String title,
    required String description,
    String? loot,
  }) async {
    final data = await ApiService.createJournalEntry(
      sessionId: sessionId,
      title: title,
      description: description,
      loot: loot,
    );
    return SessionJournal.fromMap(data);
  }
}
