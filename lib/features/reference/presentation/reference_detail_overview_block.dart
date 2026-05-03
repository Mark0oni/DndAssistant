import 'package:flutter/material.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../domain/models/reference/reference_item_model.dart';
import '../widgets/detail/reference_detail_shared.dart';
import 'reference_item_list_summary.dart';

/// Верхний информационный блок детали: сводка и ключевые метаданные (без дублирования секций ниже)
class ReferenceDetailOverviewBlock extends StatelessWidget {
  const ReferenceDetailOverviewBlock({
    super.key,
    required this.item,
    required this.categoryId,
    required this.isDark,
  });

  final ReferenceItem item;
  final String categoryId;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final accent =
        ReferenceDetailShared.categoryStyle(categoryId, isDark).accent;
    final summary = ReferenceItemListSummary.subtitleLine(item, categoryId);
    final chips = ReferenceItemListSummary.metadataChips(item, categoryId);

    if (summary == null && chips.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: AppSpacing.padBottom12,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: accent.withValues(alpha: isDark ? 0.10 : 0.06),
          borderRadius: AppStyles.borderRadiusMediumValue,
          border: Border.all(
            color: accent.withValues(alpha: isDark ? 0.35 : 0.28),
          ),
        ),
        child: Padding(
          padding: AppSpacing.large,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (summary != null && summary.isNotEmpty) ...[
                Text(
                  summary,
                  style: textTheme.bodyMedium?.copyWith(
                    height: 1.45,
                    color: AppStyles.text(isDark),
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              if (chips.isNotEmpty) ...[
                if (summary != null && summary.isNotEmpty) AppSpacing.gap12,
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: chips
                      .map(
                        (c) => Container(
                          padding: AppSpacing.symmetricH10V6,
                          decoration: BoxDecoration(
                            color: accent.withValues(
                              alpha: isDark ? 0.18 : 0.12,
                            ),
                            borderRadius: AppStyles.borderRadiusSmallValue,
                          ),
                          child: Text(
                            '${c.label}: ${c.value}',
                            style: textTheme.labelSmall?.copyWith(
                              color: AppStyles.text(isDark),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      )
                      .toList(growable: false),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
