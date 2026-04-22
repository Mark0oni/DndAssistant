import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/session_provider.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_widget.dart';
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

        if (provider.isInitialLoading || provider.isLoading) {
          return AppSurface(
            isDark: isDark,
            variant: AppSurfaceVariant.card,
            padding: AppSpacing.screen,
            child: const Center(child: CircularProgressIndicator()),
          );
        }

        if (provider.hasError && provider.sessions.isEmpty) {
          return ErrorDisplayWidget(
            message: provider.error ?? AppStrings.error,
            onRetry: () => context.read<SessionProvider>().loadSessions(force: true),
            isDark: isDark,
          );
        }

        final sessions = provider.sessions
            .where((s) => userId == null ? true : s.masterId == userId)
            .toList();

        if (sessions.isEmpty) {
          return EmptyState(
            icon: Icons.group_off,
            title: AppStrings.noSessions,
            subtitle: null,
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
                padding: index < sessions.length - 1
                    ? AppSpacing.padBottom12
                    : EdgeInsets.zero,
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
