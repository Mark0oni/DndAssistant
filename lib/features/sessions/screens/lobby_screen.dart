import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/models/session/session_model.dart';
import '../../../domain/models/session/session_participant_model.dart';
import '../../../domain/models/character/character_model.dart';
import '../../../providers/session_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/character_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/section_toolbar.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/utils/error_handler.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../characters/screens/character_sheet_screen.dart';
import '../widgets/character_selection_dialog.dart';
import '../widgets/add_participant_dialog.dart';
import '../widgets/remove_participant_dialog.dart';
import '../widgets/session_participant_friend_style_row.dart';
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
  bool _isDirty = false;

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
        final hasChanges = !_sameParticipants(_participants, participants);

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
        AppSnackBar.showError(context, ErrorHandler.message(e));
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
      title: AppStrings.removeParticipantConfirmTitle.replaceAll(
        '{name}',
        participant.characterName ?? participant.username,
      ),
      confirmText: AppStrings.delete,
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
          _isDirty = true;
        });
        await _loadParticipants(silent: true);
        AppSnackBar.showSuccess(
          context,
          AppStrings.participantRemovedFromSession.replaceAll(
            '{name}',
            participant.characterName ?? participant.username,
          ),
        );
      } else {
        final errorMessage =
            provider.error ?? AppStrings.participantRemoveGenericError;
        AppSnackBar.showError(context, errorMessage);
      }
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.showError(context, ErrorHandler.message(e));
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
        _isDirty = true;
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
        context.showAppToast(
          AppStrings.characterNotFound,
          kind: AppToastKind.error,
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
          _isDirty = true;
        });
        await _loadParticipants(silent: true);
      }
    } catch (e) {
      if (!mounted) return;
      context.showAppToast(
        '${AppStrings.characterLoadError}: ${ErrorHandler.message(e)}',
        kind: AppToastKind.error,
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
            _isDirty = true;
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
          _isDirty = true;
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
            return AppSurface(
              isDark: isDark,
              variant: AppSurfaceVariant.card,
              padding: AppSpacing.screen,
              child: const Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
            return AppSurface(
              isDark: isDark,
              variant: AppSurfaceVariant.card,
              padding: AppSpacing.medium,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    participant.characterName ?? participant.username,
                    style: AppStyles.body(isDark).copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  AppSpacing.gap6,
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
    return InkWell(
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
                    _isDirty = true;
                  });
                  await _loadParticipants(silent: true);
                }
              }
            : null,
        borderRadius: AppRadii.mediumRadius,
        child: Container(
          padding: AppSpacing.dropdownFieldContent,
          decoration: BoxDecoration(
            color: (isDark ? Colors.white : Colors.black).withOpacity(0.08),
            borderRadius: AppRadii.mediumRadius,
            border: Border.all(
              color: (isDark ? Colors.white : Colors.black).withOpacity(0.18),
              width: 1,
            ),
            
          ),
          child: SessionParticipantFriendStyleRow(
            isDark: isDark,
            avatarUrl: participant.avatarUrl,
            username: participant.username,
            titleText: displayName,
            belowTitle: [
              Text(
                roleLabel,
                style: AppStyles.bodySmall(isDark).copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (participant.role == 'player')
                Padding(
                  padding: AppSpacing.padTop4,
                  child: Text(
                    participant.characterId == null
                        ? AppStrings.selectCharacterToParticipate
                        : AppStrings.characterSelectedForSession,
                    style: AppStyles.caption(isDark).copyWith(
                      fontSize: 11,
                    ),
                  ),
                )
              else
                Padding(
                  padding: AppSpacing.padTop4,
                  child: Text(
                    '${AppStrings.hp}: ${participant.currentHp ?? participant.maxHp ?? '-'} • ${AppStrings.ac}: ${participant.armorClass ?? '-'}',
                    style: AppStyles.caption(isDark).copyWith(
                      fontSize: 11,
                    ),
                  ),
                ),
            ],
            badgeLabel: roleLabel,
            badgeColor: AppStyles.primaryAccent(isDark),
            endIconColor: AppStyles.textSecondary(isDark),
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
        title: Text(widget.session.name),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context, _isDirty),
        ),
        actions: [
          if (isMaster) ...[
            IconButton(
              icon: const Icon(Icons.person_remove_outlined),
              tooltip: AppStrings.removeParticipantFromSessionToolbarTooltip,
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
                      SectionToolbar(
                        title: AppStrings.lobby,
                        subtitle: AppStrings.lobbySubtitle,
                        icon: Icons.group,
                        isDark: isDark,
                      ),
                      AppSpacing.gap12,
                      if (widget.session.description != null &&
                          widget.session.description!.isNotEmpty) ...[
                        AppSurface(
                          isDark: isDark,
                          variant: AppSurfaceVariant.card,
                          padding: AppSpacing.medium,
                          child: Text(
                            widget.session.description!,
                            style: AppStyles.body(isDark),
                          ),
                        ),
                        AppSpacing.gap16,
                      ],
                      SectionToolbar(
                        title: AppStrings.participants,
                        subtitle: AppStrings.participantsListHint,
                        icon: Icons.people,
                        isDark: isDark,
                        countBadge: '${_participants.length}',
                      ),
                      AppSpacing.gap12,
                      if (_participants.isEmpty)
                        EmptyState(
                          icon: Icons.people_outline,
                          title: AppStrings.noParticipants,
                          subtitle: AppStrings.lobbyEmptyParticipantsHint,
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
                                padding: index < _participants.length - 1
                                    ? AppSpacing.padBottom12
                                    : EdgeInsets.zero,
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

  bool _sameParticipants(
    List<SessionParticipant> a,
    List<SessionParticipant> b,
  ) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    String key(SessionParticipant p) =>
        '${p.id}|${p.userId}|${p.characterId}|${p.currentHp}|${p.maxHp}|'
        '${p.armorClass}|${p.initiative}|${p.isReady}|${p.characterName}|'
        '${p.username}|${p.role}';
    final aKeys = a.map(key).toList()..sort();
    final bKeys = b.map(key).toList()..sort();
    for (var i = 0; i < aKeys.length; i++) {
      if (aKeys[i] != bKeys[i]) return false;
    }
    return true;
  }
}
