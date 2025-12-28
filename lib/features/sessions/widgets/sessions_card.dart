import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/session_provider.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/fantasy_decorations.dart';
import '../../../core/widgets/empty_state.dart';
import 'session_tile.dart';

/// Карточка со списком сессий для мастера
class SessionsCard extends StatelessWidget {
  final bool isDark;

  const SessionsCard({super.key, required this.isDark});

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

        final sessions = provider.sessions
            .where((s) => userId == null ? true : s.masterId == userId)
            .toList();

        if (sessions.isEmpty) {
          return EmptyState(
            icon: Icons.group_off,
            title: AppStrings.noSessions,
            subtitle: AppStrings.createFirstSession,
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
                  bottom: index < sessions.length - 1 ? 12 : 0,
                ),
                child: SessionTile(
                  session: session,
                  isDark: isDark,
                  isAvailable: false,
                ),
              );
            }).toList(),
          ],
        );
      },
    );
  }
}
