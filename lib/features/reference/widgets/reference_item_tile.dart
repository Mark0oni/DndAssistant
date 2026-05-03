import 'package:flutter/material.dart';
import '../../../domain/models/reference/reference_item_model.dart';
import '../../../core/constants/reference_constants.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_chip.dart';
import '../../../core/widgets/app_tile.dart';
import '../../../core/widgets/app_surface.dart';
import '../presentation/reference_item_list_summary.dart';
import 'detail/reference_detail_shared.dart';

/// Виджет элемента справочника в списке
class ReferenceItemTile extends StatelessWidget {
  final ReferenceItem item;
  final bool isDark;
  final VoidCallback onTap;
  final String? categoryId;

  const ReferenceItemTile({
    super.key,
    required this.item,
    required this.isDark,
    required this.onTap,
    this.categoryId,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final resolvedCategoryId = _resolveCategoryId();
    final style = ReferenceDetailShared.categoryStyle(
      resolvedCategoryId,
      isDark,
    );
    final accent = style.accent;
    final subtitle =
        ReferenceItemListSummary.subtitleLine(item, resolvedCategoryId);
    final chips =
        ReferenceItemListSummary.metadataChips(item, resolvedCategoryId);
    final showOriginalName = item.name.trim().isNotEmpty &&
        item.nameOriginal.trim().isNotEmpty &&
        item.name.trim().toLowerCase() != item.nameOriginal.trim().toLowerCase();

    return Padding(
      padding: AppSpacing.padBottom12,
      child: AppTile(
        isDark: isDark,
        onTap: onTap,
        variant: AppSurfaceVariant.subtle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: accent.withOpacity(0.14),
                    borderRadius: AppStyles.borderRadiusSmallValue,
                    border: Border.all(
                      color: accent.withOpacity(0.35),
                    ),
                  ),
                  child: Icon(
                    style.icon,
                    size: 18,
                    color: accent,
                  ),
                ),
                AppSpacing.w10,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.3,
                          color: accent.withOpacity(0.95),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (showOriginalName) ...[
                        AppSpacing.gap4,
                        Text(
                          item.nameOriginal,
                          style: textTheme.labelSmall?.copyWith(
                            color: AppStyles.textSecondary(isDark),
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: AppStyles.textSecondary(isDark),
                ),
              ],
            ),
            if (subtitle != null && subtitle.isNotEmpty) ...[
              AppStyles.spacingSmall,
              Text(
                subtitle,
                style: textTheme.bodySmall?.copyWith(
                  height: 1.45,
                  color: AppStyles.textSecondary(isDark),
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            if (item.description.isNotEmpty) ...[
              AppStyles.spacingHeightMedium,
              Text(
                ReferenceDetailShared.formatHumanReadableText(item.description),
                style: textTheme.bodySmall?.copyWith(
                  height: 1.5,
                  color: AppStyles.text(isDark),
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            if (chips.isNotEmpty) ...[
              AppStyles.spacingSmall,
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: chips
                    .map(
                      (c) => AppChip(
                        isDark: isDark,
                        label: ReferenceDetailShared.formatHumanReadableText(
                          c.label,
                          capitalize: true,
                        ),
                        value: ReferenceDetailShared.formatHumanReadableText(
                          c.value,
                        ),
                        color: accent,
                      ),
                    )
                    .toList(growable: false),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _resolveCategoryId() {
    if (categoryId != null && categoryId!.isNotEmpty) {
      if (categoryId == ReferenceConstants.categoryFavorites) {
        final fromData = item.data['__categoryId']?.toString();
        if (fromData != null && fromData.isNotEmpty) return fromData;
      }
      return categoryId!;
    }

    final fromData = item.data['__categoryId']?.toString();
    if (fromData != null && fromData.isNotEmpty) return fromData;

    if (item.data.containsKey('level')) return ReferenceConstants.categorySpells;
    if (item.data.containsKey('challengeRating')) {
      return ReferenceConstants.categoryMonsters;
    }
    if (item.data.containsKey('effects')) {
      return ReferenceConstants.categoryConditions;
    }
    if (item.data.containsKey('prerequisite')) {
      return ReferenceConstants.categoryFeats;
    }
    if (item.data.containsKey('type')) {
      return ReferenceConstants.categoryEquipment;
    }
    return '';
  }
}
