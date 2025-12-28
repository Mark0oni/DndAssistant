import 'package:flutter/material.dart';
import '../../../domain/models/reference/reference_category_model.dart';
import '../../../core/constants/reference_constants.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/fantasy_decorations.dart';

/// Виджет карточки категории справочника
class ReferenceCategoryTile extends StatelessWidget {
  final ReferenceCategory category;
  final bool isDark;
  final VoidCallback onTap;

  const ReferenceCategoryTile({
    super.key,
    required this.category,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isFavorites = category.id == ReferenceConstants.categoryFavorites;
    final accentColor = isFavorites ? AppStyles.gold : AppStyles.primary;

    return FantasyCard(
      isDark: isDark,
      onTap: onTap,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          // Иконка категории
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  accentColor.withOpacity(isDark ? 0.30 : 0.22),
                  accentColor.withOpacity(isDark ? 0.20 : 0.16),
                ],
              ),
              borderRadius: AppStyles.borderRadiusMediumValue,
              border: Border.all(
                color: accentColor.withOpacity(isDark ? 0.45 : 0.35),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: accentColor.withOpacity(isDark ? 0.25 : 0.22),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              _getIconData(category.icon),
              color: accentColor,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          // Информация
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.name,
                  style: AppStyles.titleMedium(isDark).copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  category.description,
                  style: AppStyles.bodySmall(isDark).copyWith(
                    fontSize: 14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Icon(
            Icons.chevron_right,
            color: AppStyles.textSecondary(isDark),
            size: 24,
          ),
        ],
      ),
    );
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'people':
        return Icons.people;
      case 'star':
        return Icons.star;
      case 'auto_awesome':
        return Icons.auto_awesome;
      case 'bug_report':
        return Icons.bug_report;
      case 'shield':
        return Icons.shield;
      case 'warning':
        return Icons.warning;
      case 'psychology':
        return Icons.psychology;
      default:
        return Icons.book;
    }
  }
}
