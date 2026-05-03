import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/constants/app_strings.dart';
import '../../../domain/models/chat/chat_message.dart';
import '../../../domain/models/chat/conversation_ref.dart';
import '../../../domain/models/chat/conversation_settings.dart';
import 'chat_repository.dart';

/// Репозиторий для работы с чатом через Firestore
class FirestoreChatRepository implements ChatRepository {
  final FirebaseFirestore _db;

  FirestoreChatRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  static String uidForUserId(int userId) => 'u_$userId';

  List<String> _extractDm2Uids(String conversationId) {
    if (!conversationId.startsWith('dm2_')) return const <String>[];
    final raw = conversationId.substring(4);
    final parts = raw.split('__');
    if (parts.length != 2) return const <String>[];
    final a = parts[0].trim();
    final b = parts[1].trim();
    if (a.isEmpty || b.isEmpty) return const <String>[];
    return [a, b];
  }

  DocumentReference<Map<String, dynamic>> _conversationDoc(String id) =>
      _db.collection('conversations').doc(id);

  CollectionReference<Map<String, dynamic>> _messagesCol(
          String conversationId) =>
      _conversationDoc(conversationId).collection('messages');

  /// Стрим для получения настроек чата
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
    }).handleError((error, stack) {
      _traceError(
        op: 'watchConversationSettings',
        path: 'conversations/$conversationId',
        error: error,
        stackTrace: stack is StackTrace ? stack : null,
      );
    });
  }

  /// Метод для обновления настроек чата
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

  /// Стрим для получения последних сообщений в чате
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
            .toList())
        .handleError((error, stack) {
      _traceError(
        op: 'watchLatestMessages',
        path: 'conversations/${conversation.id}/messages',
        error: error,
        stackTrace: stack is StackTrace ? stack : null,
      );
    });
  }

  /// Метод для получения более старых сообщений в чате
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

  /// Метод для обеспечения существования чата
  @override
  Future<void> ensureConversationExists({
    required ConversationRef conversation,
    required List<int> memberUserIds,
    ConversationSettings? settings,
  }) async {
    final ref = _conversationDoc(conversation.id);
    final dm2Uids = _extractDm2Uids(conversation.id);
    final memberUids = <String>{
      ...dm2Uids,
      ...memberUserIds.map(uidForUserId),
    };
    final normalizedMemberUserIds =
        memberUserIds.toSet().toList(growable: false)..sort();
    final authUid = FirebaseAuth.instance.currentUser?.uid;
    if (authUid != null && authUid.trim().isNotEmpty) {
      memberUids.add(authUid.trim());
    }
    final normalizedMemberUids = memberUids.toList(growable: false)..sort();
    final now = FieldValue.serverTimestamp();

    // Не делаем предварительный read: для новой беседы rules могут
    // запретить чтение несуществующего документа, но разрешить create/update
    try {
      await ref.set({
        'type': conversation.type.wire,
        'memberUserIds': normalizedMemberUserIds,
        'memberUids': normalizedMemberUids,
        if (conversation.sessionId != null)
          'campaignSessionId': conversation.sessionId,
        'settings': (settings ?? const ConversationSettings()).toMap(),
        'updatedAt': now,
      }, SetOptions(merge: true));
    } catch (e, st) {
      _traceError(
        op: 'ensureConversationExists',
        path: 'conversations/${conversation.id}',
        error: e,
        stackTrace: st,
        extra: {
          'memberUserIds': normalizedMemberUserIds.join(','),
          'memberUids': normalizedMemberUids.join(','),
        },
      );
      rethrow;
    }
  }

  /// Метод для отправки текстового сообщения
  @override
  Future<ChatMessage> sendText({
    required ConversationRef conversation,
    required int senderUserId,
    required String senderName,
    String? senderAvatarUrl,
    required Map<String, dynamic> senderBadge,
    required String text,
  }) async {
    final senderUid =
        FirebaseAuth.instance.currentUser?.uid ?? uidForUserId(senderUserId);
    final payload = {'text': text};
    final docRef = await _messagesCol(conversation.id).add({
      'senderUid': senderUid,
      'senderUserId': senderUserId,
      'senderName': senderName,
      if (senderAvatarUrl != null) 'senderAvatarUrl': senderAvatarUrl,
      'senderBadge': senderBadge,
      'kind': ChatMessageKind.text.wire,
      'payload': payload,
      'createdAt': FieldValue.serverTimestamp(),
      'readByUserIds': [senderUserId],
    });

    // Обновляем превью беседы в документе
    try {
      await _conversationDoc(conversation.id).set({
        'updatedAt': FieldValue.serverTimestamp(),
        'lastMessagePreview': {
          'kind': ChatMessageKind.text.wire,
          'text': text,
          'senderName': senderName,
        },
      }, SetOptions(merge: true));
    } catch (e, st) {
      _traceError(
        op: 'sendText.previewUpdate',
        path: 'conversations/${conversation.id}',
        error: e,
        stackTrace: st,
      );
    }

    final snap = await docRef.get();
    return ChatMessage.fromDoc(conversationId: conversation.id, doc: snap);
  }

  /// Метод для отправки листа персонажа
  @override
  Future<ChatMessage> sendCharacterSheet({
    required ConversationRef conversation,
    required int senderUserId,
    required String senderName,
    String? senderAvatarUrl,
    required Map<String, dynamic> senderBadge,
    required Map<String, dynamic> characterSnapshot,
  }) async {
    final senderUid =
        FirebaseAuth.instance.currentUser?.uid ?? uidForUserId(senderUserId);
    final payload = {'character': characterSnapshot};
    final docRef = await _messagesCol(conversation.id).add({
      'senderUid': senderUid,
      'senderUserId': senderUserId,
      'senderName': senderName,
      if (senderAvatarUrl != null) 'senderAvatarUrl': senderAvatarUrl,
      'senderBadge': senderBadge,
      'kind': ChatMessageKind.characterSheet.wire,
      'payload': payload,
      'createdAt': FieldValue.serverTimestamp(),
      'readByUserIds': [senderUserId],
    });

    try {
      await _conversationDoc(conversation.id).set({
        'updatedAt': FieldValue.serverTimestamp(),
        'lastMessagePreview': {
          'kind': ChatMessageKind.characterSheet.wire,
          'text': AppStrings.characterSheetLabel,
          'senderName': senderName,
        },
      }, SetOptions(merge: true));
    } catch (e, st) {
      _traceError(
        op: 'sendCharacterSheet.previewUpdate',
        path: 'conversations/${conversation.id}',
        error: e,
        stackTrace: st,
      );
    }

    final snap = await docRef.get();
    return ChatMessage.fromDoc(conversationId: conversation.id, doc: snap);
  }

  @override
  Future<ChatMessage> sendDice({
    required ConversationRef conversation,
    required int senderUserId,
    required String senderName,
    String? senderAvatarUrl,
    required Map<String, dynamic> senderBadge,
    required Map<String, dynamic> dicePayload,
  }) async {
    final senderUid =
        FirebaseAuth.instance.currentUser?.uid ?? uidForUserId(senderUserId);
    final payload = {'dice': dicePayload};
    final docRef = await _messagesCol(conversation.id).add({
      'senderUid': senderUid,
      'senderUserId': senderUserId,
      'senderName': senderName,
      if (senderAvatarUrl != null) 'senderAvatarUrl': senderAvatarUrl,
      'senderBadge': senderBadge,
      'kind': ChatMessageKind.dice.wire,
      'payload': payload,
      'createdAt': FieldValue.serverTimestamp(),
      'readByUserIds': [senderUserId],
    });

    try {
      await _conversationDoc(conversation.id).set({
        'updatedAt': FieldValue.serverTimestamp(),
        'lastMessagePreview': {
          'kind': ChatMessageKind.dice.wire,
          'text': (dicePayload['label'] ?? AppStrings.chatRollFallbackLabel)
              .toString(),
          'senderName': senderName,
        },
      }, SetOptions(merge: true));
    } catch (e, st) {
      _traceError(
        op: 'sendDice.previewUpdate',
        path: 'conversations/${conversation.id}',
        error: e,
        stackTrace: st,
      );
    }

    final snap = await docRef.get();
    return ChatMessage.fromDoc(conversationId: conversation.id, doc: snap);
  }

  @override
  Future<ChatMessage> sendSystem({
    required ConversationRef conversation,
    required String text,
  }) async {
    final senderUid = FirebaseAuth.instance.currentUser?.uid.trim();
    if (senderUid == null || senderUid.isEmpty) {
      throw StateError('Firebase auth uid is required for system message');
    }
    final docRef = await _messagesCol(conversation.id).add({
      'senderUid': senderUid,
      'kind': ChatMessageKind.system.wire,
      'payload': {'text': text},
      'createdAt': FieldValue.serverTimestamp(),
      'readByUserIds': const <int>[],
    });
    try {
      await _conversationDoc(conversation.id).set({
        'updatedAt': FieldValue.serverTimestamp(),
        'lastMessagePreview': {
          'kind': ChatMessageKind.system.wire,
          'text': text,
          'senderName': AppStrings.systemSenderName,
        },
      }, SetOptions(merge: true));
    } catch (e, st) {
      _traceError(
        op: 'sendSystem.previewUpdate',
        path: 'conversations/${conversation.id}',
        error: e,
        stackTrace: st,
      );
    }
    final snap = await docRef.get();
    return ChatMessage.fromDoc(conversationId: conversation.id, doc: snap);
  }

  /// Стрим для наблюдения за тишиной в чате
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
        .map((doc) => (doc.data()?['muted'] == true))
        .handleError((error, stack) {
      _traceError(
        op: 'watchMuted',
        path: 'users/$userUid/conversationPrefs/$conversationId',
        error: error,
        stackTrace: stack is StackTrace ? stack : null,
      );
    });
  }

  /// Метод для установки тишины в чате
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
    QuerySnapshot<Map<String, dynamic>> messagesSnap;
    try {
      messagesSnap = await _messagesCol(conversation.id)
          .orderBy('createdAt', descending: true)
          .limit(200)
          .get();
    } catch (e, st) {
      _traceError(
        op: 'markConversationRead.fetch',
        path: 'conversations/${conversation.id}/messages',
        error: e,
        stackTrace: st,
      );
      rethrow;
    }
    var updatedMessageCount = 0;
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

      try {
        await doc.reference.update({
          'readByUserIds': FieldValue.arrayUnion([readerUserId]),
        });
        updatedMessageCount += 1;
      } catch (e, st) {
        _traceError(
          op: 'markConversationRead.messageUpdate',
          path: 'conversations/${conversation.id}/messages/${doc.id}',
          error: e,
          stackTrace: st,
        );
      }
    }

    final userUid =
        FirebaseAuth.instance.currentUser?.uid.trim().isNotEmpty == true
            ? FirebaseAuth.instance.currentUser!.uid.trim()
            : uidForUserId(readerUserId);
    final prefPath = 'users/$userUid/conversationPrefs/${conversation.id}';
    final prefRef = _db.doc(prefPath);
    try {
      await prefRef.set(
        {
          'lastReadAt': Timestamp.fromDate(upTo),
          'updatedAt': FieldValue.serverTimestamp(),
          'lastReadUpdates': updatedMessageCount,
        },
        SetOptions(merge: true),
      );
    } catch (e, st) {
      _traceError(
        op: 'markConversationRead.prefWrite',
        path: prefPath,
        error: e,
        stackTrace: st,
      );
      rethrow;
    }
  }

  @override
  Stream<int> watchDmUnreadCount({
    required int currentUserId,
    required int peerUserId,
    String? peerFirebaseUid,
    int limit = 200,
  }) {
    final myUid = FirebaseAuth.instance.currentUser?.uid;
    if (myUid == null ||
        myUid.trim().isEmpty ||
        peerFirebaseUid == null ||
        peerFirebaseUid.trim().isEmpty) {
      // Без firebase uid собеседника не открываем/не считаем legacy DM,
      // чтобы исключить коллизии и наследование чужих историй
      return Stream<int>.value(0);
    }
    final conversation = ConversationRef.dmByFirebaseUids(
      uidA: myUid.trim(),
      uidB: peerFirebaseUid.trim(),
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

void _traceError({
  required String op,
  required String path,
  required Object error,
  StackTrace? stackTrace,
  Map<String, Object?> extra = const {},
}) {
  final authUid = FirebaseAuth.instance.currentUser?.uid ?? '<none>';
  final message = StringBuffer('[chat:$op] path=$path authUid=$authUid');
  if (extra.isNotEmpty) {
    message.write(' extra=$extra');
  }
  message.write(' error=$error');
  developer.log(
    message.toString(),
    name: 'FirestoreChatRepository',
    error: error,
    stackTrace: stackTrace,
  );
}
