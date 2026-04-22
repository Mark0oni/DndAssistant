import 'dart:convert';

/// Статус уведомления.
enum AppNotificationStatus { unread, read }

/// Тип уведомления.
class AppNotificationType {
  static const generic = 'generic';
  static const friendRequest = 'friend_request';
  static const sessionInvite = 'session_invite';
  static const chatMessage = 'chat_message';
}

/// Уведомление.
class AppNotification {
  final String id;
  final String type;
  final String title;
  final String body;
  final Map<String, String> data;
  final DateTime createdAt;
  final AppNotificationStatus status;

  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    this.data = const {},
    required this.createdAt,
    this.status = AppNotificationStatus.unread,
  });

  bool get isUnread => status == AppNotificationStatus.unread;

  AppNotification copyWith({
    String? id,
    String? type,
    String? title,
    String? body,
    Map<String, String>? data,
    DateTime? createdAt,
    AppNotificationStatus? status,
  }) {
    return AppNotification(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      data: data ?? this.data,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'body': body,
      if (data.isNotEmpty) 'data': data,
      'created_at': createdAt.toIso8601String(),
      'status': status.name,
    };
  }

  static AppNotification fromMap(Map<String, dynamic> map) {
    final rawStatus = (map['status'] ?? 'unread').toString();
    final status = rawStatus == 'read'
        ? AppNotificationStatus.read
        : AppNotificationStatus.unread;

    final createdAt = DateTime.tryParse((map['created_at'] ?? '').toString()) ??
        DateTime.now();

    final rawData = map['data'];
    Map<String, String> data = const {};
    if (rawData is Map) {
      data = rawData.map((k, v) => MapEntry(k.toString(), v.toString()));
    }

    return AppNotification(
      id: (map['id'] ?? '').toString(),
      type: (map['type'] ?? AppNotificationType.generic).toString(),
      title: (map['title'] ?? '').toString(),
      body: (map['body'] ?? '').toString(),
      data: data,
      createdAt: createdAt,
      status: status,
    );
  }

  static String encodeList(List<AppNotification> items) =>
      json.encode(items.map((e) => e.toMap()).toList());

  static List<AppNotification> decodeList(String raw) {
    if (raw.trim().isEmpty) return const [];
    final decoded = json.decode(raw);
    if (decoded is! List) return const [];
    return decoded
        .whereType<Map>()
        .map((m) => AppNotification.fromMap(Map<String, dynamic>.from(m)))
        .toList();
  }
}
