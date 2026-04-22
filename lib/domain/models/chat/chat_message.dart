import 'package:cloud_firestore/cloud_firestore.dart';

import 'chat_sender_badge.dart';

/// Тип сообщения в чате.
enum ChatMessageKind {
  text,
  dice,
  characterSheet,
  system;

  /// Преобразует строку в тип сообщения.
  static ChatMessageKind fromString(String v) {
    switch (v) {
      case 'text':
        return ChatMessageKind.text;
      case 'dice':
        return ChatMessageKind.dice;
      case 'character_sheet':
        return ChatMessageKind.characterSheet;
      case 'system':
        return ChatMessageKind.system;
    }
    return ChatMessageKind.text;
  }

  /// Преобразует тип сообщения в строку.
  String get wire {
    switch (this) {
      case ChatMessageKind.text:
        return 'text';
      case ChatMessageKind.dice:
        return 'dice';
      case ChatMessageKind.characterSheet:
        return 'character_sheet';
      case ChatMessageKind.system:
        return 'system';
    }
  }
}

/// Статус локального сообщения.
enum ChatLocalStatus { sending, sent, failed }

/// Сообщение в чате.

class ChatMessage {
  final String id;
  final String conversationId;

  final String senderUid;
  final int? senderUserId;
  final String? senderName;
  final String? senderAvatarUrl;
  final ChatSenderBadge senderBadge;

  final ChatMessageKind kind;
  final Map<String, dynamic> payload;

  final DateTime createdAt;
  final List<int> readByUserIds;

  /// Не сохраняется; для оптимистичного UI.
  final ChatLocalStatus? localStatus;

  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.senderUid,
    this.senderUserId,
    this.senderName,
    this.senderAvatarUrl,
    this.senderBadge = const ChatSenderBadge(),
    required this.kind,
    required this.payload,
    required this.createdAt,
    this.readByUserIds = const [],
    this.localStatus,
  });

  String? get text => payload['text']?.toString();

  factory ChatMessage.fromDoc({
    required String conversationId,
    required DocumentSnapshot<Map<String, dynamic>> doc,
  }) {
    final data = doc.data() ?? const <String, dynamic>{};
    final ts = data['createdAt'];
    DateTime createdAt;
    if (ts is Timestamp) {
      createdAt = ts.toDate();
    } else if (ts is DateTime) {
      createdAt = ts;
    } else if (ts is String) {
      createdAt =
          DateTime.tryParse(ts) ?? DateTime.fromMillisecondsSinceEpoch(0);
    } else {
      createdAt = DateTime.fromMillisecondsSinceEpoch(0);
    }

    return ChatMessage(
      id: doc.id,
      conversationId: conversationId,
      senderUid: (data['senderUid'] ?? '').toString(),
      senderUserId: (data['senderUserId'] is num)
          ? (data['senderUserId'] as num).toInt()
          : (data['senderUserId'] is String
              ? int.tryParse((data['senderUserId'] as String).trim())
              : null),
      senderName: data['senderName']?.toString(),
      senderAvatarUrl: data['senderAvatarUrl']?.toString(),
      senderBadge: ChatSenderBadge.fromMap(
        (data['senderBadge'] is Map)
            ? (data['senderBadge'] as Map).cast<String, dynamic>()
            : null,
      ),
      kind: ChatMessageKind.fromString((data['kind'] ?? 'text').toString()),
      payload: (data['payload'] is Map)
          ? (data['payload'] as Map).cast<String, dynamic>()
          : <String, dynamic>{},
      createdAt: createdAt,
      readByUserIds: (data['readByUserIds'] is List)
          ? (data['readByUserIds'] as List)
              .map((e) => e is num ? e.toInt() : int.tryParse('$e'))
              .whereType<int>()
              .toList()
          : const [],
    );
  }

  Map<String, dynamic> toDoc() {
    return {
      'senderUid': senderUid,
      if (senderUserId != null) 'senderUserId': senderUserId,
      if (senderName != null) 'senderName': senderName,
      if (senderAvatarUrl != null) 'senderAvatarUrl': senderAvatarUrl,
      'senderBadge': senderBadge.toMap(),
      'kind': kind.wire,
      'payload': payload,
      'createdAt': FieldValue.serverTimestamp(),
      'readByUserIds': readByUserIds,
    };
  }

  ChatMessage copyWith({
    String? id,
    String? conversationId,
    String? senderUid,
    int? senderUserId,
    String? senderName,
    String? senderAvatarUrl,
    ChatSenderBadge? senderBadge,
    ChatMessageKind? kind,
    Map<String, dynamic>? payload,
    DateTime? createdAt,
    List<int>? readByUserIds,
    ChatLocalStatus? localStatus,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      senderUid: senderUid ?? this.senderUid,
      senderUserId: senderUserId ?? this.senderUserId,
      senderName: senderName ?? this.senderName,
      senderAvatarUrl: senderAvatarUrl ?? this.senderAvatarUrl,
      senderBadge: senderBadge ?? this.senderBadge,
      kind: kind ?? this.kind,
      payload: payload ?? this.payload,
      createdAt: createdAt ?? this.createdAt,
      readByUserIds: readByUserIds ?? this.readByUserIds,
      localStatus: localStatus ?? this.localStatus,
    );
  }
}
