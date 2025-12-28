import 'package:flutter/material.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/fantasy_decorations.dart';

/// Карточка для добавления друга
class AddFriendCard extends StatelessWidget {
  final bool isDark;
  final TextEditingController controller;
  final VoidCallback onAdd;

  const AddFriendCard({
    super.key,
    required this.isDark,
    required this.controller,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return FantasyCard(
      isDark: isDark,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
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
                child:
                    Icon(Icons.person_add, color: AppStyles.primary, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  AppStrings.addFriend,
                  style: AppStyles.titleMedium(isDark).copyWith(
                    fontSize: 20,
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
            ],
          ),
          const SizedBox(height: 16),
          Text(
            AppStrings.enterFriendLogin,
            style: AppStyles.bodySmall(isDark).copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  decoration: AppStyles.inputDecoration(isDark).copyWith(
                    hintText: AppStrings.friendLogin,
                    prefixIcon: Icon(
                      Icons.person_outline,
                      color: AppStyles.primary.withOpacity(0.7),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              FantasyIconButton(
                icon: Icons.send,
                  onPressed: onAdd,
                isDark: isDark,
                    padding: const EdgeInsets.all(16),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
