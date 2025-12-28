import 'package:flutter/material.dart';
import '../../../domain/models/session/session_journal_model.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/fantasy_decorations.dart';

/// Виджет записи журнала сессии
class JournalEntryTile extends StatelessWidget {
  final SessionJournal entry;
  final bool isDark;

  const JournalEntryTile({
    super.key,
    required this.entry,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return FantasyCard(
      isDark: isDark,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  entry.title,
                  style: AppStyles.titleMedium(isDark).copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (entry.username != null)
                Text(
                  entry.username!,
                  style: AppStyles.bodySmall(isDark).copyWith(
                    fontSize: 12,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            entry.description,
            style: AppStyles.body(isDark),
          ),
          if (entry.loot != null && entry.loot!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppStyles.gold.withOpacity(isDark ? 0.2 : 0.15),
                    AppStyles.gold.withOpacity(isDark ? 0.15 : 0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppStyles.gold.withOpacity(0.4),
                  width: 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.stars,
                    size: 18,
                    color: AppStyles.gold,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      entry.loot!,
                      style: AppStyles.body(isDark).copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            _formatDate(entry.createdAt),
            style: AppStyles.bodySmall(isDark).copyWith(
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Сегодня в ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      return 'Вчера в ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} дней назад';
    } else {
      return '${date.day}.${date.month}.${date.year}';
    }
  }
}
