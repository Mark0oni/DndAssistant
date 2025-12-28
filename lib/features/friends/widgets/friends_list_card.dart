import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/friend_provider.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/fantasy_decorations.dart';
import '../../../core/widgets/empty_state.dart';
import 'friend_tile.dart';

/// Карточка со списком друзей
class FriendsListCard extends StatelessWidget {
  final bool isDark;

  const FriendsListCard({
    super.key,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<FriendProvider>(
      builder: (context, provider, child) {
        final friends = provider.friends;

        if (friends.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FantasyCard(
                isDark: isDark,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppStyles.primary.withOpacity(isDark ? 0.3 : 0.2),
                              AppStyles.primary.withOpacity(isDark ? 0.2 : 0.12),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppStyles.primary.withOpacity(0.3),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppStyles.primary.withOpacity(0.2),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(Icons.people,
                            color: AppStyles.primary, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          AppStrings.friends,
                          style: AppStyles.titleMedium(isDark).copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: AppStyles.primary,
                            shadows: [
                              Shadow(
                                color: AppStyles.primary.withOpacity(0.3),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppStyles.primary.withOpacity(isDark ? 0.3 : 0.2),
                              AppStyles.primary.withOpacity(isDark ? 0.2 : 0.12),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: AppStyles.primary.withOpacity(0.4),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppStyles.primary.withOpacity(0.2),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          '${friends.length}',
                          style: TextStyle(
                            color: AppStyles.primary,
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                            shadows: [
                              Shadow(
                                color: AppStyles.primary.withOpacity(0.3),
                                blurRadius: 2,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              EmptyState(
                icon: Icons.people_outline,
                title: AppStrings.noFriends,
                subtitle: AppStrings.addFriend,
                isDark: isDark,
                padding: EdgeInsets.zero,
              ),
            ],
          );
        }

        return FantasyCard(
          isDark: isDark,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppStyles.primary.withOpacity(isDark ? 0.3 : 0.2),
                            AppStyles.primary.withOpacity(isDark ? 0.2 : 0.12),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppStyles.primary.withOpacity(0.3),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppStyles.primary.withOpacity(0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(Icons.people,
                          color: AppStyles.primary, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        AppStrings.friends,
                        style: AppStyles.titleMedium(isDark).copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: AppStyles.primary,
                          shadows: [
                            Shadow(
                              color: AppStyles.primary.withOpacity(0.3),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppStyles.primary.withOpacity(isDark ? 0.3 : 0.2),
                            AppStyles.primary.withOpacity(isDark ? 0.2 : 0.12),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: AppStyles.primary.withOpacity(0.4),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppStyles.primary.withOpacity(0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        '${friends.length}',
                        style: TextStyle(
                          color: AppStyles.primary,
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
                          shadows: [
                            Shadow(
                              color: AppStyles.primary.withOpacity(0.3),
                              blurRadius: 2,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...friends.map((friend) => FriendTile(
                      friend: friend,
                      isDark: isDark,
                    )),
              ],
            ),
          ),
        );
      },
    );
  }
}
