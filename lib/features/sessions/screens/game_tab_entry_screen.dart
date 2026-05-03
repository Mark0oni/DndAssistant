import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/constants/texts/app/sessions/campaign_entry_texts.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_accent_scope.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/utils/error_handler.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/marquee_text.dart';
import '../../../core/widgets/section_toolbar.dart';
import '../../../data/local/game_tab_entry_prefs.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/game_tab_entry_notifier.dart';
import '../../../providers/theme_provider.dart';
import '../../main/home_navigation_bus.dart';
import '../widgets/game_tab_beginner_offer_card.dart';
import '../widgets/game_tab_role_choice_tile.dart';

/// Первый экран вкладки «Игровой стол»: выбор ролей и подсказка новичку
class GameTabEntryScreen extends StatefulWidget {
  const GameTabEntryScreen({
    super.key,
    required this.showToolAppBar,
    required this.onFinished,
  });

  /// Как в [SessionsToolScreen]: в [HomeScreen] верхняя панель уже общая
  final bool showToolAppBar;

  /// После успешного выбора роли и сохранения — показать список кампаний
  final VoidCallback onFinished;

  @override
  State<GameTabEntryScreen> createState() => _GameTabEntryScreenState();
}

class _GameTabEntryScreenState extends State<GameTabEntryScreen> {
  bool _wantMaster = false;
  bool _wantPlayer = false;
  bool _rolesHydratedFromAuth = false;
  bool _busy = false;
  bool _beginnerPrefsLoaded = false;
  bool _showBeginnerOffer = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _hydrateRolesFromAuthOnce();
      _loadBeginnerPrefs();
    });
  }

  void _hydrateRolesFromAuthOnce() {
    if (_rolesHydratedFromAuth || !mounted) return;
    final u = context.read<AuthProvider>().user;
    setState(() {
      if (u != null) {
        _wantMaster = u.isMaster;
        _wantPlayer = u.isPlayer;
      }
      _rolesHydratedFromAuth = true;
    });
  }

  Future<void> _loadBeginnerPrefs() async {
    final uid = context.read<AuthProvider>().userId;
    if (uid == null) return;
    final dismissed = await GameTabEntryPrefs.isBeginnerOfferDismissed(uid);
    if (!mounted) return;
    setState(() {
      _beginnerPrefsLoaded = true;
      _showBeginnerOffer = !dismissed;
    });
  }

  bool _shouldShowBeginnerPanel(int? userId, bool userIsBeginner) {
    if (userId == null || !userIsBeginner) return false;
    if (!_beginnerPrefsLoaded) return false;
    return _showBeginnerOffer;
  }

  /// Применить отмеченные роли к профилю (можно включить обе одновременно)
  Future<bool> _syncDesiredRolesWithProfile() async {
    if (!_wantMaster && !_wantPlayer) return false;

    final auth = context.read<AuthProvider>();
    if (auth.user == null) {
      if (mounted) {
        context.showAppToast(
          AppStrings.error,
          kind: AppToastKind.error,
        );
      }
      return false;
    }

    Future<bool> apply(String role, bool want) async {
      final u = auth.user;
      if (u == null) return false;
      final has = role == AppStrings.master ? u.isMaster : u.isPlayer;
      if (has == want) return true;
      final ok = await auth.updateRole(role: role, add: want);
      if (!ok && mounted) {
        final detail = auth.error?.trim();
        context.showAppToast(
          (detail != null && detail.isNotEmpty)
              ? detail
              : AppStrings.roleUpdateError,
          kind: AppToastKind.error,
        );
      }
      return ok;
    }

    if (!await apply(AppStrings.master, _wantMaster)) return false;
    if (!await apply(AppStrings.player, _wantPlayer)) return false;
    return true;
  }

  Future<void> _onContinue() async {
    if ((!_wantMaster && !_wantPlayer) || _busy) return;
    setState(() => _busy = true);
    try {
      final ok = await _syncDesiredRolesWithProfile();
      if (!ok || !mounted) return;
      final uid = context.read<AuthProvider>().userId;
      if (uid != null) {
        await context.read<GameTabEntryNotifier>().markCompleted(uid);
      }
      if (!mounted) return;
      widget.onFinished();
    } catch (e) {
      if (mounted) {
        context.showAppToast(
          ErrorHandler.message(e),
          kind: AppToastKind.error,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _onOpenReference() async {
    final uid = context.read<AuthProvider>().userId;
    if (uid != null) {
      await GameTabEntryPrefs.setBeginnerOfferDismissed(uid, true);
    }
    if (!mounted) return;
    setState(() => _showBeginnerOffer = false);
    HomeNavigationBus.instance.goToTab(3);
  }

  Future<void> _onStayForBeginner() async {
    final uid = context.read<AuthProvider>().userId;
    if (uid != null) {
      await GameTabEntryPrefs.setBeginnerOfferDismissed(uid, true);
    }
    if (!mounted) return;
    setState(() => _showBeginnerOffer = false);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    final auth = context.watch<AuthProvider>();
    final userId = auth.userId;
    final beginnerPanel =
        _shouldShowBeginnerPanel(userId, auth.user?.isBeginner ?? false);

    final body = SingleChildScrollView(
      padding: AppStyles.paddingScreen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionToolbar(
            title: AppStrings.campaignEntrySectionTitle,
            subtitleSlot: _GameTabEntrySubtitleRich(isDark: isDark),
            icon: Icons.sports_esports_outlined,
            isDark: isDark,
          ),
          if (beginnerPanel) ...[
            AppSpacing.gap12,
            GameTabBeginnerOfferCard(
              isDark: isDark,
              onOpenReference: _onOpenReference,
              onStay: _onStayForBeginner,
            ),
          ],
          AppSpacing.gap20,
          GameTabRoleChoiceTile(
            isDark: isDark,
            icon: Icons.auto_stories_outlined,
            title: AppStrings.master,
            subtitle: AppStrings.campaignEntryRoleMasterHint,
            selected: _wantMaster,
            onTap: () => setState(() => _wantMaster = !_wantMaster),
          ),
          AppSpacing.gap12,
          GameTabRoleChoiceTile(
            isDark: isDark,
            icon: Icons.shield_outlined,
            title: AppStrings.player,
            subtitle: AppStrings.campaignEntryRolePlayerHint,
            selected: _wantPlayer,
            onTap: () => setState(() => _wantPlayer = !_wantPlayer),
          ),
          AppSpacing.gap24,
          AppButton(
            label: AppStrings.campaignEntryContinueToCampaignList,
            type: AppButtonType.positive,
            isFullWidth: true,
            isLoading: _busy,
            onPressed:
                ((_wantMaster || _wantPlayer) && !_busy) ? _onContinue : null,
          ),
        ],
      ),
    );

    return AppAccentScope(
      accentColor: AppStyles.campaignAccent(isDark),
      child: widget.showToolAppBar
          ? Scaffold(
              appBar: AppBar(
                centerTitle: true,
                title: const MarqueeText(
                  text: AppStrings.game,
                  textAlign: TextAlign.center,
                ),
              ),
              body: SafeArea(child: body),
            )
          : SafeArea(child: body),
    );
  }
}

/// Подзаголовок с усилением слов из [CampaignEntryTexts]
class _GameTabEntrySubtitleRich extends StatelessWidget {
  final bool isDark;

  const _GameTabEntrySubtitleRich({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final tertiary = AppStyles.textTertiary(isDark);
    final secondary = AppStyles.textSecondary(isDark);
    final baseStyle = textTheme.labelSmall?.copyWith(
      fontWeight: FontWeight.w500,
      height: 1.35,
      color: isDark ? tertiary : secondary,
    );
    final emphasisStyle = baseStyle?.copyWith(
      fontWeight: FontWeight.w800,
      color: AppStyles.text(isDark),
    );
    return Text.rich(
      TextSpan(
        style: baseStyle,
        children: [
          const TextSpan(text: CampaignEntryTexts.entryScreenSubtitleBecomeLead),
          TextSpan(
            text: CampaignEntryTexts.entryScreenSubtitleBoldMaster,
            style: emphasisStyle,
          ),
          const TextSpan(
            text: CampaignEntryTexts.entryScreenSubtitleBetweenRoles,
          ),
          TextSpan(
            text: CampaignEntryTexts.entryScreenSubtitleBoldPlayer,
            style: emphasisStyle,
          ),
          const TextSpan(text: CampaignEntryTexts.entryScreenSubtitleTail),
        ],
      ),
    );
  }
}
