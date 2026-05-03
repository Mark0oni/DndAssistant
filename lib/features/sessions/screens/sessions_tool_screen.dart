import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/theme_provider.dart';
import '../../../providers/session_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/friend_provider.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_accent_scope.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/fantasy_decorations.dart';
import '../../../core/widgets/section_toolbar.dart';
import '../widgets/join_by_code_dialog.dart';
import '../widgets/player_sessions_card.dart';
import '../widgets/sessions_card.dart';
import '../../../core/widgets/marquee_text.dart';
import 'session_create_screen.dart';
import '../../../domain/models/session/session_model.dart';
import '../../../core/widgets/app_icon_button.dart';

class SessionsToolScreen extends StatefulWidget {
  /// В [HomeScreen] заголовок уже в AppBar вкладки — только контент
  /// При открытии отдельным маршрутом (например из уведомлений) — свой [Scaffold] с AppBar
  const SessionsToolScreen({super.key, this.showToolAppBar = true});

  final bool showToolAppBar;

  @override
  State<SessionsToolScreen> createState() => _SessionsToolScreenState();
}

class _SessionsToolScreenState extends State<SessionsToolScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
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

    final content = SingleChildScrollView(
      padding: AppStyles.paddingScreen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isMaster) ...[
            SectionToolbar(
              title: AppStrings.createdCampaignsSectionTitle,
              subtitle: AppStrings.yourCampaignsSectionHint,
              icon: Icons.auto_stories,
              isDark: isDark,
              trailing: AppIconButton(
                icon: Icons.add,
                onPressed: _navigateToCreateSession,
                tooltip: AppStrings.addTooltip,
                isDark: isDark,
                variant: AppIconButtonVariant.destructive,
              ),
            ),
            AppSpacing.gap12,
            SessionsCard(isDark: isDark),
            AppSpacing.gap32,
          ],
          if (isPlayer) ...[
            SectionToolbar(
              title: AppStrings.availableCampaignsSectionTitle,
              subtitle: AppStrings.availableCampaignsSectionHint,
              icon: Icons.shield_outlined,
              isDark: isDark,
              trailing: FantasyIconButton(
                icon: Icons.vpn_key,
                onPressed: () => _showJoinByCodeDialog(context),
                tooltip: AppStrings.joinByCodeTooltip,
                isDark: isDark,
                color: AppStyles.gold(isDark),
              ),
            ),
            AppSpacing.gap12,
            PlayerSessionsCard(isDark: isDark),
          ],
        ],
      ),
    );

    return AppAccentScope(
      accentColor: AppStyles.campaignAccent(isDark),
      child: widget.showToolAppBar
          ? Scaffold(
              appBar: AppBar(
                centerTitle: true,
                title: MarqueeText(
                  text: AppStrings.game,
                  textAlign: TextAlign.center,
                ),
              ),
              body: SafeArea(child: content),
            )
          : SafeArea(child: content),
    );
  }
}
