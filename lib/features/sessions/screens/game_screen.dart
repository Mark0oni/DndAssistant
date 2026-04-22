import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/theme_provider.dart';
import '../../../providers/session_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/friend_provider.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/section_toolbar.dart';
import '../../game_tools/game_tools_registry.dart';
import '../../game_tools/models/game_tool_definition.dart';
import '../../game_tools/widgets/game_tools_grid.dart';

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

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    final authProvider = context.watch<AuthProvider>();

    final tools = GameToolsRegistry.all().where((t) {
      switch (t.audience) {
        case GameToolAudience.all:
          return true;
        case GameToolAudience.masterOnly:
          return authProvider.isMaster;
        case GameToolAudience.playerOnly:
          return authProvider.isPlayer;
      }
    }).toList(growable: false);

    return SafeArea(
      child: SingleChildScrollView(
        padding: AppStyles.paddingScreen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionToolbar(
              title: 'Инструменты',
              subtitle: 'Быстрое управление игрой',
              icon: Icons.grid_view_rounded,
              isDark: isDark,
            ),
            AppSpacing.gap12,
            GameToolsGrid(
              tools: tools,
              isDark: isDark,
              onToolTap: (tool) {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => tool.buildScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
