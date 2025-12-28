import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../providers/session_provider.dart';
import '../../../providers/friend_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../core/widgets/widgets.dart';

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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Приватная сессия должна иметь хотя бы одного приглашенного друга',
            ),
            backgroundColor: AppStyles.error,
          ),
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
    );

    if (session == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              sessionProvider.error ?? AppStrings.sessionCreationError,
            ),
            backgroundColor: AppStyles.error,
          ),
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
      Navigator.of(context).pop(session);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            session.inviteCode != null && session.inviteCode!.isNotEmpty
                ? AppStrings.sessionCreated
                : AppStrings.sessionCreatedSuccess,
          ),
          backgroundColor: AppStyles.success,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isDark = context.watch<ThemeProvider>().isDark;
    final sessionProvider = context.watch<SessionProvider>();
    final friendProvider = context.watch<FriendProvider>();
    final friends = friendProvider.friends;

    // Проверка прав доступа
    if (!auth.isMaster) {
      return Scaffold(
        appBar: AppBar(title: const Text(AppStrings.unavailable)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.block,
                    size: 80, color: AppStyles.textSecondary(isDark)),
                const SizedBox(height: 16),
                Text(
                  AppStrings.onlyMastersCanCreate,
                  style: AppStyles.titleMedium(isDark),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  AppStrings.onlyMasterCanCreate,
                  style: AppStyles.body(isDark),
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
        title: const Text(
          AppStrings.createSessionTitle,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: AppStyles.white,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        iconTheme: const IconThemeData(color: AppStyles.white),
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
                SectionHeader(
                  title: AppStrings.createSessionTitle,
                  subtitle: AppStrings.createSessionSubtitle,
                  icon: Icons.group_add,
                  isDark: isDark,
                ),
                AppStyles.spacingMedium,
                // Основная информация
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppTextField(
                          controller: _nameController,
                          label: AppStrings.sessionName,
                          hint: AppStrings.enterSessionName,
                          prefixIcon: Icons.title,
                          isDark: isDark,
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
                          maxLines: 4,
                          isDark: isDark,
                        ),
                      ],
                    ),
                  ),
                ),
                AppStyles.spacingMedium,
                // Настройки доступа
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppStyles.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(28),
                              ),
                              child: const Icon(
                                Icons.vpn_key,
                                color: AppStyles.primary,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppStrings.publicSession,
                                    style: AppStyles.body(isDark).copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    AppStrings.allowJoinByCode,
                                    style: AppStyles.bodySmall(isDark),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: _allowJoinByCode,
                              onChanged: (value) {
                                setState(() => _allowJoinByCode = value);
                              },
                              activeColor: AppStyles.primary,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                AppStyles.spacingMedium,
                // Пригласить друзей
                SectionHeader(
                  title: AppStrings.inviteFriends,
                  subtitle: _selectedFriends.isEmpty
                      ? AppStrings.selectFriendsToInvite
                      : '${AppStrings.selected}: ${_selectedFriends.length} ${_selectedFriends.length == 1 ? AppStrings.friendSingular : _selectedFriends.length < 5 ? AppStrings.friends2 : AppStrings.friends5}',
                  icon: Icons.person_add,
                  isDark: isDark,
                ),
                AppStyles.spacingSmall,
                if (friends.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: AppStyles.primary.withOpacity(
                                isDark ? 0.15 : 0.1,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.people_outline,
                              size: 32,
                              color: AppStyles.primary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            AppStrings.noFriendsToInvite,
                            style: AppStyles.body(isDark).copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            AppStrings.addFriendsToInvite,
                            style: AppStyles.bodySmall(isDark),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_selectedFriends.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppStyles.primary.withOpacity(
                                isDark ? 0.15 : 0.1,
                              ),
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(20),
                                topRight: Radius.circular(20),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.check_circle,
                                  color: AppStyles.primary,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${AppStrings.selected}: ${_selectedFriends.length}',
                                  style: const TextStyle(
                                    color: AppStyles.primary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                                const Spacer(),
                                TextButton(
                                  onPressed: () {
                                    setState(() => _selectedFriends.clear());
                                  },
                                  child: const Text(
                                    AppStrings.clear,
                                    style: TextStyle(
                                      color: AppStyles.primary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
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
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            color: AppStyles.orange,
                            size: 24,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Для приватной сессии необходимо пригласить хотя бы одного друга',
                              style: AppStyles.bodySmall(isDark).copyWith(
                                color: AppStyles.orange,
                              ),
                            ),
                          ),
                        ],
                      ),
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
    return Padding(
      padding: EdgeInsets.only(
        bottom: isLast ? 0 : 10,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isSelected
                  ? AppStyles.primary
                  : AppStyles.overlayColor(isDark, 0.08),
              width: isSelected ? 2 : 1,
            ),
            color: isSelected
                ? AppStyles.primary.withOpacity(isDark ? 0.15 : 0.08)
                : Colors.transparent,
          ),
          child: Row(
            children: [
              // Аватар
              Stack(
                children: [
                  _buildAvatar(friend, isDark),
                  if (isSelected)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: AppStyles.primary,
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
              const SizedBox(width: 12),
              // Информация о друге
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      friend.username,
                      style: AppStyles.body(isDark).copyWith(
                        fontWeight: FontWeight.w800,
                        color: isSelected ? AppStyles.primary : null,
                      ),
                    ),
                    if (friend.experience != null &&
                        friend.experience!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          color: AppStyles.primary.withOpacity(
                            isDark ? 0.2 : 0.12,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star,
                              size: 12,
                              color: AppStyles.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              friend.experience!,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppStyles.primary,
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
                  color: isSelected ? AppStyles.primary : Colors.transparent,
                  border: Border.all(
                    color: isSelected
                        ? AppStyles.primary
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

  Widget _buildAvatar(dynamic friend, bool isDark) {
    if (friend.avatarUrl != null && friend.avatarUrl!.isNotEmpty) {
      try {
        final base64Data = friend.avatarUrl!.split(',').length > 1
            ? friend.avatarUrl!.split(',')[1]
            : friend.avatarUrl!;
        return CircleAvatar(
          radius: 24,
          backgroundColor: AppStyles.primary.withOpacity(
            isDark ? 0.25 : 0.15,
          ),
          backgroundImage: MemoryImage(
            base64Decode(base64Data),
          ),
        );
      } catch (_) {
        // Fallback to default avatar
      }
    }

    return CircleAvatar(
      radius: 24,
      backgroundColor: AppStyles.primary.withOpacity(
        isDark ? 0.25 : 0.15,
      ),
      child: Text(
        friend.username.isNotEmpty ? friend.username[0].toUpperCase() : '?',
        style: const TextStyle(
          color: AppStyles.primary,
          fontWeight: FontWeight.w700,
          fontSize: 18,
        ),
      ),
    );
  }
}
