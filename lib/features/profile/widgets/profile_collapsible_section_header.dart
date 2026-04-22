import 'package:flutter/material.dart';

import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';

/// Заголовок сворачиваемой секции профиля (как шапка «Друзья» / «Персонажи»).
class ProfileCollapsibleSectionHeader extends StatelessWidget {
  final bool isDark;
  final String title;
  final IconData leadingIcon;
  final int count;
  final bool expanded;
  final VoidCallback onTap;

  const ProfileCollapsibleSectionHeader({
    super.key,
    required this.isDark,
    required this.title,
    required this.leadingIcon,
    required this.count,
    required this.expanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final gray = AppStyles.textSecondary(isDark);
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.mediumRadius,
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: gray.withOpacity(isDark ? 0.2 : 0.15),
              borderRadius: AppRadii.smallRadius,
              border: Border.all(
                color: gray.withOpacity(0.3),
                width: 1,
              ),
            ),
            alignment: Alignment.center,
            child: Icon(leadingIcon, color: gray, size: 20),
          ),
          AppSpacing.w12,
          Expanded(
            child: Text(
              title,
              style: AppStyles.titleMedium(isDark).copyWith(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                height: 1.25,
                color: AppStyles.text(isDark),
              ),
            ),
          ),
          Container(
            padding: AppSpacing.symmetricH12V6,
            decoration: BoxDecoration(
              color: gray.withOpacity(isDark ? 0.16 : 0.1),
              borderRadius: AppRadii.pillRadius,
              border: Border.all(
                color: gray.withOpacity(0.35),
                width: 1,
              ),
            ),
            child: Text(
              '$count',
              style: AppStyles.bodySmall(isDark).copyWith(
                color: gray,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          AppSpacing.w8,
          Icon(
            expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
            color: AppStyles.textSecondary(isDark),
            size: 26,
          ),
        ],
      ),
    );
  }
}
