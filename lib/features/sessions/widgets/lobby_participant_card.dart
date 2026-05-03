import 'package:flutter/material.dart';

import '../../../domain/models/session/session_participant_model.dart';
import 'lobby_participant_row.dart';

/// Карточка участника лобби: строка как у друга + пилюли готовности и персонажа
class LobbyParticipantCard extends StatelessWidget {
  final bool isDark;
  final SessionParticipant participant;
  final int sessionMasterUserId;
  final VoidCallback? onOpenSheet;
  final VoidCallback? onKick;

  const LobbyParticipantCard({
    super.key,
    required this.isDark,
    required this.participant,
    required this.sessionMasterUserId,
    this.onOpenSheet,
    this.onKick,
  });

  @override
  Widget build(BuildContext context) {
    return LobbyParticipantRow(
      isDark: isDark,
      participant: participant,
      sessionMasterUserId: sessionMasterUserId,
      onOpenSheet: onOpenSheet,
      onKick: onKick,
    );
  }
}
