import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../domain/models/friend/friend_model.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../profile/widgets/avatar_widget.dart';
import 'friend_info_row.dart';
import 'remove_friend_button.dart';

/// Модальный лист профиля друга
class FriendProfileSheet extends StatelessWidget {
  final Friend friend;
  final bool isDark;

  const FriendProfileSheet({
    super.key,
    required this.friend,
    required this.isDark,
  });

  String _formatDate(DateTime date) {
    final formatter = DateFormat('dd.MM.yyyy');
    return formatter.format(date);
  }

  @override
  Widget build(BuildContext context) {
    final borderColor = isDark ? Colors.grey.shade700 : Colors.grey.shade300;
    final bgGradient = isDark
        ? [
            Colors.grey.shade900,
            Colors.grey.shade800.withOpacity(0.95),
          ]
        : [
            Colors.grey.shade50,
            Colors.white,
          ];

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: bgGradient,
            ),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(28),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.4 : 0.1),
                blurRadius: 24,
                spreadRadius: 0,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: borderColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),
                      // Avatar с круглой рамкой
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: isDark
                                ? [
                                    Colors.grey.shade700,
                                    Colors.grey.shade600,
                                  ]
                                : [
                                    Colors.grey.shade300,
                                    Colors.grey.shade200,
                                  ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: AvatarWidget(
                          avatarUrl: friend.avatarUrl,
                          username: friend.username,
                          radius: 50,
                          isMaster: friend.role == AppStrings.master,
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Username
                      Text(
                        friend.username,
                        style: AppStyles.titleMedium(isDark).copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 24,
                          color: AppStyles.text(isDark),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Бейджи ролей и опыта
                      if (friend.roles.isNotEmpty || friend.experience != null) ...[
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            ...friend.roles.map((role) => Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        AppStyles.primary
                                            .withOpacity(isDark ? 0.35 : 0.25),
                                        AppStyles.primary
                                            .withOpacity(isDark ? 0.25 : 0.15),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: AppStyles.primary.withOpacity(0.5),
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppStyles.primary.withOpacity(0.25),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        role == AppStrings.master
                                            ? Icons.stars
                                            : Icons.person_outline,
                                        size: 16,
                                        color: AppStyles.primary,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        role,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                          color: AppStyles.primary,
                                          shadows: [
                                            Shadow(
                                              color: AppStyles.primary.withOpacity(0.3),
                                              blurRadius: 2,
                                              offset: const Offset(0, 1),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                )),
                            if (friend.experience != null &&
                                friend.experience!.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      AppStyles.gold
                                          .withOpacity(isDark ? 0.4 : 0.3),
                                      AppStyles.gold
                                          .withOpacity(isDark ? 0.3 : 0.2),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: AppStyles.gold.withOpacity(0.6),
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppStyles.gold.withOpacity(0.25),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.star_outline,
                                      size: 16,
                                      color: AppStyles.gold,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      friend.experience!,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: AppStyles.gold,
                                        shadows: [
                                          Shadow(
                                            color: AppStyles.gold.withOpacity(0.3),
                                            blurRadius: 2,
                                            offset: const Offset(0, 1),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 24),
                      ],
                      // Info rows
                      if (friend.realName != null && friend.realName!.isNotEmpty ||
                          friend.age != null ||
                          friend.createdAt != null) ...[
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppStyles.textSecondary(isDark)
                                    .withOpacity(isDark ? 0.15 : 0.08),
                                AppStyles.textSecondary(isDark)
                                    .withOpacity(isDark ? 0.1 : 0.05),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppStyles.textSecondary(isDark)
                                  .withOpacity(0.2),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (friend.realName != null &&
                                  friend.realName!.isNotEmpty) ...[
                                FriendInfoRow(
                                  icon: Icons.badge_outlined,
                                  label: AppStrings.realName,
                                  value: friend.realName!,
                                  isDark: isDark,
                                ),
                                if (friend.age != null || friend.createdAt != null)
                                  const SizedBox(height: 12),
                              ],
                              if (friend.age != null) ...[
                                FriendInfoRow(
                                  icon: Icons.cake_outlined,
                                  label: AppStrings.age,
                                  value: '${friend.age}',
                                  isDark: isDark,
                                ),
                                if (friend.createdAt != null)
                                  const SizedBox(height: 12),
                              ],
                              if (friend.createdAt != null)
                                FriendInfoRow(
                                  icon: Icons.calendar_today_outlined,
                                  label: AppStrings.registrationDate,
                                  value: _formatDate(friend.createdAt!),
                                  isDark: isDark,
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                      // Remove friend button
                      const SizedBox(height: 8),
                      RemoveFriendButton(
                        friendId: friend.id,
                        isDark: isDark,
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
