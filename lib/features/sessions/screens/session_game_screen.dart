import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/models/session/session_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/character_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../providers/session_provider.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_accent_scope.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/utils/error_handler.dart';
import '../../chat/screens/chat_screen.dart';
import '../../../domain/models/chat/conversation_ref.dart';
import '../../../data/repositories/chat/firestore_chat_repository.dart';
import '../../../data/repositories/read/firestore_lobby_repository.dart';
import '../../dice/widgets/dice_roller_card.dart' show DiceRollerCard, DiceRollerCardState;
import 'lobby_screen.dart';
import 'journal_screen.dart';
import '../../../domain/models/read/session_live_state.dart';
import '../../reference/screens/reference_categories_screen.dart';
import '../../characters/screens/character_sheet_screen.dart';

/// Экран активной игровой сессии
class SessionGameScreen extends StatefulWidget {
  final Session session;
  final int initialTabIndex;

  const SessionGameScreen({
    super.key,
    required this.session,
    this.initialTabIndex = 0,
  });

  @override
  State<SessionGameScreen> createState() => _SessionGameScreenState();
}

class _SessionGameScreenState extends State<SessionGameScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey<DiceRollerCardState> _diceRollerKey =
      GlobalKey<DiceRollerCardState>();
  late TabController _tabController;
  List<int> _chatMemberUserIds = const [];
  bool _chatMembersLoading = false;
  int? _myLevel;
  int? _myCharacterId;
  int _seenSessionRevision = -1;
  final FirestoreChatRepository _chatRepo = FirestoreChatRepository();
  final FirestoreLobbyRepository _lobbyReadRepo = FirestoreLobbyRepository();
  StreamSubscription<SessionLiveState?>? _metaSub;
  bool _metaEverStarted = false;
  DateTime? _campaignEventsNotBeforeUtc;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialTabIndex.clamp(0, 2),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadChatMembers();
        _bindMetaStream();
      }
    });
  }

  @override
  void dispose() {
    _metaSub?.cancel();
    _tabController.dispose();
    super.dispose();
  }

  void _bindMetaStream() {
    _metaSub?.cancel();
    _metaSub = _lobbyReadRepo
        .watchSessionMeta(sessionId: widget.session.id)
        .listen((meta) {
      if (meta == null) return;
      if (!mounted) return;
      final startedCutoff = meta.startedAt;
      if (startedCutoff != null &&
          _campaignEventsNotBeforeUtc != startedCutoff) {
        setState(() => _campaignEventsNotBeforeUtc = startedCutoff);
      }
      if (meta.isStarted == true) {
        _metaEverStarted = true;
        return;
      }
      if (!_metaEverStarted) return;
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => LobbyScreen(session: widget.session),
        ),
      );
    }, onError: (_) {});
  }

  Future<void> _loadChatMembers() async {
    if (_chatMembersLoading) return;
    _chatMembersLoading = true;
    try {
      final sessionProvider = context.read<SessionProvider>();
      final auth = context.read<AuthProvider>();
      final meId = auth.userId;
      final participants =
          await sessionProvider.getSessionParticipants(widget.session.id);
      final ids = <int>{widget.session.masterId};
      int? myCharacterId;
      for (final p in participants) {
        ids.add(p.userId);
        if (meId != null && p.userId == meId) {
          myCharacterId = p.characterId;
        }
      }

      if (myCharacterId != null) {
        try {
          final cp = context.read<CharacterProvider>();
          final character = await cp.getById(
            myCharacterId,
            expectedCharacterOwnerUserId: meId,
          );
          _myLevel = character?.level;
        } catch (_) {}
      }
      if (!mounted) return;
      setState(() {
        _chatMemberUserIds = ids.toList()..sort();
        _myLevel = _myLevel;
        _myCharacterId = myCharacterId;
      });
    } catch (e) {
      if (mounted) {
        context.showAppToast(
          ErrorHandler.message(e),
          kind: AppToastKind.error,
        );
      }
    }
    _chatMembersLoading = false;
  }

  Future<void> _sendDiceToCampaignChat({
    required String label,
    required int total,
    required List<int> rolls,
    required int modifier,
  }) async {
    final auth = context.read<AuthProvider>();
    final me = auth.user;
    if (me == null) return;
    try {
      await _chatRepo.sendDice(
        conversation: ConversationRef.campaign(sessionId: widget.session.id),
        senderUserId: me.id,
        senderName: me.username,
        senderAvatarUrl: me.avatarUrl,
        senderBadge: {
          'roleLabel': me.id == widget.session.masterId
              ? AppStrings.masterBadge
              : AppStrings.rolePlayerShort,
          if (_myLevel != null) 'level': _myLevel,
        },
        dicePayload: {
          'label': label,
          'total': total,
          'rolls': rolls,
          'modifier': modifier,
        },
      );
    } catch (_) {}
  }

  Future<void> _openReference(BuildContext context) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => const ReferenceCategoriesScreen(showAppBar: true),
      ),
    );
  }

  Future<void> _openMyCharacterSheet(BuildContext context) async {
    final id = _myCharacterId;
    if (id == null) {
      if (!context.mounted) return;
      context.showAppToast(
        AppStrings.characterNotSelectedForSession,
        kind: AppToastKind.error,
      );
      return;
    }
    final authId = context.read<AuthProvider>().userId;
    try {
      final character = await context.read<CharacterProvider>().getById(
            id,
            expectedCharacterOwnerUserId: authId,
          );
      if (!context.mounted) return;
      if (character == null) {
        context.showAppToast(
          AppStrings.chatOpenCharacterEditFailed,
          kind: AppToastKind.error,
        );
        return;
      }
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => CharacterSheetScreen(
            character: character,
            readOnly: false,
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      context.showAppToast(
        ErrorHandler.message(e),
        kind: AppToastKind.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    final textTheme = Theme.of(context).textTheme;
    final revision = context.watch<SessionProvider>().sessionDataRevision;
    final authCampaignUserId = context.watch<AuthProvider>().userId;
    final isCampaignMasterParticipant = authCampaignUserId != null &&
        authCampaignUserId == widget.session.masterId;

    if (revision != _seenSessionRevision && !_chatMembersLoading) {
      _seenSessionRevision = revision;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _loadChatMembers();
      });
    }

    final sessionAccent = AppStyles.primaryAccent(isDark);
    final appBarIconColor =
        AppStyles.appBarIconForeground(isDark, sessionAccent);
    return AppAccentScope(
      enabled: true,
      accentColor: sessionAccent,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(AppStrings.game),
          iconTheme: IconThemeData(color: appBarIconColor, size: 24),
          actionsIconTheme: IconThemeData(color: appBarIconColor),
          leading: IconButton(
            icon: const Icon(AppStyles.navigationBackIcon),
            onPressed: () => Navigator.pop(context),
          ),
          bottom: TabBar(
            controller: _tabController,
            labelColor: AppStyles.white,
            unselectedLabelColor: AppStyles.white
                .withValues(alpha: isDark ? 0.62 : 0.72),
            indicatorColor: sessionAccent,
            indicatorWeight: 3,
            dividerColor: AppStyles.transparent,
            tabs: [
              Tab(
                child: Tooltip(
                  message: AppStrings.tabDice,
                  child: const Icon(Icons.casino),
                ),
              ),
              Tab(
                child: Tooltip(
                  message: AppStrings.tabChat,
                  child: const Icon(Icons.chat),
                ),
              ),
              Tab(
                child: Tooltip(
                  message: AppStrings.tabJournal,
                  child: const Icon(Icons.book),
                ),
              ),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            SingleChildScrollView(
              padding: AppStyles.paddingScreen,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _openReference(context),
                      icon: const Icon(Icons.menu_book_outlined),
                      label: Text(AppStrings.reference),
                    ),
                  ),
                  if (!isCampaignMasterParticipant) ...[
                    AppSpacing.gap12,
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _openMyCharacterSheet(context),
                        icon: const Icon(Icons.badge_outlined),
                        label: Text(AppStrings.characterSheetLabel),
                      ),
                    ),
                  ],
                  AppSpacing.gap12,
                  DiceRollerCard(
                    key: _diceRollerKey,
                    isDark: isDark,
                    onRollCompleted: (entry) async {
                      final label = '${entry.count}d${entry.sides}'
                          '${entry.modifier == 0 ? '' : entry.modifier > 0 ? '+${entry.modifier}' : '${entry.modifier}'}';
                      await context.read<SessionProvider>().sendDiceRoll(
                            sessionId: widget.session.id,
                            diceValue: entry.total,
                            diceType: label,
                            modifier: entry.modifier,
                          );
                      await _sendDiceToCampaignChat(
                        label: label,
                        total: entry.total,
                        rolls: entry.rolls,
                        modifier: entry.modifier,
                      );
                    },
                  ),
                ],
              ),
            ),
            _chatMemberUserIds.isEmpty
                ? Padding(
                    padding: AppSpacing.dialog,
                    child: Center(
                      child: Text(
                        AppStrings.chatLoading,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppStyles.textSecondary(isDark),
                        ),
                      ),
                    ),
                  )
                : ChatScreen(
                    conversation: ConversationRef.campaign(
                      sessionId: widget.session.id,
                    ),
                    memberUserIds: _chatMemberUserIds,
                    title: widget.session.name,
                    currentUserLevel: _myLevel,
                    embedInCampaignGameTable: true,
                    hideCampaignMessagesBefore: _campaignEventsNotBeforeUtc,
                    campaignMasterUserId: widget.session.masterId,
                    currentSenderBadgeOverride: {
                      'roleLabel': isCampaignMasterParticipant
                          ? AppStrings.masterBadge
                          : AppStrings.rolePlayerShort,
                      if (_myLevel != null) 'level': _myLevel,
                    },
                  ),
            JournalScreen(
              session: widget.session,
              hideEntriesBefore: _campaignEventsNotBeforeUtc,
            ),
          ],
        ),
      ),
    );
  }
}
