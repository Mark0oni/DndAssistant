import 'package:flutter/material.dart';
import '../../../domain/models/reference/reference_item_model.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_chip.dart';
import '../../../core/widgets/app_tile.dart';
import '../../../core/widgets/app_surface.dart';

/// Виджет элемента справочника в списке
class ReferenceItemTile extends StatelessWidget {
  final ReferenceItem item;
  final bool isDark;
  final VoidCallback onTap;

  const ReferenceItemTile({
    super.key,
    required this.item,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.padBottom12,
      child: AppTile(
        isDark: isDark,
        onTap: onTap,
        variant: AppSurfaceVariant.subtle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.name,
              style: AppStyles.titleMedium(isDark).copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                height: 1.3,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (item.description.isNotEmpty) ...[
              AppStyles.spacingHeightMedium,
              Text(
                item.description,
                style: AppStyles.bodySmall(isDark).copyWith(
                  fontSize: 14,
                  height: 1.5,
                  color: AppStyles.textSecondary(isDark),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            if (_hasMetadata()) ...[
              AppStyles.spacingSmall,
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _buildMetadataChips(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  bool _hasMetadata() {
    // Для заклинаний показываем уровень и школу
    if (item.data.containsKey('level')) return true;
    // Для снаряжения показываем тип
    if (item.data.containsKey('type')) return true;
    // Для монстров показываем рейтинг опасности
    if (item.data.containsKey('challengeRating')) return true;
    return false;
  }

  List<Widget> _buildMetadataChips() {
    final chips = <Widget>[];

    // Уровень заклинания
    if (item.data.containsKey('level')) {
      final level = item.data['level'];
      if (level != null) {
        chips.add(_buildMetadataChip('Уровень', level.toString()));
      }
    }

    // Школа заклинания
    if (item.data.containsKey('school')) {
      final school = item.data['school'];
      if (school != null && school.toString().isNotEmpty) {
        chips.add(_buildMetadataChip('Школа', school.toString()));
      }
    }

    // Тип снаряжения
    if (item.data.containsKey('type')) {
      final type = item.data['type'];
      if (type != null && type.toString().isNotEmpty) {
        chips.add(_buildMetadataChip('Тип', type.toString()));
      }
    }

    // Рейтинг опасности монстра
    if (item.data.containsKey('challengeRating')) {
      final cr = item.data['challengeRating'];
      if (cr != null && cr.toString().isNotEmpty) {
        chips.add(_buildMetadataChip('КР', cr.toString()));
      }
    }

    return chips;
  }

  Widget _buildMetadataChip(String label, String value) {
    return AppChip(isDark: isDark, label: label, value: value);
  }
}
