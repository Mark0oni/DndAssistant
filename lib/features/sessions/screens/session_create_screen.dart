import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../providers/session_provider.dart';
import '../../../providers/friend_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/section_toolbar.dart';
import '../../../core/widgets/marquee_text.dart';

class SessionCreateScreen extends StatefulWidget {
  const SessionCreateScreen({super.key});

  @override
  State<SessionCreateScreen> createState() => _SessionCreateScreenState();
}

class _SessionCreateScreenState extends State<SessionCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _allowJoinByCode = false;
  bool _showRoleLevelInChatMessages = true;
  int _maxPlayers = 5;
  final Set<int> _selectedFriends = {};

  @override
  void initState() {
    super.initState();
    // Загружаем друзей при открытии экрана
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FriendProvider>().loadAll();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _createSession() async {
    if (!_formKey.currentState!.validate()) return;

    // Валидация: приватная сессия должна иметь хотя бы одного приглашенного друга
    if (!_allowJoinByCode && _selectedFriends.isEmpty) {
      if (mounted) {
        context.showAppToast(
          AppStrings.privateSessionNeedsFriendInvite,
          kind: AppToastKind.error,
        );
      }
      return;
    }

    final sessionProvider = context.read<SessionProvider>();

    final session = await sessionProvider.createSession(
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      allowJoinByCode: _allowJoinByCode,
      showRoleLevelInChatMessages: _showRoleLevelInChatMessages,
      maxPlayers: _maxPlayers,
    );

    if (session == null) {
      if (mounted) {
        context.showAppToast(
          sessionProvider.error ?? AppStrings.sessionCreationError,
          kind: AppToastKind.error,
        );
      }
      return;
    }

    if (_selectedFriends.isNotEmpty) {
      for (final friendId in _selectedFriends) {
        await sessionProvider.inviteFriend(
          sessionId: session.id,
          friendId: friendId,
        );
      }
    }

    if (session.inviteCode != null && session.inviteCode!.isNotEmpty) {
      await Clipboard.setData(ClipboardData(text: session.inviteCode!));
    }

    if (mounted) {
      AppMessenger.popRouteAndShow(
        context,
        popResult: session,
        message: session.inviteCode != null && session.inviteCode!.isNotEmpty
            ? AppStrings.sessionCreated
            : AppStrings.sessionCreatedSuccess,
        kind: AppToastKind.success,
        visibleDuration: const Duration(seconds: 3),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isDark = context.watch<ThemeProvider>().isDark;
    final textTheme = Theme.of(context).textTheme;
    final sessionProvider = context.watch<SessionProvider>();
    final friendProvider = context.watch<FriendProvider>();
    final friends = friendProvider.friends;

    // Проверка прав доступа
    if (!auth.isMaster) {
      return Scaffold(
        appBar: AppBar(
          title: const MarqueeText(text: AppStrings.unavailable),
        ),
        body: Center(
          child: Padding(
            padding: AppSpacing.dialog,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.block,
                    size: 80, color: AppStyles.textSecondary(isDark)),
                AppSpacing.gap16,
                Text(
                  AppStrings.onlyMastersCanCreate,
                  style: textTheme.titleMedium?.copyWith(
                    color: AppStyles.text(isDark),
                  ),
                  textAlign: TextAlign.center,
                ),
                AppSpacing.gap8,
                Text(
                  AppStrings.onlyMasterCanCreate,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppStyles.textSecondary(isDark),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const MarqueeText(text: AppStrings.createSessionTitle),
        leading: IconButton(
          icon: const Icon(AppStyles.navigationBackIcon),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppStyles.paddingScreen,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Заголовок секции
                SectionToolbar(
                  title: AppStrings.createSessionTitle,
                  subtitle: AppStrings.createSessionSubtitle,
                  icon: Icons.group_add,
                  isDark: isDark,
                ),
                AppStyles.spacingMedium,
                // Основная информация
                AppSurface(
                  isDark: isDark,
                  variant: AppSurfaceVariant.card,
                  padding: AppSpacing.large,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppTextField(
                        controller: _nameController,
                        label: AppStrings.sessionName,
                        hint: AppStrings.enterSessionName,
                        prefixIcon: Icons.title,
                        isDark: isDark,
                        minLines: 1,
                        maxLines: 8,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return AppStrings.enterSessionName;
                          }
                          return null;
                        },
                      ),
                      AppStyles.spacingMedium,
                      AppTextField(
                        controller: _descriptionController,
                        label: AppStrings.sessionDescription,
                        hint: AppStrings.sessionDescriptionHint,
                        prefixIcon: Icons.description,
                        minLines: 2,
                        maxLines: 14,
                        isDark: isDark,
                      ),
                    ],
                  ),
                ),
                AppStyles.spacingMedium,
                // Настройки доступа
                AppSurface(
                  isDark: isDark,
                  variant: AppSurfaceVariant.card,
                  padding: AppSpacing.large,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: AppSpacing.tiny,
                            decoration: BoxDecoration(
                              color: AppStyles.primaryAccent(isDark)
                                  .withOpacity(0.1),
                              borderRadius: AppRadii.largeRadius,
                            ),
                            child: Icon(
                              Icons.vpn_key,
                              color: AppStyles.primaryAccent(isDark),
                              size: 24,
                            ),
                          ),
                          AppSpacing.w12,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppStrings.publicSession,
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppStyles.text(isDark),
                                  ),
                                ),
                                AppSpacing.gap4,
                                Text(
                                  AppStrings.allowJoinByCode,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: AppStyles.textSecondary(isDark),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _allowJoinByCode,
                            onChanged: (value) {
                              setState(() => _allowJoinByCode = value);
                            },
                            activeThumbColor: AppStyles.primaryAccent(isDark),
                          ),
                        ],
                      ),
                      AppStyles.spacingMedium,
                      Row(
                        children: [
                          Container(
                            padding: AppSpacing.tiny,
                            decoration: BoxDecoration(
                              color: AppStyles.primaryAccent(isDark)
                                  .withOpacity(0.1),
                              borderRadius: AppRadii.largeRadius,
                            ),
                            child: Icon(
                              Icons.badge_outlined,
                              color: AppStyles.primaryAccent(isDark),
                              size: 24,
                            ),
                          ),
                          AppSpacing.w12,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppStrings.sessionChatRoleLevelTitle,
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppStyles.text(isDark),
                                  ),
                                ),
                                AppSpacing.gap4,
                                Text(
                                  AppStrings.sessionChatRoleLevelSubtitle,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: AppStyles.textSecondary(isDark),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _showRoleLevelInChatMessages,
                            onChanged: (value) {
                              setState(
                                  () => _showRoleLevelInChatMessages = value);
                            },
                            activeThumbColor: AppStyles.primaryAccent(isDark),
                          ),
                        ],
                      ),
                      AppStyles.spacingMedium,
                      Row(
                        children: [
                          Container(
                            padding: AppSpacing.tiny,
                            decoration: BoxDecoration(
                              color: AppStyles.primaryAccent(isDark)
                                  .withOpacity(0.1),
                              borderRadius: AppRadii.largeRadius,
                            ),
                            child: Icon(
                              Icons.groups_2_outlined,
                              color: AppStyles.primaryAccent(isDark),
                              size: 24,
                            ),
                          ),
                          AppSpacing.w12,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppStrings.sessionMaxPlayersLabel,
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppStyles.text(isDark),
                                  ),
                                ),
                                AppSpacing.gap4,
                                Text(
                                  AppStrings.sessionPlayersCountLabel
                                      .replaceAll('{count}', '$_maxPlayers'),
                                  style: textTheme.bodySmall?.copyWith(
                                    color: AppStyles.textSecondary(isDark),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          activeTrackColor:
                              AppStyles.primaryAccent(isDark),
                          thumbColor: AppStyles.primaryAccent(isDark),
                        ),
                        child: Slider(
                          value: _maxPlayers.toDouble(),
                          min: 1,
                          max: 8,
                          divisions: 7,
                          label: '$_maxPlayers',
                          onChanged: (value) {
                            setState(() => _maxPlayers = value.round());
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                AppStyles.spacingMedium,
                // Пригласить друзей
                SectionToolbar(
                  title: AppStrings.inviteFriends,
                  subtitle: _selectedFriends.isEmpty
                      ? AppStrings.selectFriendsToInvite
                      : AppStrings.friendsInviteListHint,
                  icon: Icons.person_add,
                  isDark: isDark,
                  countBadge: _selectedFriends.isEmpty
                      ? null
                      : '${_selectedFriends.length}',
                ),
                AppStyles.spacingSmall,
                if (friends.isEmpty)
                  AppSurface(
                    isDark: isDark,
                    variant: AppSurfaceVariant.card,
                    padding: AppSpacing.large,
                    child: Column(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: AppStyles.primaryAccent(isDark).withOpacity(
                              isDark ? 0.15 : 0.1,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.people_outline,
                            size: 32,
                            color: AppStyles.primaryAccent(isDark),
                          ),
                        ),
                        AppSpacing.gap16,
                        Text(
                          AppStrings.noFriendsToInvite,
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppStyles.text(isDark),
                          ),
                        ),
                        AppSpacing.gap8,
                        Text(
                          AppStrings.addFriendsToInvite,
                          style: textTheme.bodySmall?.copyWith(
                            color: AppStyles.textSecondary(isDark),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                else
                  AppSurface(
                    isDark: isDark,
                    variant: AppSurfaceVariant.card,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_selectedFriends.isNotEmpty)
                          Container(
                            padding: AppSpacing.medium,
                            decoration: BoxDecoration(
                              color:
                                  AppStyles.primaryAccent(isDark).withOpacity(
                                isDark ? 0.15 : 0.1,
                              ),
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(AppRadii.large),
                                topRight: Radius.circular(AppRadii.large),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  color: AppStyles.primaryAccent(isDark),
                                  size: 20,
                                ),
                                AppSpacing.w8,
                                Text(
                                  '${AppStrings.selected}: ${_selectedFriends.length}',
                                  style: textTheme.labelLarge?.copyWith(
                                    color: AppStyles.primaryAccent(isDark),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const Spacer(),
                                TextButton(
                                  onPressed: () {
                                    setState(() => _selectedFriends.clear());
                                  },
                                  child: Text(
                                    AppStrings.clear,
                                    style: textTheme.labelMedium?.copyWith(
                                      color: AppStyles.primaryAccent(isDark),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        Padding(
                          padding: AppSpacing.symmetricH16V16,
                          child: Container(
                            constraints: const BoxConstraints(maxHeight: 350),
                            child: ListView.builder(
                              shrinkWrap: true,
                              padding: EdgeInsets.zero,
                              itemCount: friends.length,
                              itemBuilder: (context, index) {
                                final friend = friends[index];
                                final friendId = int.tryParse(friend.id) ?? 0;
                                final isSelected =
                                    _selectedFriends.contains(friendId);
                                return _FriendInviteTile(
                                  friend: friend,
                                  isSelected: isSelected,
                                  isDark: isDark,
                                  isLast: index == friends.length - 1,
                                  onTap: () {
                                    setState(() {
                                      if (isSelected) {
                                        _selectedFriends.remove(friendId);
                                      } else {
                                        _selectedFriends.add(friendId);
                                      }
                                    });
                                  },
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                AppStyles.spacingLarge,
                // Предупреждение для приватных сессий
                if (!_allowJoinByCode && _selectedFriends.isEmpty)
                  AppSurface(
                    isDark: isDark,
                    variant: AppSurfaceVariant.card,
                    padding: AppSpacing.medium,
                    child: Row(
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          color: AppStyles.orange(isDark),
                          size: 24,
                        ),
                        AppSpacing.w12,
                        Expanded(
                          child: Text(
                            AppStrings.privateSessionNeedsFriendInvite,
                            style: textTheme.bodySmall?.copyWith(
                              color: AppStyles.orange(isDark),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (!_allowJoinByCode && _selectedFriends.isEmpty)
                  AppStyles.spacingSmall,
                // Кнопка создания
                AppButton(
                  label: AppStrings.createSession,
                  onPressed: (sessionProvider.isLoading ||
                          (!_allowJoinByCode && _selectedFriends.isEmpty))
                      ? null
                      : _createSession,
                  isLoading: sessionProvider.isLoading,
                  isFullWidth: true,
                  icon: Icons.check,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FriendInviteTile extends StatelessWidget {
  final dynamic friend;
  final bool isSelected;
  final bool isDark;
  final bool isLast;
  final VoidCallback onTap;

  const _FriendInviteTile({
    required this.friend,
    required this.isSelected,
    required this.isDark,
    required this.isLast,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: isLast ? EdgeInsets.zero : AppSpacing.padBottom10,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.mediumRadius,
        child: Container(
          padding: AppSpacing.dropdownFieldContent,
          decoration: BoxDecoration(
            borderRadius: AppRadii.mediumRadius,
            border: Border.all(
              color: isSelected
                  ? AppStyles.primaryAccent(isDark)
                  : AppStyles.overlayColor(isDark, 0.08),
              width: isSelected ? 2 : 1,
            ),
            color: isSelected
                ? AppStyles.primaryAccent(isDark)
                    .withOpacity(isDark ? 0.15 : 0.08)
                : Colors.transparent,
          ),
          child: Row(
            children: [
              // Аватар
              Stack(
                children: [
                  _buildAvatar(friend, isDark, textTheme),
                  if (isSelected)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: AppStyles.primaryAccent(isDark),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppStyles.card(isDark),
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.check,
                          size: 12,
                          color: AppStyles.white,
                        ),
                      ),
                    ),
                ],
              ),
              AppSpacing.w12,
              // Информация о друге
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      friend.username,
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: isSelected
                            ? AppStyles.primaryAccent(isDark)
                            : AppStyles.text(isDark),
                      ),
                    ),
                    if (friend.experience != null &&
                        friend.experience!.isNotEmpty) ...[
                      AppSpacing.gap6,
                      Container(
                        padding: AppSpacing.pillBadgeTight,
                        decoration: BoxDecoration(
                          borderRadius: AppRadii.pillRadius,
                          color: AppStyles.primaryAccent(isDark).withOpacity(
                            isDark ? 0.2 : 0.12,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.star,
                              size: 12,
                              color: AppStyles.primaryAccent(isDark),
                            ),
                            AppSpacing.w4,
                            Text(
                              friend.experience!,
                              style: textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppStyles.primaryAccent(isDark),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // Индикатор выбора
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected
                      ? AppStyles.primaryAccent(isDark)
                      : Colors.transparent,
                  border: Border.all(
                    color: isSelected
                        ? AppStyles.primaryAccent(isDark)
                        : AppStyles.textSecondary(isDark),
                    width: 2,
                  ),
                ),
                child: isSelected
                    ? const Icon(
                        Icons.check,
                        size: 16,
                        color: AppStyles.white,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(dynamic friend, bool isDark, TextTheme textTheme) {
    if (friend.avatarUrl != null && friend.avatarUrl!.isNotEmpty) {
      try {
        final base64Data = friend.avatarUrl!.split(',').length > 1
            ? friend.avatarUrl!.split(',')[1]
            : friend.avatarUrl!;
        return CircleAvatar(
          radius: 24,
          backgroundColor: AppStyles.primaryAccent(isDark).withOpacity(
            isDark ? 0.25 : 0.15,
          ),
          backgroundImage: MemoryImage(
            base64Decode(base64Data),
          ),
        );
      } catch (_) {
        // Не удалось декодировать — остаётся аватар по умолчанию ниже
      }
    }

    return CircleAvatar(
      radius: 24,
      backgroundColor: AppStyles.primaryAccent(isDark).withOpacity(
        isDark ? 0.25 : 0.15,
      ),
      child: Text(
        friend.username.isNotEmpty ? friend.username[0].toUpperCase() : '?',
        style: textTheme.titleSmall?.copyWith(
          color: AppStyles.primaryAccent(isDark),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
