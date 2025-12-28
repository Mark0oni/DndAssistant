import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/models/session/session_model.dart';
import '../../../domain/models/session/session_participant_model.dart';
import '../../../domain/models/character/character_model.dart';
import '../../../providers/session_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/character_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/fantasy_decorations.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../characters/screens/character_sheet_screen.dart';
import '../../profile/widgets/avatar_widget.dart';
import '../widgets/character_selection_dialog.dart';
import '../widgets/add_participant_dialog.dart';
import '../widgets/remove_participant_dialog.dart';
import '../widgets/session_character_card.dart';
import '../widgets/session_npc_monster_card.dart';

/// Экран лобби сессии с участниками и статусом готовности
class LobbyScreen extends StatefulWidget {
  final Session session;

  const LobbyScreen({
    super.key,
    required this.session,
  });

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> {
  List<SessionParticipant> _participants = [];
  bool _isLoading = false;
  bool _isCharacterDialogOpen = false;
  int _refreshKey = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadParticipants();
      }
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadParticipants({bool silent = false}) async {
    if (!mounted) return;
    if (!silent) {
      setState(() => _isLoading = true);
    }
    try {
      final provider = context.read<SessionProvider>();
      final participants =
          await provider.getSessionParticipants(widget.session.id);

      if (mounted) {
        final hasChanges = _participants.length != participants.length ||
            _participants
                .any((p) => !participants.any((np) => np.id == p.id)) ||
            participants.any((np) => !_participants.any((p) => p.id == np.id));

        if (hasChanges || !silent) {
          setState(() {
            _participants = participants;
          });
          if (!silent) {
            await _maybeRequireCharacterSelection(participants);
          }
        }
      }
    } catch (e) {
      if (mounted && !silent) {
        AppSnackBar.showError(context, '${AppStrings.error}: $e');
      }
    } finally {
      if (mounted && !silent) {
        setState(() => _isLoading = false);
      }
    }
  }

  bool _isSessionMaster(AuthProvider authProvider) {
    final userId = authProvider.user?.id;
    return userId != null && userId == widget.session.masterId;
  }

  Future<void> _maybeRequireCharacterSelection(
      List<SessionParticipant> participants) async {
    if (!mounted) return;
    final authProvider = context.read<AuthProvider>();
    final currentUserId = authProvider.user?.id;
    if (currentUserId == null) return;
    if (_isSessionMaster(authProvider)) return;
    if (_isCharacterDialogOpen) return;

    SessionParticipant? me;
    try {
      me = participants.firstWhere(
        (p) => p.role == 'player' && p.userId == currentUserId,
      );
    } catch (_) {
      me = null;
    }
    if (me == null) return;
    if (me.characterId != null) return;

    _isCharacterDialogOpen = true;

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => CharacterSelectionDialog(
        sessionId: widget.session.id,
        participant: me!,
        onSelected: () {},
      ),
    );

    _isCharacterDialogOpen = false;

    if (!mounted) return;
    if (result != true) {
      Navigator.pop(context);
      return;
    }

    setState(() {
      _refreshKey++;
    });
    await _loadParticipants();
  }

  Future<void> _deleteParticipant(SessionParticipant participant) async {
    final isDark = Provider.of<ThemeProvider>(context, listen: false).isDark;
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'Удалить участника',
      message:
          'Вы уверены, что хотите удалить ${participant.characterName ?? participant.username} из сессии?',
      confirmText: 'Удалить',
      isDark: isDark,
    );

    if (confirmed != true || !mounted) return;

    try {
      final provider = context.read<SessionProvider>();
      final success = await provider.removeParticipant(
        sessionId: widget.session.id,
        participantId: participant.id,
      );

      if (!mounted) return;

      if (success) {
        setState(() {
          _refreshKey++;
        });
        await _loadParticipants(silent: true);
        AppSnackBar.showSuccess(
          context,
          '${participant.characterName ?? participant.username} удален из сессии',
        );
      } else {
        final errorMessage = provider.error ?? 'Ошибка при удалении участника';
        AppSnackBar.showError(context, errorMessage);
      }
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.showError(context, 'Ошибка: ${e.toString()}');
    }
  }

  Future<void> _changeCharacter(SessionParticipant participant) async {
    if (participant.characterId == null) return;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => CharacterSelectionDialog(
        sessionId: widget.session.id,
        participant: participant,
        onSelected: () {},
      ),
    );

    if (!mounted) return;
    if (result == true) {
      setState(() {
        _refreshKey++;
      });
      await _loadParticipants(silent: true);
    }
  }

  Future<void> _openCharacterSheet(SessionParticipant participant) async {
    if (participant.characterId == null) return;
    try {
      final characterProvider = context.read<CharacterProvider>();
      final authProvider = context.read<AuthProvider>();
      final currentUserId = authProvider.user?.id;
      final isOwn =
          currentUserId != null && participant.userId == currentUserId;

      final character =
          await characterProvider.getById(participant.characterId!);
      if (character == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppStrings.characterNotFound),
            backgroundColor: AppStyles.error,
          ),
        );
        return;
      }

      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => CharacterSheetScreen(
            character: character,
            readOnly: !isOwn,
          ),
        ),
      );
      if (mounted) {
        setState(() {
          _refreshKey++;
        });
        await _loadParticipants(silent: true);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppStrings.characterLoadError}: $e'),
          backgroundColor: AppStyles.error,
        ),
      );
    }
  }

  void _showAddParticipantDialog() {
    showDialog(
      context: context,
      builder: (_) => AddParticipantDialog(
        sessionId: widget.session.id,
        onAdded: () {
          setState(() {
            _refreshKey++;
          });
          _loadParticipants();
        },
      ),
    );
  }

  void _showRemoveParticipantDialog() {
    showDialog(
      context: context,
      builder: (_) => RemoveParticipantDialog(
        sessionId: widget.session.id,
        participants: _participants,
        isDark: context.watch<ThemeProvider>().isDark,
      ),
    ).then((result) {
      if (result == true && mounted) {
        setState(() {
          _refreshKey++;
        });
        _loadParticipants(silent: true);
      }
    });
  }

  Widget _buildParticipantCard({
    required BuildContext context,
    required SessionParticipant participant,
    required bool isDark,
    required bool isCurrentUser,
    required bool isMaster,
  }) {
    final isParticipantMaster = participant.userId == widget.session.masterId;

    if (participant.characterId != null) {
      return FutureBuilder<Character?>(
        key: ValueKey('${participant.characterId}_$_refreshKey'),
        future:
            context.read<CharacterProvider>().getById(participant.characterId!),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return FantasyCard(
              isDark: isDark,
              padding: const EdgeInsets.all(24),
              child: const Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
            return FantasyCard(
              isDark: isDark,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    participant.characterName ?? participant.username,
                    style: AppStyles.body(isDark).copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppStrings.characterLoadError,
                    style: AppStyles.bodySmall(isDark),
                  ),
                ],
              ),
            );
          }

          final character = snapshot.data!;
          final authProvider = context.read<AuthProvider>();
          final currentUserId = authProvider.user?.id;
          final isOwnCharacter = currentUserId != null &&
              participant.userId == currentUserId &&
              participant.role == 'player';

          return SessionCharacterCard(
            participant: participant,
            character: character,
            isDark: isDark,
            isMaster: isParticipantMaster,
            onViewSheet: () => _openCharacterSheet(participant),
            onChangeCharacter:
                isOwnCharacter ? () => _changeCharacter(participant) : null,
            isOwnCharacter: isOwnCharacter,
          );
        },
      );
    }

    if ((participant.role == 'npc' || participant.role == 'monster') &&
        isMaster) {
      return SessionNpcMonsterCard(
        participant: participant,
        isDark: isDark,
        isMaster: true,
        onDelete: () => _deleteParticipant(participant),
      );
    }

    final displayName = participant.characterName ?? participant.username;
    final roleLabel = participant.role == 'player'
        ? AppStrings.player
        : participant.role == 'npc'
            ? AppStrings.npc
            : AppStrings.monster;

    // Стиль карточки полностью соответствует FriendTile
    return Padding(
      padding: const EdgeInsets.only(bottom: 0),
      child: InkWell(
        onTap: participant.role == 'player' &&
                participant.characterId == null &&
                isCurrentUser
            ? () async {
                final result = await showDialog<bool>(
                  context: context,
                  builder: (context) => CharacterSelectionDialog(
                    sessionId: widget.session.id,
                    participant: participant,
                    onSelected: () {},
                  ),
                );

                if (!mounted) return;
                if (result == true) {
                  setState(() {
                    _refreshKey++;
                  });
                  await _loadParticipants(silent: true);
                }
              }
            : null,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                (isDark ? Colors.white : Colors.black).withOpacity(0.12),
                (isDark ? Colors.white : Colors.black).withOpacity(0.06),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: (isDark ? Colors.white : Colors.black).withOpacity(0.18),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: (isDark ? Colors.black : Colors.white).withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Row(
            children: [
              AvatarWidget(
                avatarUrl: participant.avatarUrl,
                username: participant.username,
                radius: 20,
                isMaster: false,
                isDark: isDark,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      displayName,
                      style: AppStyles.body(isDark).copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      roleLabel,
                      style: AppStyles.bodySmall(isDark).copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (participant.role == 'player')
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          participant.characterId == null
                              ? AppStrings.selectCharacterToParticipate
                              : 'Персонаж выбран',
                          style: AppStyles.caption(isDark).copyWith(
                            fontSize: 11,
                          ),
                        ),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '${AppStrings.hp}: ${participant.currentHp ?? participant.maxHp ?? '-'} • ${AppStrings.ac}: ${participant.armorClass ?? '-'}',
                          style: AppStyles.caption(isDark).copyWith(
                            fontSize: 11,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              // Бейдж "Игрок" в стиле FriendTile
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppStyles.primary.withOpacity(isDark ? 0.25 : 0.18),
                      AppStyles.primary.withOpacity(isDark ? 0.15 : 0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: AppStyles.primary.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Text(
                  participant.role == 'player'
                      ? AppStrings.player
                      : participant.role == 'npc'
                          ? AppStrings.npc
                          : AppStrings.monster,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppStyles.primary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right,
                color: AppStyles.textSecondary(isDark),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    final authProvider = context.watch<AuthProvider>();
    final isMaster = _isSessionMaster(authProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.session.name,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: AppStyles.white,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (isMaster) ...[
            IconButton(
              icon: const Icon(Icons.person_remove_outlined),
              tooltip: 'Удалить участника',
              onPressed: _showRemoveParticipantDialog,
            ),
            IconButton(
              icon: const Icon(Icons.add),
              tooltip: AppStrings.addNpcMonster,
              onPressed: _showAddParticipantDialog,
            ),
          ],
        ],
      ),
      body: SafeArea(
        child: _isLoading && _participants.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _loadParticipants,
                child: SingleChildScrollView(
                  padding: AppStyles.paddingScreen,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionHeader(
                        title: AppStrings.lobby,
                        subtitle: AppStrings.lobbySubtitle,
                        icon: Icons.group,
                        isDark: isDark,
                      ),
                      const SizedBox(height: 12),
                      if (widget.session.description != null &&
                          widget.session.description!.isNotEmpty) ...[
                        FantasyCard(
                          isDark: isDark,
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            widget.session.description!,
                            style: AppStyles.body(isDark),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      SectionHeader(
                        title: AppStrings.participants,
                        subtitle:
                            '${_participants.length} ${_participants.length == 1 ? AppStrings.participant : _participants.length < 5 ? AppStrings.participants2 : AppStrings.participants5}',
                        icon: Icons.people,
                        isDark: isDark,
                      ),
                      const SizedBox(height: 12),
                      if (_participants.isEmpty)
                        EmptyState(
                          icon: Icons.people_outline,
                          title: AppStrings.noParticipants,
                          subtitle:
                              'Пригласите игроков или добавьте NPC и монстров',
                          isDark: isDark,
                          padding: EdgeInsets.zero,
                        )
                      else
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ..._participants.asMap().entries.map((entry) {
                              final index = entry.key;
                              final participant = entry.value;
                              final isCurrentUser =
                                  participant.userId == authProvider.user?.id;

                              return Padding(
                                padding: EdgeInsets.only(
                                  bottom:
                                      index < _participants.length - 1 ? 12 : 0,
                                ),
                                child: _buildParticipantCard(
                                  context: context,
                                  participant: participant,
                                  isDark: isDark,
                                  isCurrentUser: isCurrentUser,
                                  isMaster: isMaster,
                                ),
                              );
                            }).toList(),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
