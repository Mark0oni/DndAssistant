import 'dart:async';

import '../core/base_provider.dart';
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

  final ConversationRef conversation;
  final List<int> memberUserIds;
  final int currentUserId;
  final String currentUsername;
  final String? currentAvatarUrl;

  final Map<String, dynamic> currentSenderBadge;

  List<ChatMessage> _messages = const [];
  List<ChatMessage> get messages => _messages;

  bool _muted = false;
  bool get muted => _muted;

  ConversationSettings _settings = const ConversationSettings();
  ConversationSettings get settings => _settings;

  StreamSubscription<List<ChatMessage>>? _sub;
  StreamSubscription<bool>? _muteSub;
  StreamSubscription<ConversationSettings>? _settingsSub;
  Timer? _markReadDebounce;
  DateTime? _lastMarkedReadUpTo;

  ChatProvider({
    required this.conversation,
    required this.memberUserIds,
    required this.currentUserId,
    required this.currentUsername,
    this.currentAvatarUrl,
    required this.currentSenderBadge,
    ChatRepository? repo,
  }) : _repo = repo ?? FirestoreChatRepository();

  String get _currentUid => FirestoreChatRepository.uidForUserId(currentUserId);

  Future<void> init() async {
    final ready = await executeWithLoading<bool>(() async {
      // Гарантируем Firebase auth перед подписками на Firestore,
      // иначе первая подписка может упасть с permission-denied.
      await FirebaseChatAuthService.instance.startIfNeeded();
      await _repo.ensureConversationExists(
        conversation: conversation,
        memberUserIds: memberUserIds,
        settings: conversation.type == ConversationType.campaign
            ? const ConversationSettings(showRoleLevelInMessages: true)
            : const ConversationSettings(showRoleLevelInMessages: false),
      );
      return true;
    });
    if (ready != true) return;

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
      setError(ErrorHandler.message(e));
    });

    _muteSub?.cancel();
    _muteSub = _repo
        .watchMuted(userUid: _currentUid, conversationId: conversation.id)
        .listen((v) {
      if (_muted != v) {
        _muted = v;
        notifyListeners();
      }
    }, onError: (_) {});

    _settingsSub?.cancel();
    _settingsSub =
        _repo.watchConversationSettings(conversationId: conversation.id).listen(
      (s) {
        if (_settings != s) {
          _settings = s;
          notifyListeners();
        }
      },
      onError: (_) {},
    );
  }

  Future<void> toggleMuted() async {
    final next = !_muted;
    _muted = next;
    notifyListeners();
    try {
      await _repo.setMuted(
        userUid: _currentUid,
        conversationId: conversation.id,
        muted: next,
      );
    } catch (e) {
      _muted = !next;
      notifyListeners();
      setError(ErrorHandler.message(e));
    }
  }

  Future<void> sendText(String text) async {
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

  Future<void> sendCharacterSheet(Map<String, dynamic> characterSnapshot) async {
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
      if (_lastMarkedReadUpTo != null &&
          !upTo.isAfter(_lastMarkedReadUpTo!)) {
        return;
      }
      try {
        await _repo.markConversationRead(
          conversation: conversation,
          readerUserId: currentUserId,
          upTo: upTo,
        );
        _lastMarkedReadUpTo = upTo;
      } catch (_) {}
    });
  }

  ChatReadReceipt receiptForMessage(ChatMessage message) {
    final readers =
        message.readByUserIds.where((id) => id != currentUserId).toSet();
    final readByCount = readers.length;
    final status =
        readByCount > 0 ? ChatReadReceiptStatus.read : ChatReadReceiptStatus.sent;
    return ChatReadReceipt(status: status, readByCount: readByCount);
  }

  @override
  void dispose() {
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

