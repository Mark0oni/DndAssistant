import 'package:flutter/material.dart';

import 'sessions_list_card.dart';

class SessionsCard extends StatelessWidget {
  final bool isDark;

  const SessionsCard({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return SessionsListCard(
      isDark: isDark,
      variant: SessionsListVariant.master,
    );
  }
}
