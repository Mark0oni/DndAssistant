import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/models/session/session_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/character_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../providers/session_provider.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/utils/error_handler.dart';
import '../../chat/screens/chat_screen.dart';
import '../../../domain/models/chat/conversation_ref.dart';
import '../../dice/widgets/dice_roller_card.dart';
import 'journal_screen.dart';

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
  late TabController _tabController;
  List<int> _chatMemberUserIds = const [];
  bool _chatMembersLoading = false;
  int? _myLevel;
  int _seenSessionRevision = -1;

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
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
          final character = await cp.getById(myCharacterId);
          _myLevel = character?.level;
        } catch (_) {}
      }
      if (!mounted) return;
      setState(() {
        _chatMemberUserIds = ids.toList()..sort();
        _myLevel = _myLevel;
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

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    final textTheme = Theme.of(context).textTheme;
    final revision = context.watch<SessionProvider>().sessionDataRevision;
    if (revision != _seenSessionRevision && !_chatMembersLoading) {
      _seenSessionRevision = revision;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _loadChatMembers();
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.session.name),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.casino), text: 'Кости'),
            Tab(icon: Icon(Icons.chat), text: 'Чат'),
            Tab(icon: Icon(Icons.book), text: 'Журнал'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Вкладка: бросок костей
          SingleChildScrollView(
            padding: AppStyles.paddingScreen,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppSpacing.gap12,
                DiceRollerCard(isDark: isDark),
              ],
            ),
          ),
          // Вкладка: чат
          _chatMemberUserIds.isEmpty
              ? Padding(
                  padding: AppSpacing.dialog,
                  child: Center(
                    child: Text(
                      'Загрузка чата…',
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
                  currentSenderBadgeOverride: {
                    if (context.read<AuthProvider>().user?.role != null)
                      'roleLabel': context.read<AuthProvider>().user!.role,
                    if (_myLevel != null) 'level': _myLevel,
                  },
                ),
          // Вкладка: журнал
          JournalScreen(session: widget.session),
        ],
      ),
    );
  }
}
