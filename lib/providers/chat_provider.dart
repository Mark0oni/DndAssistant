import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/base_provider.dart';
import '../core/constants/app_strings.dart';
import '../core/utils/error_handler.dart';
import '../data/repositories/chat/chat_repository.dart';
import '../data/repositories/chat/firestore_chat_repository.dart';
import '../domain/models/chat/chat_message.dart';
import '../domain/models/chat/chat_read_receipt.dart';
import '../domain/models/chat/conversation_ref.dart';
import '../domain/models/chat/conversation_settings.dart';
import '../services/firebase_chat_auth_service.dart';

class ChatProvider extends BaseProvider {
  final ChatRepository _repo;

  bool _disposed = false;

  final ConversationRef conversation;
  final List<int> memberUserIds;
  final int currentUserId;
  final String currentUsername;
  final String? currentAvatarUrl;

  final Map<String, dynamic> currentSenderBadge;

  /// На вкладке чата игрового стола — `false`: UI без mute и без подписки/записи prefs в Firestore
  final bool enableMuteControls;

  List<ChatMessage> _messages = const [];
  List<ChatMessage> get messages => _messages;

  bool _muted = false;
  bool get muted => _muted;
  bool _isMuteUpdating = false;
  bool get isMuteUpdating => _isMuteUpdating;

  ConversationSettings _settings = const ConversationSettings();
  ConversationSettings get settings => _settings;

  StreamSubscription<List<ChatMessage>>? _sub;
  StreamSubscription<bool>? _muteSub;
  StreamSubscription<ConversationSettings>? _settingsSub;
  Timer? _markReadDebounce;
  DateTime? _lastMarkedReadUpTo;
  Map<String, String>? _authDebugSnapshot;
  Map<String, String>? get authDebugSnapshot => _authDebugSnapshot;
  bool _isReauthInProgress = false;
  bool get isReauthInProgress => _isReauthInProgress;
  bool _autoRecoverUsed = false;

  @override
  void notifyListeners() {
    if (_disposed) return;
    super.notifyListeners();
  }

  ChatProvider({
    required this.conversation,
    required this.memberUserIds,
    required this.currentUserId,
    required this.currentUsername,
    this.currentAvatarUrl,
    required this.currentSenderBadge,
    ChatRepository? repo,
    this.enableMuteControls = true,
  }) : _repo = repo ?? FirestoreChatRepository();

  String get _currentUid {
    try {
      return FirebaseAuth.instance.currentUser?.uid ??
          FirestoreChatRepository.uidForUserId(currentUserId);
    } catch (_) {
      // В тестовой среде Firebase может быть не инициализирован:
      // корректно откатываемся к детерминированному uid
      return FirestoreChatRepository.uidForUserId(currentUserId);
    }
  }

  Future<void> init() async {
    final ready = await executeWithLoading<bool>(() async {
      // Гарантируем Firebase auth перед подписками на Firestore,
      // иначе первая подписка может упасть с permission-denied
      await refreshAuthDebugSnapshot();
      try {
        await FirebaseChatAuthService.instance
            .startIfNeeded(expectedUserId: currentUserId);
      } catch (e) {
        await _markDebugFailure(stage: 'startIfNeeded', error: e);
        rethrow;
      }
      try {
        await _repo.ensureConversationExists(
          conversation: conversation,
          memberUserIds: memberUserIds,
          settings: conversation.type == ConversationType.campaign
              ? const ConversationSettings(showRoleLevelInMessages: true)
              : const ConversationSettings(showRoleLevelInMessages: false),
        );
      } catch (e) {
        await _markDebugFailure(stage: 'ensureConversationExists', error: e);
        // В переходных и устаревших сценариях авто-починка беседы self-heal update может быть
        // запрещена правилами, но читать уже существующую беседу по-прежнему можно
        // Не блокируем открытие чата из-за ошибки ensureConversationExists
      }
      return true;
    });
    if (ready != true) {
      await refreshAuthDebugSnapshot();
      return;
    }

    _sub?.cancel();
    _sub = _repo
        .watchLatestMessages(conversation: conversation, limit: 150)
        .listen((items) {
      final changed = !_sameMessageIds(_messages, items);
      _messages = items;
      _scheduleMarkRead();
      if (changed) {
        notifyListeners();
      }
    }, onError: (e) {
      _handleStreamPermissionError(source: 'watchLatestMessages', error: e);
      setError(ErrorHandler.message(e));
    });

    _muteSub?.cancel();
    _muteSub = null;
    if (enableMuteControls) {
      _muteSub = _repo
          .watchMuted(userUid: _currentUid, conversationId: conversation.id)
          .listen((v) {
        if (_muted != v) {
          _muted = v;
          notifyListeners();
        }
      }, onError: (e) {
        // mute prefs не критичны для основного чата: не показываем ошибку пользователю
        // и не запускаем цикл повторного входа и восстановления
      });
    }

    _settingsSub?.cancel();
    _settingsSub =
        _repo.watchConversationSettings(conversationId: conversation.id).listen(
      (s) {
        if (_settings != s) {
          _settings = s;
          notifyListeners();
        }
      },
      onError: (e) {
        _handleStreamPermissionError(
            source: 'watchConversationSettings', error: e);
      },
    );

    await refreshAuthDebugSnapshot();
  }

  Future<void> refreshAuthDebugSnapshot() async {
    try {
      final authUser = FirebaseAuth.instance.currentUser;
      if (authUser == null) {
        _authDebugSnapshot = {
          'firebaseUid': '<none>',
          'tokenUserId': '<none>',
          'expectedUserId': '$currentUserId',
          'conversationId': conversation.id,
          'memberUserIds': memberUserIds.join(','),
        };
        notifyListeners();
        return;
      }
      final token = await authUser.getIdTokenResult(true);
      final claim = token.claims?['userId'];
      final tokenUserId = claim is num
          ? claim.toInt().toString()
          : (claim is String ? claim : '<missing>');
      _authDebugSnapshot = {
        'firebaseUid': authUser.uid,
        'tokenUserId': tokenUserId,
        'expectedUserId': '$currentUserId',
        'conversationId': conversation.id,
        'memberUserIds': memberUserIds.join(','),
      };
      notifyListeners();
    } catch (e) {
      _authDebugSnapshot = {
        'firebaseUid': '<error>',
        'tokenUserId': '<error>',
        'expectedUserId': '$currentUserId',
        'conversationId': conversation.id,
        'memberUserIds': memberUserIds.join(','),
        'debugError': e.toString(),
      };
      notifyListeners();
    }
  }

  Future<void> forceReauth() async {
    await _recoverAfterPermissionDenied(source: 'manualForceReauth');
  }

  Future<void> toggleMuted() async {
    if (!enableMuteControls) return;
    if (_isMuteUpdating) return;
    final next = !_muted;
    _muted = next;
    _isMuteUpdating = true;
    notifyListeners();
    try {
      await _repo.setMuted(
        userUid: _currentUid,
        conversationId: conversation.id,
        muted: next,
      );
      clearError();
    } catch (e) {
      _muted = !next;
      setError(ErrorHandler.message(e));
    } finally {
      _isMuteUpdating = false;
      notifyListeners();
    }
  }

  Future<void> sendText(String text) async {
    if (_isReauthInProgress || isLoading) return;
    clearError();
    final clean = text.trim();
    if (clean.isEmpty) return;

    final tempId = 'local_${DateTime.now().microsecondsSinceEpoch}';
    final optimistic = ChatMessage(
      id: tempId,
      conversationId: conversation.id,
      senderUid: _currentUid,
      senderUserId: currentUserId,
      senderName: currentUsername,
      senderAvatarUrl: currentAvatarUrl,
      kind: ChatMessageKind.text,
      payload: {'text': clean},
      createdAt: DateTime.now(),
      readByUserIds: [currentUserId],
      localStatus: ChatLocalStatus.sending,
    );

    _messages = [..._messages, optimistic];
    notifyListeners();

    try {
      await _repo.sendText(
        conversation: conversation,
        senderUserId: currentUserId,
        senderName: currentUsername,
        senderAvatarUrl: currentAvatarUrl,
        senderBadge: currentSenderBadge,
        text: clean,
      );
    } catch (e) {
      _messages = _messages
          .map((m) => m.id == tempId
              ? m.copyWith(localStatus: ChatLocalStatus.failed)
              : m)
          .toList();
      notifyListeners();
      setError(ErrorHandler.message(e));
    }
  }

  Future<void> sendCharacterSheet(
      Map<String, dynamic> characterSnapshot) async {
    if (_isReauthInProgress || isLoading) return;
    clearError();
    final tempId = 'local_${DateTime.now().microsecondsSinceEpoch}';
    final optimistic = ChatMessage(
      id: tempId,
      conversationId: conversation.id,
      senderUid: _currentUid,
      senderUserId: currentUserId,
      senderName: currentUsername,
      senderAvatarUrl: currentAvatarUrl,
      kind: ChatMessageKind.characterSheet,
      payload: {'character': characterSnapshot},
      createdAt: DateTime.now(),
      readByUserIds: [currentUserId],
      localStatus: ChatLocalStatus.sending,
    );

    _messages = [..._messages, optimistic];
    notifyListeners();

    try {
      await _repo.sendCharacterSheet(
        conversation: conversation,
        senderUserId: currentUserId,
        senderName: currentUsername,
        senderAvatarUrl: currentAvatarUrl,
        senderBadge: currentSenderBadge,
        characterSnapshot: characterSnapshot,
      );
    } catch (e) {
      _messages = _messages
          .map((m) => m.id == tempId
              ? m.copyWith(localStatus: ChatLocalStatus.failed)
              : m)
          .toList();
      notifyListeners();
      setError(ErrorHandler.message(e));
    }
  }

  Future<void> sendDiceRoll({
    required String label,
    required int total,
    required List<int> rolls,
    required int modifier,
  }) async {
    if (_isReauthInProgress || isLoading) return;
    clearError();
    final tempId = 'local_${DateTime.now().microsecondsSinceEpoch}';
    final optimistic = ChatMessage(
      id: tempId,
      conversationId: conversation.id,
      senderUid: _currentUid,
      senderUserId: currentUserId,
      senderName: currentUsername,
      senderAvatarUrl: currentAvatarUrl,
      kind: ChatMessageKind.dice,
      payload: {
        'dice': {
          'label': label,
          'total': total,
          'rolls': rolls,
          'modifier': modifier,
        }
      },
      createdAt: DateTime.now(),
      readByUserIds: [currentUserId],
      localStatus: ChatLocalStatus.sending,
    );

    _messages = [..._messages, optimistic];
    notifyListeners();

    try {
      await _repo.sendDice(
        conversation: conversation,
        senderUserId: currentUserId,
        senderName: currentUsername,
        senderAvatarUrl: currentAvatarUrl,
        senderBadge: currentSenderBadge,
        dicePayload: {
          'label': label,
          'total': total,
          'rolls': rolls,
          'modifier': modifier,
        },
      );
    } catch (e) {
      _messages = _messages
          .map((m) => m.id == tempId
              ? m.copyWith(localStatus: ChatLocalStatus.failed)
              : m)
          .toList();
      notifyListeners();
      setError(ErrorHandler.message(e));
    }
  }

  Future<void> sendSystemMessage(String text) async {
    if (_isReauthInProgress || isLoading) return;
    clearError();
    final clean = text.trim();
    if (clean.isEmpty) return;
    try {
      await _repo.sendSystem(conversation: conversation, text: clean);
    } catch (e) {
      setError(ErrorHandler.message(e));
    }
  }

  Future<void> retryFailed(ChatMessage message) async {
    if (message.localStatus != ChatLocalStatus.failed) return;

    _messages = _messages.where((m) => m.id != message.id).toList();
    notifyListeners();

    switch (message.kind) {
      case ChatMessageKind.text:
        await sendText((message.payload['text'] ?? '').toString());
        return;
      case ChatMessageKind.characterSheet:
        final raw = message.payload['character'];
        final character =
            raw is Map ? raw.cast<String, dynamic>() : <String, dynamic>{};
        await sendCharacterSheet(character);
        return;
      case ChatMessageKind.dice:
        final raw = message.payload['dice'];
        final dice =
            raw is Map ? raw.cast<String, dynamic>() : <String, dynamic>{};
        final label =
            (dice['label'] ?? AppStrings.chatRollFallbackLabel).toString();
        final total =
            (dice['total'] is num) ? (dice['total'] as num).toInt() : 0;
        final rolls = (dice['rolls'] is List)
            ? (dice['rolls'] as List)
                .map((e) => e is num ? e.toInt() : int.tryParse('$e'))
                .whereType<int>()
                .toList()
            : const <int>[];
        final modifier =
            (dice['modifier'] is num) ? (dice['modifier'] as num).toInt() : 0;
        await sendDiceRoll(
          label: label,
          total: total,
          rolls: rolls,
          modifier: modifier,
        );
        return;
      case ChatMessageKind.system:
        return;
    }
  }

  void _scheduleMarkRead() {
    _markReadDebounce?.cancel();
    _markReadDebounce = Timer(const Duration(milliseconds: 300), () async {
      if (_messages.isEmpty) return;
      final upTo = _messages.last.createdAt;
      final hasUnreadIncoming = _messages.any(
        (m) =>
            m.senderUserId != currentUserId &&
            !m.readByUserIds.contains(currentUserId),
      );
      if (!hasUnreadIncoming) return;
      if (_lastMarkedReadUpTo != null && !upTo.isAfter(_lastMarkedReadUpTo!)) {
        return;
      }
      if (_isReauthInProgress || isLoading) return;
      try {
        await _repo.markConversationRead(
          conversation: conversation,
          readerUserId: currentUserId,
          upTo: upTo,
        );
        _lastMarkedReadUpTo = upTo;
      } catch (e) {
        // Отметка прочтения может не записаться на старых сообщениях или правилах, но это
        // не должно мешать чату и не должно показываться как ошибка отправки
      }
    });
  }

  void _handleStreamPermissionError({
    required String source,
    required Object error,
  }) {
    if (!_isPermissionDenied(error) ||
        _isReauthInProgress ||
        _autoRecoverUsed) {
      return;
    }
    _autoRecoverUsed = true;
    unawaited(_recoverAfterPermissionDenied(source: source));
  }

  bool _isPermissionDenied(Object error) =>
      ErrorHandler.message(error).toLowerCase().contains('permission-denied');

  Future<void> _recoverAfterPermissionDenied({required String source}) async {
    if (_isReauthInProgress) return;
    _isReauthInProgress = true;
    notifyListeners();
    try {
      await _markDebugFailure(
        stage: 'recover:$source',
        error: Exception('permission-denied'),
      );
      await FirebaseChatAuthService.instance.stop();
      await FirebaseChatAuthService.instance
          .startIfNeeded(expectedUserId: currentUserId);
      await _repo.ensureConversationExists(
        conversation: conversation,
        memberUserIds: memberUserIds,
        settings: conversation.type == ConversationType.campaign
            ? const ConversationSettings(showRoleLevelInMessages: true)
            : const ConversationSettings(showRoleLevelInMessages: false),
      );
      await init();
    } catch (e) {
      await _markDebugFailure(stage: 'recoverFailed:$source', error: e);
      setError(ErrorHandler.message(e));
    } finally {
      _isReauthInProgress = false;
      notifyListeners();
    }
  }

  Future<void> _markDebugFailure({
    required String stage,
    required Object error,
  }) async {
    await refreshAuthDebugSnapshot();
    final current = Map<String, String>.from(_authDebugSnapshot ?? const {});
    current['failedStage'] = stage;
    current['failure'] = ErrorHandler.message(error);
    current['failureRaw'] = error.toString();
    _authDebugSnapshot = current;
    notifyListeners();
  }

  ChatReadReceipt receiptForMessage(ChatMessage message) {
    final readers =
        message.readByUserIds.where((id) => id != currentUserId).toSet();
    final readByCount = readers.length;
    final status = readByCount > 0
        ? ChatReadReceiptStatus.read
        : ChatReadReceiptStatus.sent;
    return ChatReadReceipt(status: status, readByCount: readByCount);
  }

  @override
  void dispose() {
    _disposed = true;
    _sub?.cancel();
    _muteSub?.cancel();
    _settingsSub?.cancel();
    _markReadDebounce?.cancel();
    super.dispose();
  }

  bool _sameMessageIds(List<ChatMessage> a, List<ChatMessage> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id || a[i].localStatus != b[i].localStatus) {
        return false;
      }
    }
    return true;
  }
}
