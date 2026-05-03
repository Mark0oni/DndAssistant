import 'dart:async';

import '../../../core/utils/error_handler.dart';
import '../../../data/repositories/read/firestore_lobby_repository.dart';
import '../../../domain/models/read/session_live_state.dart';
import '../../../domain/models/session/session_participant_model.dart';
import '../../../services/firebase_chat_auth_service.dart';

/// Подписки Firestore для логики лобби (вынесены из виджета экрана)
class LobbyFirestoreStreams {
  LobbyFirestoreStreams({FirestoreLobbyRepository? readRepo})
      : _readRepo = readRepo ?? FirestoreLobbyRepository();

  final FirestoreLobbyRepository _readRepo;
  StreamSubscription<SessionLiveState?>? _sessionMetaSub;
  StreamSubscription<List<SessionParticipant>>? _participantsSub;

  /// Запускает прослушивание метаданных и участников сессии
  Future<void> start({
    required int sessionId,
    required int? expectedUserId,
    required void Function(SessionLiveState? meta) onMeta,
    required void Function(Object e) onMetaError,
    required void Function(List<SessionParticipant> items) onParticipants,
    required void Function(Object e) onParticipantsError,
  }) async {
    await cancel();
    try {
      await FirebaseChatAuthService.instance
          .startIfNeeded(expectedUserId: expectedUserId);
    } catch (e) {
      onMetaError(e);
      return;
    }

    _sessionMetaSub =
        _readRepo.watchSessionMeta(sessionId: sessionId).listen(onMeta,
            onError: onMetaError);
    _participantsSub = _readRepo
        .watchParticipants(sessionId: sessionId)
        .listen(onParticipants, onError: onParticipantsError);
  }

  /// Отменяет подписки (вызывать из dispose экрана)
  Future<void> cancel() async {
    await _sessionMetaSub?.cancel();
    await _participantsSub?.cancel();
    _sessionMetaSub = null;
    _participantsSub = null;
  }

  /// Сообщение об ошибке для UI (единый формат)
  static String formatError(Object e) => ErrorHandler.message(e);
}
