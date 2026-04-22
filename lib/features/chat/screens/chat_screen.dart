import 'dart:async';

import 'package:flutter/material.dart';
import 'package:collection/collection.dart';
import 'package:provider/provider.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../core/constants/app_strings.dart';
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
import '../widgets/chat_composer.dart';
import '../widgets/chat_message_bubble.dart';
import '../../characters/screens/character_sheet_screen.dart';
import '../widgets/select_character_for_chat_dialog.dart';

class ChatScreen extends StatefulWidget {
  final ConversationRef conversation;
  final List<int> memberUserIds;
  final String title;

  /// Если задан — уровень в AppBar рядом с ролью.
  final int? currentUserLevel;

  /// Если задан — данные бейджа отправителя для своих сообщений (например уровень).
  final Map<String, dynamic>? currentSenderBadgeOverride;

  /// Личный чат: id собеседника (для статуса «онлайн»).
  final int? dmPeerUserId;

  const ChatScreen({
    super.key,
    required this.conversation,
    required this.memberUserIds,
    required this.title,
    this.currentUserLevel,
    this.currentSenderBadgeOverride,
    this.dmPeerUserId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _scrollController = ScrollController();
  String? _lastSeenMessageId;
  bool _shouldAutoScroll = true;
  ChatProvider? _chatProvider;
  Timer? _dmPresenceRefreshTimer;

  @override
  void initState() {
    super.initState();
    // Автопрокрутка только если пользователь у низа списка.
    _scrollController.addListener(() {
      if (!_scrollController.hasClients) return;
      final max = _scrollController.position.maxScrollExtent;
      final cur = _scrollController.position.pixels;
      _shouldAutoScroll = (max - cur) <= 180;
    });

    // ЛС открыт из пуша/deeplink — обновляем список друзей для актуального presence.
    if (widget.dmPeerUserId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        try {
          context.read<FriendProvider>().loadAll(showLoading: false, force: true);
        } catch (_) {}
      });
      _dmPresenceRefreshTimer = Timer.periodic(
        const Duration(seconds: 45),
        (_) {
          if (!mounted) return;
          context.read<FriendProvider>().ensureFresh(
                maxAge: const Duration(seconds: 5),
              );
        },
      );
    }
  }

  @override
  void dispose() {
    _dmPresenceRefreshTimer?.cancel();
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
      )..init();
    }

    return ChangeNotifierProvider<ChatProvider>.value(
      value: _chatProvider!,
      child: Consumer<ChatProvider>(
        builder: (context, chat, _) {
          final newestId =
              chat.messages.isNotEmpty ? chat.messages.last.id : null;
          final hasNewMessage =
              newestId != null && newestId != _lastSeenMessageId;
          if (hasNewMessage &&
              (_shouldAutoScroll ||
                  _isNewFromMe(chat.messages.last, user.id))) {
            _autoScroll();
          }
          _lastSeenMessageId = newestId;

          final showBadges =
              (widget.conversation.type == ConversationType.campaign)
                  ? chat.settings.showRoleLevelInMessages
                  : false;

          return Scaffold(
            appBar: AppBar(
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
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
                IconButton(
                  tooltip: chat.muted
                      ? 'Включить уведомления'
                      : 'Выключить уведомления',
                  icon: Icon(chat.muted
                      ? Icons.notifications_off
                      : Icons.notifications),
                  onPressed: () => chat.toggleMuted(),
                ),
              ],
            ),
            body: Column(
              children: [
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
                                ElevatedButton(
                                  onPressed: () => chat.init(),
                                  child: Text(AppStrings.retry),
                                ),
                              ],
                            ),
                          ),
                        )
                      : chat.messages.isEmpty
                      ? Center(
                          child: Text(
                            'Сообщений пока нет',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppStyles.textSecondary(isDark),
                                    ),
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: AppStyles.paddingSmall,
                          itemCount: chat.messages.length,
                          itemBuilder: (context, index) {
                            final m = chat.messages[index];
                            final isMine = (m.senderUserId != null &&
                                    m.senderUserId == user.id) ||
                                (m.senderUid == 'u_${user.id}');
                            return ChatMessageBubble(
                              message: m,
                              isDark: isDark,
                              showBadge: showBadges,
                              isMine: isMine,
                              receipt:
                                  isMine ? chat.receiptForMessage(m) : null,
                              showSenderName: widget.conversation.type ==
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
                                    : (id is String ? int.tryParse(id) : null);
                                try {
                                  final auth = context.read<AuthProvider>();
                                  final currentUserId = auth.userId;
                                  final cp = context.read<CharacterProvider>();
                                  final fromSnapshot =
                                      _characterFromChatSnapshot(character);
                                  final loaded = characterId == null
                                      ? null
                                      : await cp.getById(characterId);
                                  if (!context.mounted) return;
                                  // Жесткое правило:
                                  // редактирование доступно только автору сообщения,
                                  // когда senderUserId явно совпадает с текущим пользователем.
                                  final isSender = currentUserId != null &&
                                      m.senderUserId != null &&
                                      m.senderUserId == currentUserId;

                                  if (isSender) {
                                    if (loaded == null) {
                                      context.showAppToast(
                                        'Не удалось открыть персонажа для редактирования',
                                        kind: AppToastKind.error,
                                      );
                                      return;
                                    }
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => CharacterSheetScreen(
                                          character: loaded,
                                          readOnly: false,
                                        ),
                                      ),
                                    );
                                  } else {
                                    final readonlyCharacter = loaded ?? fromSnapshot;
                                    if (readonlyCharacter == null) {
                                      context.showAppToast(
                                        'Не удалось открыть лист персонажа',
                                        kind: AppToastKind.error,
                                      );
                                      return;
                                    }
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => CharacterSheetScreen(
                                          character: readonlyCharacter,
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
          );
        },
      ),
    );
  }
}

Future<Character?> _pickCharacterForShare(
  BuildContext context,
  List<Character> characters,
) async {
  if (characters.isEmpty) {
    context.showAppToast('Нет персонажа для отправки',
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
  if (m.senderUserId != null) return m.senderUserId == myId;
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
    final levelSuffix = (level == null) ? '' : ' • ур. $level';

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
      FriendPresence.online => AppStyles.success,
      FriendPresence.away => AppStyles.warning,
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
    name: (map['name'] ?? 'Персонаж').toString(),
    level: _toInt(map['level'], 1).clamp(1, 20),
    race: (map['race'] ?? 'Человек').toString(),
    characterClass:
        (map['class'] ?? map['characterClass'] ?? 'Воин').toString(),
    background: (map['background'] ?? '—').toString(),
    alignment: (map['alignment'] ?? '—').toString(),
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
