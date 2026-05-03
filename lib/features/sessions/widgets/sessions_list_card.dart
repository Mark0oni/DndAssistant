import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_widget.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/session_provider.dart';
import 'session_tile.dart';

/// Режим списка сессий: мастер (только свои) или игрок (свои + доступные)
enum SessionsListVariant {
  master,
  player,
}

/// Общая карточка списка сессий для мастера и игрока
class SessionsListCard extends StatelessWidget {
  final bool isDark;
  final SessionsListVariant variant;

  const SessionsListCard({
    super.key,
    required this.isDark,
    required this.variant,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<SessionProvider>(
      builder: (context, provider, child) {
        final userId = context.read<AuthProvider>().userId;

        if (provider.isInitialLoading || provider.isLoading) {
          return AppSurface(
            isDark: isDark,
            variant: AppSurfaceVariant.card,
            padding: AppSpacing.screen,
            child: const Center(child: CircularProgressIndicator()),
          );
        }

        if (variant == SessionsListVariant.master) {
          if (provider.hasError && provider.sessions.isEmpty) {
            return ErrorDisplayWidget(
              message: provider.error ?? AppStrings.error,
              onRetry: () =>
                  context.read<SessionProvider>().loadSessions(force: true),
              isDark: isDark,
            );
          }

          final sessions = provider.sessions
              .where((s) => userId == null ? true : s.masterId == userId)
              .toList();

          if (sessions.isEmpty) {
            return EmptyState(
              icon: Icons.auto_stories_outlined,
              title: AppStrings.noSessions,
              isDark: isDark,
              padding: EdgeInsets.zero,
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < sessions.length; i++)
                Padding(
                  padding: i < sessions.length - 1
                      ? AppSpacing.padBottom12
                      : EdgeInsets.zero,
                  child: SessionTile(
                    session: sessions[i],
                    isDark: isDark,
                    isAvailable: false,
                  ),
                ),
            ],
          );
        }

        // Игрок
        if (provider.hasError &&
            provider.sessions.isEmpty &&
            provider.availableSessions.isEmpty) {
          return ErrorDisplayWidget(
            message: provider.error ?? AppStrings.error,
            onRetry: () async {
              await context.read<SessionProvider>().loadSessions(force: true);
              if (!context.mounted) return;
              await context
                  .read<SessionProvider>()
                  .loadAvailableSessions(force: true);
            },
            isDark: isDark,
          );
        }

        final sessions = provider.sessions
            .where((s) => userId == null ? true : s.masterId != userId)
            .toList();
        final availableSessions = provider.availableSessions
            .where((s) => userId == null ? true : s.masterId != userId)
            .toList();

        final sessionIds = sessions.map((s) => s.id).toSet();
        final filteredAvailableSessions =
            availableSessions.where((s) => !sessionIds.contains(s.id)).toList();

        if (sessions.isEmpty && filteredAvailableSessions.isEmpty) {
          return EmptyState(
            icon: Icons.travel_explore,
            title: AppStrings.notInvitedToSessions,
            isDark: isDark,
            padding: EdgeInsets.zero,
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < sessions.length; i++)
              Padding(
                padding: (i < sessions.length - 1 ||
                        filteredAvailableSessions.isNotEmpty)
                    ? AppSpacing.padBottom12
                    : EdgeInsets.zero,
                child: SessionTile(
                  session: sessions[i],
                  isDark: isDark,
                  isAvailable: false,
                ),
              ),
            for (var i = 0; i < filteredAvailableSessions.length; i++)
              Padding(
                padding: i < filteredAvailableSessions.length - 1
                    ? AppSpacing.padBottom12
                    : EdgeInsets.zero,
                child: SessionTile(
                  session: filteredAvailableSessions[i],
                  isDark: isDark,
                  isAvailable: true,
                ),
              ),
          ],
        );
      },
    );
  }
}
