import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/theme_provider.dart';
import '../../../providers/session_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/friend_provider.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../../../core/widgets/fantasy_decorations.dart';
import 'session_create_screen.dart';
import '../../../domain/models/session/session_model.dart';
import '../../dice/widgets/dice_roller_card.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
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
    return SafeArea(
      child: SingleChildScrollView(
        padding: AppStyles.paddingScreen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isMaster) ...[
              SectionHeader(
                title: 'Мои сессии',
                subtitle: isPlayer
                    ? 'Сессии, которые вы ведёте как мастер'
                    : 'Список ваших игровых сессий',
                icon: Icons.group,
                isDark: isDark,
                trailing: FantasyIconButton(
                  icon: Icons.add,
                  onPressed: _navigateToCreateSession,
                  tooltip: 'Добавить',
                  isDark: isDark,
                ),
              ),
              const SizedBox(height: 12),
              SessionsCard(isDark: isDark),
              const SizedBox(height: 32),
            ],
            if (isPlayer) ...[
              SectionHeader(
                title: 'Приглашения в сессии',
                subtitle: isMaster
                    ? 'Сессии, где вы участвуете как игрок'
                    : 'Сессии, в которые вы приглашены',
                icon: Icons.group,
                isDark: isDark,
                trailing: FantasyIconButton(
                  icon: Icons.vpn_key,
                  onPressed: () => _showJoinByCodeDialog(context),
                  tooltip: 'Войти по коду',
                  isDark: isDark,
                ),
              ),
              const SizedBox(height: 12),
              PlayerSessionsCard(isDark: isDark),
              const SizedBox(height: 32),
            ],
            SectionHeader(
              title: 'Dice Roller',
              subtitle: 'Быстрые броски и история прямо в приложении',
              icon: Icons.casino,
              isDark: isDark,
            ),
            const SizedBox(height: 12),
            DiceRollerCard(isDark: isDark),
          ],
        ),
      ),
    );
  }
}
