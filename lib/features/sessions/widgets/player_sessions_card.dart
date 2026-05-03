import 'package:flutter/material.dart';

import 'sessions_list_card.dart';

class PlayerSessionsCard extends StatelessWidget {
  final bool isDark;

  const PlayerSessionsCard({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return SessionsListCard(
      isDark: isDark,
      variant: SessionsListVariant.player,
    );
  }
}
