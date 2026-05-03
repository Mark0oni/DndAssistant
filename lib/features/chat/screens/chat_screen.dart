import 'package:flutter/material.dart';
import 'package:collection/collection.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_accent_scope.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/error_handler.dart';
import '../../../domain/models/chat/conversation_ref.dart';
import '../../../domain/models/chat/chat_message.dart';
import '../../../domain/models/friend/friend_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/chat_provider.dart';
import '../../../providers/friend_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../providers/character_provider.dart';
import '../../../domain/models/character/character_model.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/marquee_text.dart';
import '../widgets/chat_composer.dart';
import '../widgets/chat_message_bubble.dart';
import '../../characters/screens/character_sheet_screen.dart';
import '../widgets/select_character_for_chat_dialog.dart';

class ChatScreen extends StatefulWidget {
  final ConversationRef conversation;
  final List<int> memberUserIds;
  final String title;

  /// Если задан — уровень в AppBar рядом с ролью
  final int? currentUserLevel;

  /// Если задан — данные бейджа отправителя для своих сообщений (например уровень)
  final Map<String, dynamic>? currentSenderBadgeOverride;

  /// Личный чат: id собеседника (для статуса «онлайн»)
  final int? dmPeerUserId;

  /// Вкладка «Чат» на игровом столе: без AppBar и строка фильтров
  final bool embedInCampaignGameTable;

  /// Акцент берётся из родительского [AppAccentScope], если [embedInCampaignGameTable]
  final bool inheritSessionAccent;

  /// Кампания: не показывать сообщения с [ChatMessage.createdAt] раньше этого момента
  final DateTime? hideCampaignMessagesBefore;

  /// Кампания: id мастера сессии (бейджи мастер/игрок и цвета)
  final int? campaignMasterUserId;

  const ChatScreen({
    super.key,
    required this.conversation,
    required this.memberUserIds,
    required this.title,
    this.currentUserLevel,
    this.currentSenderBadgeOverride,
    this.dmPeerUserId,
    this.embedInCampaignGameTable = false,
    this.inheritSessionAccent = true,
    this.hideCampaignMessagesBefore,
    this.campaignMasterUserId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _scrollController = ScrollController();
  String? _lastSeenMessageId;
  bool _shouldAutoScroll = true;
  ChatProvider? _chatProvider;
  _ChatFilter _filter = _ChatFilter.all;

  @override
  void initState() {
    super.initState();
    // Автопрокрутка только если пользователь у низа списка
    _scrollController.addListener(() {
      if (!_scrollController.hasClients) return;
      final max = _scrollController.position.maxScrollExtent;
      final cur = _scrollController.position.pixels;
      _shouldAutoScroll = (max - cur) <= 180;
    });
  }

  @override
  void dispose() {
    _chatProvider?.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _autoScroll() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  Color _resolveChatAccent(BuildContext context, bool isDark) {
    if (widget.embedInCampaignGameTable &&
        widget.inheritSessionAccent) {
      final scope = AppAccentScope.maybeOf(context);
      if (scope?.accentColor != null) {
        return scope!.accentColor!;
      }
    }
    return AppStyles.dmChatAccent(isDark);
  }

  bool get _useCampaignEmbedLayout =>
      widget.embedInCampaignGameTable &&
      widget.conversation.type == ConversationType.campaign;

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_chatProvider == null) {
      _chatProvider = ChatProvider(
        conversation: widget.conversation,
        memberUserIds: widget.memberUserIds,
        currentUserId: user.id,
        currentUsername: user.username,
        currentAvatarUrl: user.avatarUrl,
        currentSenderBadge: widget.currentSenderBadgeOverride ??
            {
              'roleLabel': user.role,
            },
        enableMuteControls: !widget.embedInCampaignGameTable,
      )..init();
    }

    return ChangeNotifierProvider<ChatProvider>.value(
      value: _chatProvider!,
      child: Consumer<ChatProvider>(
        builder: (context, chat, _) {
          final timelineMessages = _timeFilterCampaign(_applyFilter(chat.messages));
          final newestId =
              timelineMessages.isNotEmpty ? timelineMessages.last.id : null;
          final hasNewMessage =
              newestId != null && newestId != _lastSeenMessageId;
          if (hasNewMessage &&
              (_shouldAutoScroll ||
                  _isNewFromMe(timelineMessages.last, user.id))) {
            _autoScroll();
          }
          _lastSeenMessageId = newestId;

          final showBadges =
              (widget.conversation.type == ConversationType.campaign)
                  ? chat.settings.showRoleLevelInMessages
                  : false;
          final chatAccent = _resolveChatAccent(context, isDark);

          final filteredMessages = timelineMessages;
          final hasPermissionDenied =
              (chat.error ?? '').toLowerCase().contains('permission-denied');
          return AppAccentScope(
            enabled: true,
            accentColor: chatAccent,
            child: Scaffold(
              appBar: _useCampaignEmbedLayout
                  ? null
                  : AppBar(
                      title: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          MarqueeText(
                            text: widget.title,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  color: AppStyles.white,
                                ),
                          ),
                          _SubtitleRow(
                            isDark: isDark,
                            roleLabel: user.role,
                            level: widget.currentUserLevel,
                            dmPeerUserId: widget.dmPeerUserId,
                          ),
                        ],
                      ),
                      actions: [
                        _MuteIconButton(chat: chat),
                      ],
                    ),
              body: Column(
                children: [
                  if (!kReleaseMode && hasPermissionDenied)
                    _AuthDebugPanel(
                      data: chat.authDebugSnapshot ??
                          {
                            'expectedUserId': '${user.id}',
                            'conversationId': widget.conversation.id,
                            'memberUserIds': widget.memberUserIds.join(','),
                          },
                      onRefresh: () => chat.refreshAuthDebugSnapshot(),
                      onForceReauth: () => chat.forceReauth(),
                    ),
                  if (widget.conversation.type == ConversationType.campaign &&
                      _useCampaignEmbedLayout)
                    Padding(
                      padding: AppSpacing.horizontalMedium.add(
                        const EdgeInsets.only(top: 8, bottom: 4),
                      ),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildFilterChip(
                              AppStrings.chatFilterAll,
                              _ChatFilter.all,
                            ),
                            _buildFilterChip(
                              AppStrings.chatFilterChat,
                              _ChatFilter.chatOnly,
                            ),
                            _buildFilterChip(
                              AppStrings.chatFilterSystem,
                              _ChatFilter.systemOnly,
                            ),
                            _buildFilterChip(
                              AppStrings.chatFilterDice,
                              _ChatFilter.diceOnly,
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (widget.conversation.type == ConversationType.campaign &&
                      !_useCampaignEmbedLayout)
                    Padding(
                      padding: AppSpacing.horizontalMedium,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildFilterChip(
                                AppStrings.chatFilterAll, _ChatFilter.all),
                            _buildFilterChip(AppStrings.chatFilterChat,
                                _ChatFilter.chatOnly),
                            _buildFilterChip(
                              AppStrings.chatFilterSystem,
                              _ChatFilter.systemOnly,
                            ),
                            _buildFilterChip(AppStrings.chatFilterDice,
                                _ChatFilter.diceOnly),
                          ],
                        ),
                      ),
                    ),
                  Expanded(
                    child: (chat.isLoading && chat.messages.isEmpty)
                        ? const Center(child: CircularProgressIndicator())
                        : (chat.hasError && chat.messages.isEmpty)
                            ? Center(
                                child: Padding(
                                  padding: AppStyles.paddingScreen,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        chat.error ?? AppStrings.error,
                                        textAlign: TextAlign.center,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: AppStyles.error,
                                            ),
                                      ),
                                      AppSpacing.gap12,
                                      AppButton(
                                        label: AppStrings.retry,
                                        onPressed: () => chat.init(),
                                        size: AppButtonSize.compact,
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : filteredMessages.isEmpty
                                ? Center(
                                    child: Text(
                                      AppStrings.chatNoMessagesYet,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color:
                                                AppStyles.textSecondary(isDark),
                                          ),
                                    ),
                                  )
                                : ListView.builder(
                                    controller: _scrollController,
                                    padding: AppStyles.paddingSmall,
                                    itemCount: filteredMessages.length,
                                    itemBuilder: (context, index) {
                                      final m = filteredMessages[index];
                                      final authUid = FirebaseAuth
                                          .instance.currentUser?.uid;
                                      final isMine = (m.senderUserId != null &&
                                              m.senderUserId == user.id) ||
                                          (authUid != null &&
                                              authUid.isNotEmpty &&
                                              m.senderUid == authUid) ||
                                          (m.senderUid == 'u_${user.id}');
                                      return ChatMessageBubble(
                                        message: m,
                                        isDark: isDark,
                                        showBadge: showBadges,
                                        isMine: isMine,
                                        campaignMasterUserId:
                                            widget.campaignMasterUserId,
                                        receipt: isMine
                                            ? chat.receiptForMessage(m)
                                            : null,
                                        showSenderName:
                                            widget.conversation.type ==
                                                    ConversationType.campaign
                                                ? !isMine
                                                : false,
                                        onRetry: () => chat.retryFailed(m),
                                        onOpenCharacter: () async {
                                          final raw = m.payload['character'];
                                          final character = raw is Map
                                              ? raw.cast<String, dynamic>()
                                              : <String, dynamic>{};
                                          final id = character['id'];
                                          final characterId = (id is num)
                                              ? id.toInt()
                                              : (id is String
                                                  ? int.tryParse(id)
                                                  : null);
                                          try {
                                            final auth =
                                                context.read<AuthProvider>();
                                            final currentUserId = auth.userId;
                                            final cp = context
                                                .read<CharacterProvider>();
                                            final fromSnapshot =
                                                _characterFromChatSnapshot(
                                                    character);
                                            final isSender = currentUserId !=
                                                    null &&
                                                m.senderUserId != null &&
                                                m.senderUserId == currentUserId;
                                            final loaded = characterId == null
                                                ? null
                                                : await cp.getById(
                                                      characterId,
                                                      expectedCharacterOwnerUserId:
                                                          m.senderUserId,
                                                    );
                                            if (!context.mounted) return;
                                            // Жесткое правило:
                                            // редактирование доступно только автору сообщения,
                                            // когда senderUserId явно совпадает с текущим пользователем

                                            if (isSender) {
                                              if (loaded == null) {
                                                context.showAppToast(
                                                  AppStrings
                                                      .chatOpenCharacterEditFailed,
                                                  kind: AppToastKind.error,
                                                );
                                                return;
                                              }
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      CharacterSheetScreen(
                                                    character: loaded,
                                                    readOnly: false,
                                                  ),
                                                ),
                                              );
                                            } else {
                                              final readonlyCharacter =
                                                  loaded ?? fromSnapshot;
                                              if (readonlyCharacter == null) {
                                                context.showAppToast(
                                                  AppStrings
                                                      .chatOpenCharacterSheetFailed,
                                                  kind: AppToastKind.error,
                                                );
                                                return;
                                              }
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      CharacterSheetScreen(
                                                    character:
                                                        readonlyCharacter,
                                                    readOnly: true,
                                                  ),
                                                ),
                                              );
                                            }
                                          } catch (e) {
                                            if (!context.mounted) return;
                                            context.showAppToast(
                                              ErrorHandler.message(e),
                                              kind: AppToastKind.error,
                                            );
                                          }
                                        },
                                      );
                                    },
                                  ),
                  ),
                  if (chat.hasError && chat.messages.isNotEmpty)
                    Container(
                      width: double.infinity,
                      color: AppStyles.error.withOpacity(0.08),
                      padding: AppSpacing.symmetricH12V8,
                      child: Text(
                        chat.error ?? AppStrings.error,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppStyles.error,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ChatComposer(
                    isDark: isDark,
                    enabled: !chat.isLoading && !chat.isReauthInProgress,
                    onSend: (text) async {
                      await chat.sendText(text);
                      if (chat.error != null && context.mounted) {
                        context.showAppToast(chat.error!,
                            kind: AppToastKind.error);
                        chat.clearError();
                      }
                    },
                    onSendCharacterSheet: () async {
                      final cp = context.read<CharacterProvider>();
                      if (cp.characters.isEmpty) {
                        try {
                          await cp.loadAll();
                        } catch (_) {}
                      }
                      final character = await _pickCharacterForShare(
                        context,
                        cp.characters,
                      );
                      if (character == null) {
                        return;
                      }
                      await chat.sendCharacterSheet({
                        'id': character.id,
                        'name': character.name,
                        'class': character.characterClass,
                        'level': character.level,
                        'armorClass': character.armorClass,
                        'maxHp': character.maxHp,
                        'currentHp': character.currentHp,
                      });
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  List<ChatMessage> _applyFilter(List<ChatMessage> source) {
    switch (_filter) {
      case _ChatFilter.all:
        return source;
      case _ChatFilter.chatOnly:
        return source
            .where((m) =>
                m.kind == ChatMessageKind.text ||
                m.kind == ChatMessageKind.characterSheet)
            .toList();
      case _ChatFilter.systemOnly:
        return source.where((m) => m.kind == ChatMessageKind.system).toList();
      case _ChatFilter.diceOnly:
        return source.where((m) => m.kind == ChatMessageKind.dice).toList();
    }
  }

  List<ChatMessage> _timeFilterCampaign(List<ChatMessage> source) {
    final cutoff = widget.hideCampaignMessagesBefore;
    if (cutoff == null ||
        widget.conversation.type != ConversationType.campaign) {
      return source;
    }
    return source.where((m) => !m.createdAt.isBefore(cutoff)).toList();
  }

  Widget _buildFilterChip(String label, _ChatFilter filter) {
    final selected = _filter == filter;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: SizedBox(
        height: 34,
        child: AppButton(
          label: label,
          onPressed: () => setState(() => _filter = filter),
          type: selected
              ? AppButtonType.primary
              : AppButtonType.secondaryOutlined,
          size: AppButtonSize.compact,
          paddingOverride: AppSpacing.pillBadgeTight,
        ),
      ),
    );
  }
}

/// Кнопка mute уведомлений чата (в AppBar или в строке с фильтрами)
class _MuteIconButton extends StatelessWidget {
  final ChatProvider chat;

  const _MuteIconButton({required this.chat});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: chat.muted
          ? AppStrings.chatEnableNotifications
          : AppStrings.chatDisableNotifications,
      icon: Icon(chat.muted ? Icons.notifications_off : Icons.notifications),
      onPressed: chat.isMuteUpdating ? null : () => chat.toggleMuted(),
    );
  }
}

class _AuthDebugPanel extends StatelessWidget {
  final Map<String, String>? data;
  final VoidCallback onRefresh;
  final VoidCallback onForceReauth;

  const _AuthDebugPanel({
    required this.data,
    required this.onRefresh,
    required this.onForceReauth,
  });

  @override
  Widget build(BuildContext context) {
    final map = data ?? const <String, String>{};
    final extraEntries = map.entries.where((e) {
      return e.key != 'firebaseUid' &&
          e.key != 'tokenUserId' &&
          e.key != 'expectedUserId' &&
          e.key != 'conversationId' &&
          e.key != 'memberUserIds';
    }).toList(growable: false);
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Auth debug (permission-denied)',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text('firebaseUid: ${map['firebaseUid'] ?? '<unknown>'}'),
          Text('tokenUserId: ${map['tokenUserId'] ?? '<unknown>'}'),
          Text('expectedUserId: ${map['expectedUserId'] ?? '<unknown>'}'),
          Text('conversationId: ${map['conversationId'] ?? '<unknown>'}'),
          Text('memberUserIds: ${map['memberUserIds'] ?? '<unknown>'}'),
          for (final entry in extraEntries)
            Text('${entry.key}: ${entry.value}'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton(
                onPressed: onRefresh,
                child: const Text('Refresh debug'),
              ),
              FilledButton(
                onPressed: onForceReauth,
                child: const Text('Force re-auth'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

enum _ChatFilter { all, chatOnly, systemOnly, diceOnly }

Future<Character?> _pickCharacterForShare(
  BuildContext context,
  List<Character> characters,
) async {
  if (characters.isEmpty) {
    context.showAppToast(AppStrings.chatNoCharacterToSend,
        kind: AppToastKind.error);
    return null;
  }

  final favorite = characters.firstWhereOrNull((c) => c.isFavorite);
  final selected = await SelectCharacterForChatDialog.show(
    context,
    isDark: Theme.of(context).brightness == Brightness.dark,
    characters: characters,
    initial: favorite ?? characters.first,
  );
  return selected;
}

bool _isNewFromMe(ChatMessage m, int myId) {
  final authUid = FirebaseAuth.instance.currentUser?.uid;
  if (m.senderUserId != null) return m.senderUserId == myId;
  if (authUid != null && authUid.isNotEmpty) return m.senderUid == authUid;
  return m.senderUid == 'u_$myId';
}

class _SubtitleRow extends StatelessWidget {
  final bool isDark;
  final String roleLabel;
  final int? level;
  final int? dmPeerUserId;

  const _SubtitleRow({
    required this.isDark,
    required this.roleLabel,
    required this.level,
    required this.dmPeerUserId,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final levelSuffix =
        (level == null) ? '' : ' • ${AppStrings.chatLevelShortLabel} $level';

    Friend? peer;
    if (dmPeerUserId != null) {
      final friends = context.watch<FriendProvider>().friends;
      peer =
          friends.firstWhereOrNull((f) => _parseFriendId(f.id) == dmPeerUserId);
    }

    if (peer == null) {
      return Text(
        '$roleLabel$levelSuffix',
        style: textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: AppStyles.white,
        ),
      );
    }

    final presence = peer.presence;
    final statusColor = switch (presence) {
      FriendPresence.online => AppStyles.success(isDark),
      FriendPresence.away => AppStyles.warning(isDark),
      FriendPresence.offline => AppStyles.white.withOpacity(0.75),
    };
    final statusText = switch (presence) {
      FriendPresence.online => AppStrings.online,
      FriendPresence.away => AppStrings.away,
      FriendPresence.offline => AppStrings.offline,
    };

    return Row(
      children: [
        Text(
          '$roleLabel$levelSuffix',
          style: textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppStyles.white,
          ),
        ),
        AppSpacing.w12,
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: statusColor,
            shape: BoxShape.circle,
          ),
        ),
        AppSpacing.w6,
        Text(
          statusText,
          style: textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: statusColor,
          ),
        ),
      ],
    );
  }
}

int? _parseFriendId(String raw) {
  final v = int.tryParse(raw.trim());
  if (v != null) return v;
  final parts =
      raw.split('_').map((p) => int.tryParse(p)).whereType<int>().toList();
  if (parts.isEmpty) return null;
  return parts.last;
}

Character? _characterFromChatSnapshot(Map<String, dynamic> map) {
  if (map.isEmpty) return null;

  int _toInt(dynamic v, int fallback) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v.trim()) ?? fallback;
    return fallback;
  }

  return Character(
    id: map['id'] is num ? (map['id'] as num).toInt() : null,
    name: (map['name'] ?? AppStrings.character).toString(),
    level: _toInt(map['level'], 1).clamp(1, 20),
    race: (map['race'] ?? AppStrings.humanRaceDefault).toString(),
    characterClass: (map['class'] ??
            map['characterClass'] ??
            AppStrings.fighterClassDefault)
        .toString(),
    background: (map['background'] ?? AppStrings.dash).toString(),
    alignment: (map['alignment'] ?? AppStrings.dash).toString(),
    abilityScores: const {
      'str': 10,
      'dex': 10,
      'con': 10,
      'int': 10,
      'wis': 10,
      'cha': 10,
    },
    maxHp: _toInt(map['maxHp'], 10),
    currentHp: _toInt(map['currentHp'], _toInt(map['maxHp'], 10)),
    armorClass: _toInt(map['armorClass'], 10),
    speed: _toInt(map['speed'], 30),
  );
}
