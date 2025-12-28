import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/session_provider.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/fantasy_decorations.dart';
import '../../../core/widgets/empty_state.dart';
import 'session_tile.dart';

/// Карточка со списком сессий для игрока
class PlayerSessionsCard extends StatelessWidget {
  final bool isDark;

  const PlayerSessionsCard({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Consumer<SessionProvider>(
      builder: (context, provider, child) {
        final userId = context.read<AuthProvider>().userId;

        if (provider.isLoading) {
          return FantasyCard(
            isDark: isDark,
            padding: const EdgeInsets.all(24),
            child: const Center(child: CircularProgressIndicator()),
          );
        }

        // Для мультироли: в блоке игрока показываем только сессии,
        // где пользователь НЕ является мастером.
        final sessions = provider.sessions
            .where((s) => userId == null ? true : s.masterId != userId)
            .toList();
        // И также исключаем "доступные" сессии, где пользователь сам мастер,
        // иначе мастерская сессия будет дублироваться во втором блоке.
        final availableSessions = provider.availableSessions
            .where((s) => userId == null ? true : s.masterId != userId)
            .toList();

        final sessionIds = sessions.map((s) => s.id).toSet();
        final filteredAvailableSessions =
            availableSessions.where((s) => !sessionIds.contains(s.id)).toList();

        if (sessions.isEmpty && filteredAvailableSessions.isEmpty) {
          return EmptyState(
            icon: Icons.group_off,
            title: AppStrings.notInvitedToSessions,
            subtitle: AppStrings.joinByCode,
            isDark: isDark,
            padding: EdgeInsets.zero,
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...sessions.asMap().entries.map((entry) {
              final index = entry.key;
              final session = entry.value;
              return Padding(
                padding: EdgeInsets.only(
                  bottom: (index < sessions.length - 1 ||
                          filteredAvailableSessions.isNotEmpty)
                      ? 12
                      : 0,
                ),
                child: SessionTile(
                  session: session,
                  isDark: isDark,
                  isAvailable: false,
                ),
              );
            }).toList(),
            ...filteredAvailableSessions.asMap().entries.map((entry) {
              final index = entry.key;
              final session = entry.value;
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index < filteredAvailableSessions.length - 1 ? 12 : 0,
                ),
                child: SessionTile(
                  session: session,
                  isDark: isDark,
                  isAvailable: true,
                ),
              );
            }).toList(),
          ],
        );
      },
    );
  }
}
