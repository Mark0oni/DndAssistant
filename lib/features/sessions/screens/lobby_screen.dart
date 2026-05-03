import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/models/session/session_model.dart';
import '../../../domain/models/session/session_participant_model.dart';
import '../../../domain/models/read/session_live_state.dart';
import '../../../domain/models/chat/conversation_ref.dart';
import '../../../providers/session_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/character_provider.dart';
import '../../../providers/theme_provider.dart';
import '../application/lobby_firestore_streams.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_square_icon_button.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/utils/error_handler.dart';
import '../../../data/repositories/chat/firestore_chat_repository.dart';
import '../../characters/screens/character_sheet_screen.dart';
import '../widgets/character_selection_dialog.dart';
import '../widgets/lobby_participants_section.dart';
import '../widgets/lobby_participant_card.dart';
import '../widgets/invite_friends_dialog.dart';
import 'session_game_screen.dart';
import 'session_settings_screen.dart';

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
  final LobbyFirestoreStreams _lobbyStreams = LobbyFirestoreStreams();
  final FirestoreChatRepository _chatRepo = FirestoreChatRepository();
  List<SessionParticipant> _participants = [];
  SessionLiveState? _liveState;
  bool _isLoading = false;
  bool _isCharacterDialogOpen = false;
  bool _isDirty = false;
  String? _streamError;
  bool _isFallbackLoading = false;

  /// Сколько раз переподписывались после permission-denied (ожидание синхроса правил Firestore после join).
  int _lobbyFirestorePermissionResyncCount = 0;

  bool _resyncingLobbyFirestoreAfterRules = false;

  /// Предыдущий снимок meta: игра уже «запущена» (чтобы не дублировать push при повторных событиях стрима).
  bool _lastMetaGameRunning = false;

  @override
  void initState() {
    super.initState();
    _isLoading = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_startLobbyWithMysqlPrimeThenStreams());
    });
  }

  /// Первый snapshot Firestore может прийти до проекции MySQL→Firestore — не выгоняем, пока API не опровергнет членство.
  Future<void> _startLobbyWithMysqlPrimeThenStreams() async {
    await _primeMysqlLobbyParticipantsForGuest();
    if (!mounted) return;
    await _bindStreams();
  }

  Future<void> _primeMysqlLobbyParticipantsForGuest() async {
    if (!mounted) return;
    final meId = context.read<AuthProvider>().userId;
    final isMaster = meId != null && meId == widget.session.masterId;
    if (isMaster || meId == null) return;
    try {
      final api = await context
          .read<SessionProvider>()
          .getSessionParticipants(widget.session.id);
      if (!mounted) return;
      if (!api.any((p) => p.userId == meId)) return;
      setState(() {
        _participants = api;
        _streamError = null;
        _isLoading = false;
      });
    } catch (_) {}
  }

  Future<void> _popAsKickedFromLobby() async {
    if (!mounted) return;
    context.showAppToast(
      AppStrings.kickedFromSession,
      kind: AppToastKind.error,
    );
    await _lobbyStreams.cancel();
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _bindStreams() async {
    if (!mounted) return;
    final userId = context.read<AuthProvider>().userId;
    await _lobbyStreams.start(
      sessionId: widget.session.id,
      expectedUserId: userId,
      onMeta: (meta) {
        if (!mounted) return;
        setState(() {
          _liveState = meta;
          _streamError = null;
        });
        _considerAutoOpenGameForParticipants(meta);
      },
      onMetaError: (e) {
        if (!mounted) return;
        setState(() {
          _streamError = LobbyFirestoreStreams.formatError(e);
          _isLoading = false;
        });
      },
      onParticipants: (items) async {
        if (!mounted) return;
        final meId = context.read<AuthProvider>().userId;
        final isMaster = meId != null && meId == widget.session.masterId;
        if (!isMaster && meId != null) {
          final stillFirestore = items.any((p) => p.userId == meId);
          if (!stillFirestore) {
            List<SessionParticipant>? api;
            try {
              api = await context
                  .read<SessionProvider>()
                  .getSessionParticipants(widget.session.id);
            } catch (_) {
              api = null;
            }
            if (!mounted) return;
            final stillMysql = api?.any((p) => p.userId == meId) ?? false;
            if (stillMysql && api != null) {
              setState(() {
                _participants = api!;
                _streamError = null;
                _isLoading = false;
              });
              _lobbyFirestorePermissionResyncCount = 0;
              return;
            }
            await _popAsKickedFromLobby();
            return;
          }
        }

        setState(() {
          _participants = items;
          _streamError = null;
          _isLoading = false;
        });
        if (meId != null && (isMaster || items.any((p) => p.userId == meId))) {
          _lobbyFirestorePermissionResyncCount = 0;
        }
      },
      onParticipantsError: _handleParticipantsStreamError,
    );
  }

  bool _isPermissionDeniedError(String? message) {
    if (message == null) return false;
    final normalized = message.toLowerCase();
    return normalized.contains('permission-denied') ||
        normalized.contains('permission denied') ||
        normalized.contains('cloud_firestore/permission-denied');
  }

  /// После kick Firestore режет чтение; после повторного join правила могут обновиться с задержкой.
  Future<void> _recoverLobbyAfterFirestorePermissionDenied(
      String message) async {
    if (!mounted || _resyncingLobbyFirestoreAfterRules) return;

    final meId = context.read<AuthProvider>().userId;
    final isMaster = meId != null && meId == widget.session.masterId;

    if (isMaster) {
      setState(() {
        _streamError = message;
        _isLoading = false;
      });
      await _loadParticipantsFallback();
      return;
    }

    if (meId == null) return;

    List<SessionParticipant>? api;
    try {
      api = await context
          .read<SessionProvider>()
          .getSessionParticipants(widget.session.id);
    } catch (_) {
      api = null;
    }
    if (!mounted) return;

    final inMysql = api?.any((p) => p.userId == meId) ?? false;
    if (!inMysql) {
      await _popAsKickedFromLobby();
      return;
    }

    _resyncingLobbyFirestoreAfterRules = true;
    setState(() {
      _participants = api!;
      _streamError = null;
      _isLoading = false;
    });
    await _lobbyStreams.cancel();
    _resyncingLobbyFirestoreAfterRules = false;

    _lobbyFirestorePermissionResyncCount++;
    if (_lobbyFirestorePermissionResyncCount <= 5) {
      await Future<void>.delayed(
        Duration(
          milliseconds: 200 + _lobbyFirestorePermissionResyncCount * 150,
        ),
      );
      if (!mounted) return;
      await _bindStreams();
    }
  }

  Future<void> _loadParticipantsFallback() async {
    if (!mounted || _isFallbackLoading) return;
    setState(() {
      _isFallbackLoading = true;
    });
    try {
      final fallbackItems = await context
          .read<SessionProvider>()
          .getSessionParticipants(widget.session.id);
      if (!mounted) return;
      setState(() {
        _participants = fallbackItems;
        _isLoading = false;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isFallbackLoading = false;
        });
      }
    }
  }

  void _handleParticipantsStreamError(Object e) {
    if (!mounted) return;
    final message = ErrorHandler.message(e);
    if (_isPermissionDeniedError(message)) {
      unawaited(_recoverLobbyAfterFirestorePermissionDenied(message));
      return;
    }
    setState(() {
      _streamError = message;
      _isLoading = false;
    });
    _loadParticipantsFallback();
  }

  @override
  void dispose() {
    unawaited(_lobbyStreams.cancel());
    super.dispose();
  }

  bool _isSessionMaster(AuthProvider authProvider) {
    final userId = authProvider.user?.id;
    return userId != null && userId == widget.session.masterId;
  }

  int get _maxPlayers {
    return widget.session.maxPlayers;
  }

  /// Синхронизирует [Session.isActive] с read-моделью, чтобы экран кампании сразу знал, что игра идёт.
  Session _sessionForGameScreen() {
    final m = _liveState;
    if (m != null &&
        m.sessionId == widget.session.id &&
        m.isStarted &&
        m.isActive) {
      return widget.session.copyWith(isActive: true);
    }
    return widget.session;
  }

  /// Когда мастер запускает кампанию, участники остаются в лобби до прихода meta из Firestore — тогда открываем игровой стол.
  void _considerAutoOpenGameForParticipants(SessionLiveState? meta) {
    if (!mounted) return;
    final nowRunning = meta != null && meta.isStarted && meta.isActive;
    if (!nowRunning) {
      _lastMetaGameRunning = false;
      return;
    }

    final meId = context.read<AuthProvider>().userId;
    if (meId == null) return;
    if (meId == widget.session.masterId) return;

    final wasRunning = _lastMetaGameRunning;
    _lastMetaGameRunning = true;
    if (wasRunning) return;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await _openGameScreen();
    });
  }

  Future<void> _openGameScreen() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SessionGameScreen(session: _sessionForGameScreen()),
      ),
    );
    if (!mounted) return;
    final m = _liveState;
    _lastMetaGameRunning = m != null && m.isStarted && m.isActive;
  }

  Future<void> _startGameAndOpen() async {
    final ok =
        await context.read<SessionProvider>().startGame(widget.session.id);
    if (!mounted) return;
    if (!ok) {
      context.showAppToast(
        context.read<SessionProvider>().error ??
            AppStrings.lobbyStartSessionFailed,
        kind: AppToastKind.error,
      );
      return;
    }
    await _pushSystemMessage(AppStrings.lobbyMasterStartedSessionMessage);
    if (!mounted) return;
    await _openGameScreen();
  }

  Future<void> _stopSession() async {
    final ok = await context.read<SessionProvider>().stopSession(
          sessionId: widget.session.id,
        );
    if (!mounted) return;
    if (!ok) {
      context.showAppToast(
        context.read<SessionProvider>().error ?? AppStrings.errorOccurred,
        kind: AppToastKind.error,
      );
    } else {
      setState(() {
        _isDirty = true;
      });
    }
  }

  Future<void> _openCharacterSelection(SessionParticipant participant) async {
    if (_isCharacterDialogOpen) return;
    _isCharacterDialogOpen = true;
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => CharacterSelectionDialog(
        sessionId: widget.session.id,
        participant: participant,
        onSelected: () {},
      ),
    );
    _isCharacterDialogOpen = false;
    if (!mounted) return;
    if (result == true) {
      setState(() {
        _isDirty = true;
      });
    }
  }

  Future<void> _deleteParticipant(SessionParticipant participant) async {
    try {
      final provider = context.read<SessionProvider>();
      final success = await provider.removeParticipant(
        sessionId: widget.session.id,
        participantId: participant.id,
      );

      if (!mounted) return;

      if (success) {
        setState(() {
          _isDirty = true;
        });
        context.showAppToast(
          AppStrings.participantRemovedFromSession.replaceAll(
            '{name}',
            participant.characterName ?? participant.username,
          ),
          kind: AppToastKind.success,
        );
      } else {
        final errorMessage =
            provider.error ?? AppStrings.participantRemoveGenericError;
        context.showAppToast(
          errorMessage,
          kind: AppToastKind.error,
        );
      }
    } catch (e) {
      if (!mounted) return;
      context.showAppToast(
        ErrorHandler.message(e),
        kind: AppToastKind.error,
      );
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
        _isDirty = true;
      });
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

      var character = await characterProvider.getById(
        participant.characterId!,
        expectedCharacterOwnerUserId: participant.userId,
      );
      character ??=
          await characterProvider.fetchCharacterViaCampaignParticipant(
        sessionId: widget.session.id,
        participantId: participant.id,
      );
      if (character == null) {
        if (!mounted) return;
        context.showAppToast(
          AppStrings.characterNotFound,
          kind: AppToastKind.error,
        );
        return;
      }
      final sheet = character;

      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => CharacterSheetScreen(
            character: sheet,
            readOnly: !isOwn,
          ),
        ),
      );
      if (mounted) {
        setState(() {
          _isDirty = true;
        });
      }
    } catch (e) {
      if (!mounted) return;
      context.showAppToast(
        '${AppStrings.characterLoadError}: ${ErrorHandler.message(e)}',
        kind: AppToastKind.error,
      );
    }
  }

  void _showInviteFriendsDialog() {
    showDialog<void>(
      context: context,
      builder: (_) => InviteFriendsDialog(sessionId: widget.session.id),
    );
  }

  Widget _buildParticipantCard({
    required BuildContext context,
    required SessionParticipant participant,
    required bool isDark,
    required bool isMaster,
  }) {
    // Мастер может исключить другого участника; свою строку «игрок» не трогаем; устаревшие строки с не-player ролью — можно убрать
    final canKick = isMaster &&
        (participant.role != 'player' ||
            participant.userId != widget.session.masterId);

    return LobbyParticipantCard(
      isDark: isDark,
      participant: participant,
      sessionMasterUserId: widget.session.masterId,
      onOpenSheet: participant.characterId != null
          ? () => _openCharacterSheet(participant)
          : null,
      onKick: canKick ? () => _deleteParticipant(participant) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    final authProvider = context.watch<AuthProvider>();
    final isMaster = _isSessionMaster(authProvider);
    final currentUserId = authProvider.user?.id;
    SessionParticipant? me;
    for (final participant in _participants) {
      if (participant.userId == currentUserId) {
        me = participant;
        break;
      }
    }
    final canMarkReady = me != null && me.role == 'player';
    final meReady = me?.isReady ?? false;
    final playerCount = _participants.where((p) => p.role == 'player').length;
    final allPlayersReady = _participants
        .where((p) => p.role == 'player')
        .every((p) => p.isReady && p.characterId != null);
    final canStartGame = playerCount > 0 && allPlayersReady;
    // Фаза «игра запущена» = MySQL sessions.is_active (и то же в read-модели isActive), не ход в бою
    final isGameStarted =
        (_liveState?.isActive ?? widget.session.isActive) == true;
    final allowMasterSettingsAndInvites = !isGameStarted;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.lobbyTitle),
        leading: IconButton(
          icon: const Icon(AppStyles.navigationBackIcon),
          onPressed: () => Navigator.pop(context, _isDirty),
        ),
        actions: [
          if (isMaster) ...[
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: AppStrings.edit,
              onPressed: allowMasterSettingsAndInvites
                  ? () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              SessionSettingsScreen(session: widget.session),
                        ),
                      );
                    }
                  : null,
            ),
            IconButton(
              icon: const Icon(Icons.person_add_alt_1),
              tooltip: AppStrings.inviteFriends,
              onPressed: allowMasterSettingsAndInvites
                  ? _showInviteFriendsDialog
                  : null,
            ),
          ],
        ],
      ),
      body: SafeArea(
        child: _isLoading && _participants.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: AppStyles.paddingScreen,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_streamError != null) ...[
                      AppSurface(
                        isDark: isDark,
                        variant: AppSurfaceVariant.card,
                        padding: AppSpacing.medium,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isPermissionDeniedError(_streamError)
                                  ? AppStrings.lobbyStreamPermissionHint
                                  : _streamError!,
                              style: AppStyles.body(isDark),
                            ),
                            AppSpacing.gap10,
                            AppButton(
                              onPressed: _isFallbackLoading
                                  ? null
                                  : () => _loadParticipantsFallback(),
                              icon: Icons.refresh,
                              label: AppStrings.retry,
                              type: AppButtonType.positiveOutlined,
                              size: AppButtonSize.compact,
                            ),
                          ],
                        ),
                      ),
                      AppSpacing.gap16,
                    ],
                    LobbyParticipantsSection(
                      isDark: isDark,
                      playerCount: playerCount,
                      maxPlayers: _maxPlayers,
                      child: _participants.isEmpty
                          ? EmptyState(
                              icon: Icons.people_outline,
                              title: AppStrings.noParticipants,
                              isDark: isDark,
                              padding: EdgeInsets.zero,
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                ..._participants.asMap().entries.map((entry) {
                                  final index = entry.key;
                                  final participant = entry.value;
                                  return Padding(
                                    padding: index < _participants.length - 1
                                        ? AppSpacing.padBottom12
                                        : EdgeInsets.zero,
                                    child: _buildParticipantCard(
                                      context: context,
                                      participant: participant,
                                      isDark: isDark,
                                      isMaster: isMaster,
                                    ),
                                  );
                                }),
                              ],
                            ),
                    ),
                    AppSpacing.gap20,
                  ],
                ),
              ),
      ),
      bottomNavigationBar: (isMaster || canMarkReady)
          ? SafeArea(
              top: false,
              child: Padding(
                padding: AppSpacing.screen,
                child: isMaster
                    ? Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              label: isGameStarted
                                  ? AppStrings.lobbyGameAlreadyRunning
                                  : AppStrings.startGame,
                              icon: isGameStarted
                                  ? Icons.sports_esports_outlined
                                  : Icons.play_circle_outline,
                              onPressed: isGameStarted
                                  ? null
                                  : (canStartGame ? _startGameAndOpen : null),
                              type: isGameStarted
                                  ? AppButtonType.secondaryOutlined
                                  : AppButtonType.positive,
                              isFullWidth: true,
                            ),
                          ),
                          if (isGameStarted) ...[
                            AppSpacing.w12,
                            AppSquareIconButton(
                              icon: Icons.flag_outlined,
                              isDark: isDark,
                              tooltip: AppStrings.stopSessionButton,
                              onPressed: _stopSession,
                              style:
                                  AppStyles.buttonDestructiveOutlined(isDark),
                              size: AppStyles.buttonMinHeight,
                            ),
                          ],
                          AppSpacing.w12,
                          AppSquareIconButton(
                            icon: Icons.door_front_door_outlined,
                            isDark: isDark,
                            tooltip: AppStrings.lobbyGoToSession,
                            onPressed: _openGameScreen,
                            style: AppStyles.buttonPositiveOutlined(isDark),
                            size: AppStyles.buttonMinHeight,
                          ),
                        ],
                      )
                    : (me?.characterId == null)
                        ? AppButton(
                            label: AppStrings.lobbySelectCharacterButton,
                            icon: Icons.person_search_outlined,
                            onPressed: me == null
                                ? null
                                : () => _openCharacterSelection(me!),
                            type: AppButtonType.positiveOutlined,
                            isFullWidth: true,
                          )
                        : isGameStarted
                            ? Row(
                                children: [
                                  Expanded(
                                    child: AppButton(
                                      label: AppStrings.lobbyGameAlreadyRunning,
                                      icon: Icons.sports_esports_outlined,
                                      onPressed: null,
                                      type: AppButtonType.secondaryOutlined,
                                      isFullWidth: true,
                                    ),
                                  ),
                                  AppSpacing.w12,
                                  AppSquareIconButton(
                                    icon: Icons.compare_arrows,
                                    isDark: isDark,
                                    tooltip:
                                        AppStrings.lobbyChangeCharacterButton,
                                    onPressed: me == null
                                        ? null
                                        : () => _changeCharacter(me!),
                                    style: AppStyles.buttonPositiveOutlined(
                                        isDark),
                                    size: AppStyles.buttonMinHeight,
                                  ),
                                  AppSpacing.w12,
                                  AppSquareIconButton(
                                    icon: Icons.door_front_door_outlined,
                                    isDark: isDark,
                                    tooltip: AppStrings.lobbyGoToSession,
                                    onPressed: _openGameScreen,
                                    style: AppStyles.buttonPositiveOutlined(
                                        isDark),
                                    size: AppStyles.buttonMinHeight,
                                  ),
                                ],
                              )
                            : Row(
                                children: [
                                  Expanded(
                                    child: AppButton(
                                      label: meReady
                                          ? AppStrings.lobbyReadyButton
                                          : AppStrings.lobbyPrepareButton,
                                      icon: Icons.check,
                                      onPressed: () async {
                                        final targetReady = !meReady;
                                        if (targetReady &&
                                            (me?.characterId == null)) {
                                          context.showAppToast(
                                            AppStrings
                                                .lobbyReadyRequiresCharacter,
                                            kind: AppToastKind.error,
                                          );
                                          return;
                                        }
                                        final ok = await context
                                            .read<SessionProvider>()
                                            .setParticipantReady(
                                              sessionId: widget.session.id,
                                              isReady: targetReady,
                                            );
                                        if (!context.mounted) return;
                                        if (!ok) {
                                          context.showAppToast(
                                            context
                                                    .read<SessionProvider>()
                                                    .error ??
                                                AppStrings
                                                    .lobbyReadyUpdateError,
                                            kind: AppToastKind.error,
                                          );
                                          return;
                                        }
                                        if (!context.mounted) return;
                                        await _pushSystemMessage(
                                          AppStrings.lobbyReadyStatusMessage
                                              .replaceAll(
                                                '{username}',
                                                authProvider.user?.username ??
                                                    AppStrings.player,
                                              )
                                              .replaceAll(
                                                '{status}',
                                                targetReady
                                                    ? AppStrings
                                                        .lobbyReadyStatusEnabled
                                                    : AppStrings
                                                        .lobbyReadyStatusDisabled,
                                              ),
                                        );
                                      },
                                      type: meReady
                                          ? AppButtonType.positiveFilled
                                          : AppButtonType.positiveOutlined,
                                      isFullWidth: true,
                                    ),
                                  ),
                                  AppSpacing.w12,
                                  AppSquareIconButton(
                                    icon: Icons.compare_arrows,
                                    isDark: isDark,
                                    tooltip:
                                        AppStrings.lobbyChangeCharacterButton,
                                    onPressed: me == null
                                        ? null
                                        : () => _changeCharacter(me!),
                                    style: AppStyles.buttonPositiveOutlined(
                                        isDark),
                                    size: AppStyles.buttonMinHeight,
                                  ),
                                ],
                              ),
              ),
            )
          : null,
    );
  }

  Future<void> _pushSystemMessage(String text) async {
    try {
      await _chatRepo.sendSystem(
        conversation: ConversationRef.campaign(sessionId: widget.session.id),
        text: text,
      );
    } catch (_) {}
  }
}
