import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/character_provider.dart';
import '../../../providers/friend_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/fantasy_decorations.dart';
import '../../../domain/models/friend/friend_model.dart';
import '../../../features/characters/screens/character_create_edit_screen.dart';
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
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CharacterProvider>().loadAll();
      context.read<FriendProvider>().loadAll();
    });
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
    final isMaster = auth.isMaster;
    final isPlayer = auth.isPlayer;

    return SafeArea(
      child: SingleChildScrollView(
        padding: AppStyles.paddingScreen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeader(
              title: AppStrings.profile,
              subtitle: AppStrings.profileSubtitle,
              icon: Icons.person,
              isDark: isDark,
            ),
            const SizedBox(height: 12),
            UserProfileCard(
              isDark: isDark,
              username: auth.user?.username ?? '',
              userId: auth.userId,
              role: auth.user?.role ?? AppStrings.player,
              roles: auth.user?.roles ?? [],
              experience: auth.user?.experience,
              isMaster: isMaster,
            ),
            if (isPlayer) ...[
              const SizedBox(height: 20),
              SectionHeader(
                title: AppStrings.characters,
                subtitle: AppStrings.charactersSubtitle,
                icon: Icons.people,
                isDark: isDark,
                trailing: FantasyIconButton(
                  icon: Icons.add,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CharacterCreateEditScreen(),
                      ),
                    );
                  },
                  tooltip: AppStrings.addTooltip,
                  isDark: isDark,
                ),
              ),
              const SizedBox(height: 12),
              CharactersDetailCard(isDark: isDark),
            ],
            const SizedBox(height: 20),
            SectionHeader(
              title: AppStrings.friends,
              subtitle: AppStrings.friendsSubtitle,
              icon: Icons.people,
              isDark: isDark,
              trailing: FantasyIconButton(
                icon: Icons.add,
                onPressed: () => _showAddFriendDialog(isDark),
                tooltip: AppStrings.addFriend,
                isDark: isDark,
              ),
            ),
            const SizedBox(height: 12),
            FriendsListCard(isDark: isDark),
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
                      const SizedBox(height: 20),
                      IncomingRequestsCard(
                        isDark: isDark,
                        requests: pendingIncoming,
                      ),
                    ],
                    if (hasOutgoing) ...[
                      const SizedBox(height: 20),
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
    );
  }
}
