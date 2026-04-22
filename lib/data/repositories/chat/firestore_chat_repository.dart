import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../domain/models/chat/chat_message.dart';
import '../../../domain/models/chat/conversation_ref.dart';
import '../../../domain/models/chat/conversation_settings.dart';
import 'chat_repository.dart';

/// Репозиторий для работы с чатом через Firestore.
class FirestoreChatRepository implements ChatRepository {
  final FirebaseFirestore _db;

  FirestoreChatRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  static String uidForUserId(int userId) => 'u_$userId';

  DocumentReference<Map<String, dynamic>> _conversationDoc(String id) =>
      _db.collection('conversations').doc(id);

  CollectionReference<Map<String, dynamic>> _messagesCol(
          String conversationId) =>
      _conversationDoc(conversationId).collection('messages');

  /// Стрим для получения настроек чата.
  @override
  Stream<ConversationSettings> watchConversationSettings({
    required String conversationId,
  }) {
    return _conversationDoc(conversationId).snapshots().map((doc) {
      final data = doc.data();
      final raw = data?['settings'];
      final settings =
          (raw is Map) ? raw.cast<String, dynamic>() : <String, dynamic>{};
      return ConversationSettings.fromMap(settings);
    });
  }

  /// Метод для обновления настроек чата.
  @override
  Future<void> updateConversationSettings({
    required String conversationId,
    required ConversationSettings settings,
  }) async {
    await _conversationDoc(conversationId).set(
      {'settings': settings.toMap(), 'updatedAt': FieldValue.serverTimestamp()},
      SetOptions(merge: true),
    );
  }

  /// Стрим для получения последних сообщений в чате.
  @override
  Stream<List<ChatMessage>> watchLatestMessages({
    required ConversationRef conversation,
    int limit = 100,
  }) {
    return _messagesCol(conversation.id)
        .orderBy('createdAt', descending: false)
        .limitToLast(limit)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => ChatMessage.fromDoc(
                  conversationId: conversation.id,
                  doc: d,
                ))
            .toList());
  }

  /// Метод для получения более старых сообщений в чате.
  @override
  Future<List<ChatMessage>> fetchOlderMessages({
    required ConversationRef conversation,
    required DateTime before,
    int limit = 50,
  }) async {
    final snap = await _messagesCol(conversation.id)
        .orderBy('createdAt', descending: true)
        .where('createdAt', isLessThan: Timestamp.fromDate(before))
        .limit(limit)
        .get();

    final items = snap.docs
        .map(
            (d) => ChatMessage.fromDoc(conversationId: conversation.id, doc: d))
        .toList();
    return items.reversed.toList();
  }

  /// Метод для обеспечения существования чата.
  @override
  Future<void> ensureConversationExists({
    required ConversationRef conversation,
    required List<int> memberUserIds,
    ConversationSettings? settings,
  }) async {
    final ref = _conversationDoc(conversation.id);
    final doc = await ref.get();
    final memberUids = memberUserIds.map(uidForUserId).toList();
    final now = FieldValue.serverTimestamp();

    if (!doc.exists) {
      await ref.set({
        'type': conversation.type.wire,
        'memberUserIds': memberUserIds,
        'memberUids': memberUids,
        if (conversation.sessionId != null)
          'campaignSessionId': conversation.sessionId,
        'settings': (settings ?? const ConversationSettings()).toMap(),
        'createdAt': now,
        'updatedAt': now,
        'lastMessagePreview': null,
      });
      return;
    }

    // Актуализируем состав участников (приглашения в кампанию, повторный вход).
    await ref.set({
      'type': conversation.type.wire,
      'memberUserIds': FieldValue.arrayUnion(memberUserIds),
      'memberUids': FieldValue.arrayUnion(memberUids),
      if (conversation.sessionId != null)
        'campaignSessionId': conversation.sessionId,
      if (settings != null) 'settings': settings.toMap(),
      'updatedAt': now,
    }, SetOptions(merge: true));
  }

  /// Метод для отправки текстового сообщения.
  @override
  Future<ChatMessage> sendText({
    required ConversationRef conversation,
    required int senderUserId,
    required String senderName,
    String? senderAvatarUrl,
    required Map<String, dynamic> senderBadge,
    required String text,
  }) async {
    final payload = {'text': text};
    final docRef = await _messagesCol(conversation.id).add({
      'senderUid': uidForUserId(senderUserId),
      'senderUserId': senderUserId,
      'senderName': senderName,
      if (senderAvatarUrl != null) 'senderAvatarUrl': senderAvatarUrl,
      'senderBadge': senderBadge,
      'kind': ChatMessageKind.text.wire,
      'payload': payload,
      'createdAt': FieldValue.serverTimestamp(),
      'readByUserIds': [senderUserId],
    });

    // Обновляем превью беседы в документе.
    await _conversationDoc(conversation.id).set({
      'updatedAt': FieldValue.serverTimestamp(),
      'lastMessagePreview': {
        'kind': ChatMessageKind.text.wire,
        'text': text,
        'senderName': senderName,
      },
    }, SetOptions(merge: true));

    final snap = await docRef.get();
    return ChatMessage.fromDoc(conversationId: conversation.id, doc: snap);
  }

  /// Метод для отправки листа персонажа.
  @override
  Future<ChatMessage> sendCharacterSheet({
    required ConversationRef conversation,
    required int senderUserId,
    required String senderName,
    String? senderAvatarUrl,
    required Map<String, dynamic> senderBadge,
    required Map<String, dynamic> characterSnapshot,
  }) async {
    final payload = {'character': characterSnapshot};
    final docRef = await _messagesCol(conversation.id).add({
      'senderUid': uidForUserId(senderUserId),
      'senderUserId': senderUserId,
      'senderName': senderName,
      if (senderAvatarUrl != null) 'senderAvatarUrl': senderAvatarUrl,
      'senderBadge': senderBadge,
      'kind': ChatMessageKind.characterSheet.wire,
      'payload': payload,
      'createdAt': FieldValue.serverTimestamp(),
      'readByUserIds': [senderUserId],
    });

    await _conversationDoc(conversation.id).set({
      'updatedAt': FieldValue.serverTimestamp(),
      'lastMessagePreview': {
        'kind': ChatMessageKind.characterSheet.wire,
        'text': 'Лист персонажа',
        'senderName': senderName,
      },
    }, SetOptions(merge: true));

    final snap = await docRef.get();
    return ChatMessage.fromDoc(conversationId: conversation.id, doc: snap);
  }

  /// Стрим для наблюдения за тишиной в чате.
  @override
  Stream<bool> watchMuted({
    required String userUid,
    required String conversationId,
  }) {
    return _db
        .collection('users')
        .doc(userUid)
        .collection('conversationPrefs')
        .doc(conversationId)
        .snapshots()
        .map((doc) => (doc.data()?['muted'] == true));
  }

  /// Метод для установки тишины в чате.
  @override
  Future<void> setMuted({
    required String userUid,
    required String conversationId,
    required bool muted,
  }) async {
    await _db
        .collection('users')
        .doc(userUid)
        .collection('conversationPrefs')
        .doc(conversationId)
        .set({
      'muted': muted,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> markConversationRead({
    required ConversationRef conversation,
    required int readerUserId,
    required DateTime upTo,
  }) async {
    final messagesSnap = await _messagesCol(conversation.id)
        .orderBy('createdAt', descending: true)
        .limit(200)
        .get();

    final batch = _db.batch();
    var hasWrites = false;
    for (final doc in messagesSnap.docs) {
      final data = doc.data();
      final ts = data['createdAt'];
      DateTime createdAt;
      if (ts is Timestamp) {
        createdAt = ts.toDate();
      } else {
        continue;
      }
      if (createdAt.isAfter(upTo)) continue;

      final sender = data['senderUserId'];
      final senderUserId = (sender is num) ? sender.toInt() : null;
      if (senderUserId == readerUserId) continue;
      final rawReadBy = data['readByUserIds'];
      final readByIds = (rawReadBy is List)
          ? rawReadBy
              .map((e) => e is num ? e.toInt() : int.tryParse('$e'))
              .whereType<int>()
              .toList(growable: false)
          : const <int>[];
      if (readByIds.contains(readerUserId)) continue;

      batch.update(doc.reference, {
        'readByUserIds': FieldValue.arrayUnion([readerUserId]),
      });
      hasWrites = true;
    }

    final userUid = uidForUserId(readerUserId);
    final prefRef = _db
        .collection('users')
        .doc(userUid)
        .collection('conversationPrefs')
        .doc(conversation.id);
    batch.set(
      prefRef,
      {
        'lastReadAt': Timestamp.fromDate(upTo),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
    hasWrites = true;

    if (hasWrites) {
      await batch.commit();
    }
  }

  @override
  Stream<int> watchDmUnreadCount({
    required int currentUserId,
    required int peerUserId,
    int limit = 200,
  }) {
    final conversation = ConversationRef.dm(
      userIdA: currentUserId,
      userIdB: peerUserId,
    );
    return _messagesCol(conversation.id)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) {
      var unread = 0;
      for (final doc in snap.docs) {
        final data = doc.data();
        final sender = data['senderUserId'];
        final senderId = (sender is num) ? sender.toInt() : null;
        if (senderId == null || senderId == currentUserId) continue;
        final readBy = data['readByUserIds'];
        final readByIds = (readBy is List)
            ? readBy
                .map((e) => e is num ? e.toInt() : int.tryParse('$e'))
                .whereType<int>()
                .toList()
            : const <int>[];
        if (!readByIds.contains(currentUserId)) unread++;
      }
      return unread;
    });
  }
}
