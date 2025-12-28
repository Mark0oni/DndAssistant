import 'package:flutter/material.dart';
import '../../../domain/models/reference/reference_item_model.dart';
import '../../../core/theme/app_styles.dart';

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
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Название элемента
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
              // Описание
              if (item.description.isNotEmpty) ...[
                const SizedBox(height: 10),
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
              // Теги с метаданными
              if (_hasMetadata()) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _buildMetadataChips(),
                ),
              ],
            ],
          ),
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppStyles.primary.withOpacity(isDark ? 0.25 : 0.18),
            AppStyles.primary.withOpacity(isDark ? 0.15 : 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppStyles.primary.withOpacity(0.4),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppStyles.primary.withOpacity(0.15),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppStyles.primary.withOpacity(0.9),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppStyles.primary,
            ),
          ),
        ],
      ),
    );
  }
}
