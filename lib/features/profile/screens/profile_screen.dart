import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/character_provider.dart';
import '../../../providers/friend_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_accent_scope.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../domain/models/friend/friend_request_status_model.dart';
import '../../characters/screens/character_create_edit_screen.dart';
import '../../main/screens/setting_screen.dart';
import '../widgets/user_profile_card.dart';
import '../widgets/characters_detail_card.dart';
import '../widgets/add_friend_dialog.dart';
import '../../friends/widgets/friends_list_card.dart';
import '../widgets/incoming_requests_card.dart';
import '../widgets/outgoing_requests_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CharacterProvider>().loadAll();
      context.read<FriendProvider>().ensureFresh();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _showAddFriendDialog(bool isDark) {
    showDialog(
      context: context,
      builder: (dialogContext) => AddFriendDialog(
        isDark: isDark,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    final auth = context.watch<AuthProvider>();
    final friendsCount = context.select<FriendProvider, int>(
      (p) => p.friends.length,
    );
    final charactersCount = context.select<CharacterProvider, int>(
      (p) => p.characters.length,
    );
    final isMaster = auth.isMaster;

    return AppAccentScope(
      accentColor: const Color(0xFF1FC7B6),
      child: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: AppStyles.paddingScreen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              UserProfileCard(
                isDark: isDark,
                username: auth.user?.username ?? '',
                userId: auth.userId,
                role: auth.user?.role ?? AppStrings.player,
                roles: auth.user?.roles ?? [],
                experience: auth.user?.experience,
                isMaster: isMaster,
                allowEdit: false,
                allowAvatarEdit: true,
                friendsCount: friendsCount,
                charactersCount: charactersCount,
              ),
              AppSpacing.gap12,
              AppSurface(
                isDark: isDark,
                variant: AppSurfaceVariant.card,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  );
                },
                padding: AppSpacing.symmetricH20V12,
                child: Row(
                  children: [
                    Icon(
                      Icons.settings_outlined,
                      color: AppStyles.primaryAccent(isDark),
                    ),
                    AppSpacing.w12,
                    Expanded(
                      child: Text(
                        AppStrings.settings,
                        style: AppStyles.body(isDark).copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: AppStyles.textSecondary(isDark),
                    ),
                  ],
                ),
              ),
              AppSpacing.gap20,
              CharactersDetailCard(
                isDark: isDark,
                onAddCharacter: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CharacterCreateEditScreen(),
                    ),
                  );
                },
              ),
              AppSpacing.gap20,
              FriendsListCard(
                isDark: isDark,
                onAddFriend: () => _showAddFriendDialog(isDark),
              ),
              Consumer<FriendProvider>(
                builder: (context, friendProvider, _) {
                  final hasPartialError =
                      friendProvider.friendsPartialError != null ||
                          friendProvider.incomingPartialError != null ||
                          friendProvider.outgoingPartialError != null;
                  if (!hasPartialError) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppStyles.warning(isDark)
                            .withValues(alpha: isDark ? 0.18 : 0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppStyles.warning(isDark)
                              .withValues(alpha: 0.35),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        AppStrings.partialDataWarning,
                        style: AppStyles.bodySmall(isDark).copyWith(
                          color: AppStyles.warning(isDark),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                },
              ),
              Consumer<FriendProvider>(
                builder: (context, friendProvider, _) {
                  final pendingIncoming = friendProvider.incomingRequests
                      .where((r) => r.status == FriendRequestStatus.pending)
                      .toList();
                  final pendingOutgoing = friendProvider.outgoingRequests
                      .where((r) => r.status == FriendRequestStatus.pending)
                      .toList();

                  final hasIncoming = pendingIncoming.isNotEmpty;
                  final hasOutgoing = pendingOutgoing.isNotEmpty;

                  if (!hasIncoming && !hasOutgoing) {
                    return const SizedBox.shrink();
                  }

                  return Column(
                    children: [
                      if (hasIncoming) ...[
                        AppSpacing.gap20,
                        IncomingRequestsCard(
                          isDark: isDark,
                          requests: pendingIncoming,
                        ),
                      ],
                      if (hasOutgoing) ...[
                        AppSpacing.gap20,
                        OutgoingRequestsCard(
                          isDark: isDark,
                          requests: pendingOutgoing,
                        ),
                      ],
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
