import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../core/widgets/section_toolbar.dart';
import 'session_tile_header_count_badge.dart';

/// Секция участников лобби: карточка-оболочка и счётчик как на карточке кампании в списке
class LobbyParticipantsSection extends StatelessWidget {
  final bool isDark;
  final int playerCount;
  final int maxPlayers;
  final Widget child;

  const LobbyParticipantsSection({
    super.key,
    required this.isDark,
    required this.playerCount,
    required this.maxPlayers,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final slots = AppStrings.sessionTilePlayersCountCompact
        .replaceAll('{current}', '$playerCount')
        .replaceAll('{max}', '$maxPlayers');

    return AppSurface(
      isDark: isDark,
      variant: AppSurfaceVariant.card,
      padding: AppSpacing.large,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionToolbar(
            isDark: isDark,
            title: AppStrings.participants,
            icon: Icons.people_outline,
            trailing: SessionTileHeaderCountBadge(
              isDark: isDark,
              text: slots,
            ),
            padding: EdgeInsets.zero,
          ),
          AppSpacing.gap16,
          child,
        ],
      ),
    );
  }
}
