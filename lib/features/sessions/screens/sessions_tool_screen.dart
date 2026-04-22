import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/theme_provider.dart';
import '../../../providers/session_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/friend_provider.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../../../core/widgets/fantasy_decorations.dart';
import '../../game_tools/widgets/game_tool_scaffold.dart';
import 'session_create_screen.dart';
import '../../../domain/models/session/session_model.dart';

class SessionsToolScreen extends StatefulWidget {
  const SessionsToolScreen({super.key});

  @override
  State<SessionsToolScreen> createState() => _SessionsToolScreenState();
}

class _SessionsToolScreenState extends State<SessionsToolScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      final sessionProvider = context.read<SessionProvider>();
      sessionProvider.loadSessions();
      sessionProvider.loadAvailableSessions();
      if (authProvider.isMaster) {
        context.read<FriendProvider>().loadAll();
      }
    });
  }

  Future<void> _navigateToCreateSession() async {
    final session = await Navigator.of(context).push<Session>(
      MaterialPageRoute(
        builder: (context) => const SessionCreateScreen(),
      ),
    );
    if (session != null && mounted) {
      await context.read<SessionProvider>().loadSessions();
    }
  }

  void _showJoinByCodeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => const JoinByCodeDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    final authProvider = context.watch<AuthProvider>();
    final isMaster = authProvider.isMaster;
    final isPlayer = authProvider.isPlayer;

    return GameToolScaffold(
      title: 'Сессии',
      body: SingleChildScrollView(
        padding: AppStyles.paddingScreen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isMaster) ...[
              SectionToolbar(
                title: 'Кампания',
                subtitle: isPlayer ? 'Роль: мастер' : 'Мастер',
                icon: Icons.auto_stories,
                isDark: isDark,
                trailing: FantasyIconButton(
                  icon: Icons.add,
                  onPressed: _navigateToCreateSession,
                  tooltip: AppStrings.addTooltip,
                  isDark: isDark,
                ),
              ),
              AppSpacing.gap12,
              SessionsCard(isDark: isDark),
              AppSpacing.gap32,
            ],
            if (isPlayer) ...[
              SectionToolbar(
                title: 'Приключения',
                subtitle: isMaster ? 'Роль: игрок' : 'Игрок',
                icon: Icons.shield_outlined,
                isDark: isDark,
                trailing: FantasyIconButton(
                  icon: Icons.vpn_key,
                  onPressed: () => _showJoinByCodeDialog(context),
                  tooltip: AppStrings.joinByCodeTooltip,
                  isDark: isDark,
                  color: AppStyles.gold,
                ),
              ),
              AppSpacing.gap12,
              PlayerSessionsCard(isDark: isDark),
            ],
          ],
        ),
      ),
    );
  }
}

