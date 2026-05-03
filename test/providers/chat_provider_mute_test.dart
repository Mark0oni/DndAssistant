import 'dart:async';

import 'package:dnd_assistant/data/repositories/chat/chat_repository.dart';
import 'package:dnd_assistant/domain/models/chat/chat_message.dart';
import 'package:dnd_assistant/domain/models/chat/conversation_ref.dart';
import 'package:dnd_assistant/domain/models/chat/conversation_settings.dart';
import 'package:dnd_assistant/providers/chat_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ChatProvider mute', () {
    test('переключает mute и пишет значение в репозиторий', () async {
      final repo = _FakeChatRepository();
      final provider = ChatProvider(
        repo: repo,
        conversation:
            const ConversationRef(id: 'dm_1_2', type: ConversationType.dm),
        memberUserIds: const [1, 2],
        currentUserId: 1,
        currentUsername: 'Hero',
        currentSenderBadge: const {},
      );

      expect(provider.muted, isFalse);
      await provider.toggleMuted();
      expect(provider.muted, isTrue);
      expect(repo.lastMutedValue, isTrue);

      await provider.toggleMuted();
      expect(provider.muted, isFalse);
      expect(repo.lastMutedValue, isFalse);
    });

    test('откатывает состояние при ошибке setMuted', () async {
      final repo = _FakeChatRepository()..shouldFailSetMuted = true;
      final provider = ChatProvider(
        repo: repo,
        conversation:
            const ConversationRef(id: 'dm_3_4', type: ConversationType.dm),
        memberUserIds: const [3, 4],
        currentUserId: 3,
        currentUsername: 'Mage',
        currentSenderBadge: const {},
      );

      expect(provider.muted, isFalse);
      await provider.toggleMuted();
      expect(provider.muted, isFalse);
      expect(provider.error, isNotEmpty);
    });

    test('enableMuteControls: false — toggleMuted не трогает репозиторий', () async {
      final repo = _FakeChatRepository();
      final provider = ChatProvider(
        repo: repo,
        enableMuteControls: false,
        conversation:
            const ConversationRef(id: 'dm_1_2', type: ConversationType.dm),
        memberUserIds: const [1, 2],
        currentUserId: 1,
        currentUsername: 'Hero',
        currentSenderBadge: const {},
      );

      await provider.toggleMuted();
      expect(provider.muted, isFalse);
      expect(repo.lastMutedValue, isNull);
    });
  });
}

class _FakeChatRepository implements ChatRepository {
  bool shouldFailSetMuted = false;
  bool? lastMutedValue;

  @override
  Future<void> setMuted({
    required String userUid,
    required String conversationId,
    required bool muted,
  }) async {
    if (shouldFailSetMuted) {
      throw Exception('mute write failed');
    }
    lastMutedValue = muted;
  }

  @override
  Stream<List<ChatMessage>> watchLatestMessages({
    required ConversationRef conversation,
    int limit = 100,
  }) =>
      const Stream.empty();

  @override
  Future<List<ChatMessage>> fetchOlderMessages({
    required ConversationRef conversation,
    required DateTime before,
    int limit = 50,
  }) async =>
      const [];

  @override
  Future<void> ensureConversationExists({
    required ConversationRef conversation,
    required List<int> memberUserIds,
    ConversationSettings? settings,
  }) async {}

  @override
  Stream<ConversationSettings> watchConversationSettings({
    required String conversationId,
  }) =>
      const Stream.empty();

  @override
  Future<void> updateConversationSettings({
    required String conversationId,
    required ConversationSettings settings,
  }) async {}

  @override
  Future<ChatMessage> sendText({
    required ConversationRef conversation,
    required int senderUserId,
    required String senderName,
    String? senderAvatarUrl,
    required Map<String, dynamic> senderBadge,
    required String text,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<ChatMessage> sendCharacterSheet({
    required ConversationRef conversation,
    required int senderUserId,
    required String senderName,
    String? senderAvatarUrl,
    required Map<String, dynamic> senderBadge,
    required Map<String, dynamic> characterSnapshot,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<ChatMessage> sendDice({
    required ConversationRef conversation,
    required int senderUserId,
    required String senderName,
    String? senderAvatarUrl,
    required Map<String, dynamic> senderBadge,
    required Map<String, dynamic> dicePayload,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<ChatMessage> sendSystem({
    required ConversationRef conversation,
    required String text,
  }) {
    throw UnimplementedError();
  }

  @override
  Stream<bool> watchMuted({
    required String userUid,
    required String conversationId,
  }) =>
      Stream<bool>.value(false);

  @override
  Future<void> markConversationRead({
    required ConversationRef conversation,
    required int readerUserId,
    required DateTime upTo,
  }) async {}

  @override
  Stream<int> watchDmUnreadCount({
    required int currentUserId,
    required int peerUserId,
    String? peerFirebaseUid,
    int limit = 200,
  }) =>
      const Stream.empty();
}
