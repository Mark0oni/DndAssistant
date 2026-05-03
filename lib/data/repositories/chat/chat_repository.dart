import '../../../domain/models/chat/conversation_ref.dart';
import '../../../domain/models/chat/chat_message.dart';
import '../../../domain/models/chat/conversation_settings.dart';

/// Абстрактный репозиторий для работы с чатом
abstract class ChatRepository {
  /// Стрим для получения последних сообщений в чате
  Stream<List<ChatMessage>> watchLatestMessages({
    required ConversationRef conversation,
    int limit = 100,
  });

  /// Метод для получения более старых сообщений в чате
  Future<List<ChatMessage>> fetchOlderMessages({
    required ConversationRef conversation,
    required DateTime before,
    int limit = 50,
  });

  /// Метод для обеспечения существования чата
  Future<void> ensureConversationExists({
    required ConversationRef conversation,
    required List<int> memberUserIds,
    ConversationSettings? settings,
  });

  /// Стрим для получения настроек чата
  Stream<ConversationSettings> watchConversationSettings({
    required String conversationId,
  });

  /// Метод для обновления настроек чата
  Future<void> updateConversationSettings({
    required String conversationId,
    required ConversationSettings settings,
  });

  /// Метод для отправки текстового сообщения
  Future<ChatMessage> sendText({
    required ConversationRef conversation,
    required int senderUserId,
    required String senderName,
    String? senderAvatarUrl,
    required Map<String, dynamic> senderBadge,
    required String text,
  });

  /// Метод для отправки листа персонажа
  Future<ChatMessage> sendCharacterSheet({
    required ConversationRef conversation,
    required int senderUserId,
    required String senderName,
    String? senderAvatarUrl,
    required Map<String, dynamic> senderBadge,
    required Map<String, dynamic> characterSnapshot,
  });

  /// Метод для отправки броска кубика
  Future<ChatMessage> sendDice({
    required ConversationRef conversation,
    required int senderUserId,
    required String senderName,
    String? senderAvatarUrl,
    required Map<String, dynamic> senderBadge,
    required Map<String, dynamic> dicePayload,
  });

  /// Метод для отправки системного сообщения
  Future<ChatMessage> sendSystem({
    required ConversationRef conversation,
    required String text,
  });

  /// Стрим для наблюдения за тишиной в чате
  Stream<bool> watchMuted({
    required String userUid,
    required String conversationId,
  });

  /// Метод для установки тишины в чате
  Future<void> setMuted({
    required String userUid,
    required String conversationId,
    required bool muted,
  });

  /// Помечает входящие сообщения в беседе как прочитанные
  Future<void> markConversationRead({
    required ConversationRef conversation,
    required int readerUserId,
    required DateTime upTo,
  });

  /// Стрим количества непрочитанных сообщений в DM для конкретного собеседника
  Stream<int> watchDmUnreadCount({
    required int currentUserId,
    required int peerUserId,
    String? peerFirebaseUid,
    int limit = 200,
  });
}
