/// Настройки конверсации.
class ConversationSettings {
  final bool showRoleLevelInMessages;

  const ConversationSettings({
    this.showRoleLevelInMessages = true,
  });

  factory ConversationSettings.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const ConversationSettings();
    return ConversationSettings(
      showRoleLevelInMessages: map['showRoleLevelInMessages'] == true ||
          map['show_role_level_in_messages'] == true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'showRoleLevelInMessages': showRoleLevelInMessages,
    };
  }
}
