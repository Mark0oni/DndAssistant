import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../domain/models/friend/friend_model.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../profile/widgets/avatar_widget.dart';
import 'friend_profile_sheet.dart';

/// Виджет элемента списка друзей
class FriendTile extends StatelessWidget {
  final Friend friend;
  final bool isDark;

  const FriendTile({
    super.key,
    required this.friend,
    required this.isDark,
  });

  void _showFriendProfile(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final currentIsDark = themeProvider.isDark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppStyles.transparent,
      builder: (context) => FriendProfileSheet(
        friend: friend,
        isDark: currentIsDark,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showFriendProfile(context),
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
                avatarUrl: friend.avatarUrl,
                username: friend.username,
                radius: 20,
                isMaster: friend.role == AppStrings.master,
                isDark: isDark,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      friend.username,
                      style: AppStyles.body(isDark).copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (friend.role != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        friend.role!,
                        style: AppStyles.bodySmall(isDark).copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppStyles.success.withOpacity(isDark ? 0.25 : 0.18),
                      AppStyles.success.withOpacity(isDark ? 0.15 : 0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: AppStyles.success.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Text(
                  AppStrings.friend,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppStyles.success,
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
}
