/// Бейдж отправителя сообщения.
class ChatSenderBadge {
  final String? roleLabel;
  final int? level;

  const ChatSenderBadge({
    this.roleLabel,
    this.level,
  });

  factory ChatSenderBadge.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const ChatSenderBadge();
    final rawLevel = map['level'];
    int? level;
    if (rawLevel is num) level = rawLevel.toInt();
    if (rawLevel is String) level = int.tryParse(rawLevel.trim());
    return ChatSenderBadge(
      roleLabel: map['roleLabel']?.toString(),
      level: level,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (roleLabel != null) 'roleLabel': roleLabel,
      if (level != null) 'level': level,
    };
  }
}
