import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/constants/texts/app/sessions/journal_event_texts.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/app_meta_pill.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../domain/models/session/session_journal_model.dart';
import '../journal/journal_event_style.dart';

Color _journalAuthorPillColor({
  required bool isDark,
  required SessionJournal entry,
  required int sessionMasterUserId,
}) {
  final uid = entry.userId;
  if (uid == null) return AppStyles.textSecondary(isDark);
  if (uid == sessionMasterUserId) return AppStyles.gold(isDark);
  return AppStyles.sessionListingPublicAccent(isDark);
}

/// Виджет записи журнала сессии
class JournalEntryTile extends StatelessWidget {
  final SessionJournal entry;
  final bool isDark;
  /// Совпадение [SessionJournal.userId] с этим id даёт пилюлю «мастер» (золото)
  final int sessionMasterUserId;

  const JournalEntryTile({
    super.key,
    required this.entry,
    required this.isDark,
    required this.sessionMasterUserId,
  });

  @override
  Widget build(BuildContext context) {
    if (entry.isSystemEvent) {
      return _SystemJournalEntryTile(
        entry: entry,
        isDark: isDark,
        sessionMasterUserId: sessionMasterUserId,
      );
    }
    return _ManualJournalEntryTile(
      entry: entry,
      isDark: isDark,
      sessionMasterUserId: sessionMasterUserId,
    );
  }
}

class _ManualJournalEntryTile extends StatelessWidget {
  final SessionJournal entry;
  final bool isDark;
  final int sessionMasterUserId;

  const _ManualJournalEntryTile({
    required this.entry,
    required this.isDark,
    required this.sessionMasterUserId,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppSurface(
      isDark: isDark,
      variant: AppSurfaceVariant.card,
      padding: AppSpacing.medium,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _LeadIcon(
                isDark: isDark,
                icon: Icons.menu_book_outlined,
                color: AppStyles.gold(isDark),
              ),
              AppSpacing.w12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            entry.title,
                            style: textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (entry.username != null)
                          Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: AppMetaPill(
                              isDark: isDark,
                              color: _journalAuthorPillColor(
                                isDark: isDark,
                                entry: entry,
                                sessionMasterUserId: sessionMasterUserId,
                              ),
                              text: entry.username!,
                              style: AppMetaPillStyle.rounded,
                            ),
                          ),
                      ],
                    ),
                    AppSpacing.gap8,
                    Text(
                      entry.description,
                      style: AppStyles.body(isDark),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (entry.loot != null && entry.loot!.isNotEmpty) ...[
            AppSpacing.gap12,
            _LootBlock(isDark: isDark, text: entry.loot!),
          ],
          AppSpacing.gap10,
          _TimestampRow(isDark: isDark, at: entry.createdAt),
        ],
      ),
    );
  }
}

class _SystemJournalEntryTile extends StatelessWidget {
  final SessionJournal entry;
  final bool isDark;
  final int sessionMasterUserId;

  const _SystemJournalEntryTile({
    required this.entry,
    required this.isDark,
    required this.sessionMasterUserId,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final type = entry.resolvedEventType;
    final payloadMap = entry.eventPayload;
    final actionSubtype =
        type == 'session_action' && payloadMap != null
            ? payloadMap['actionType']?.toString()
            : null;
    final visualKey = type == 'session_action'
        ? (actionSubtype ?? type)
        : type;
    final visuals = journalEventVisuals(visualKey, isDark);
    final headline = type == 'session_action'
        ? JournalEventTexts.headlineForSessionActionSubtype(actionSubtype)
        : AppStrings.journalEventHeadline(type);
    final summary =
        type == 'session_action' ? _sessionActionBody(entry) : entry.displaySummaryLine;

    return AppSurface(
      isDark: isDark,
      variant: AppSurfaceVariant.card,
      padding: AppSpacing.medium,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _LeadIcon(
                isDark: isDark,
                icon: visuals.icon,
                color: visuals.accent,
              ),
              AppSpacing.w12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            headline,
                            style: textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (entry.username != null && entry.username!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: AppMetaPill(
                              isDark: isDark,
                              color: _journalAuthorPillColor(
                                isDark: isDark,
                                entry: entry,
                                sessionMasterUserId: sessionMasterUserId,
                              ),
                              text: entry.username!,
                              style: AppMetaPillStyle.rounded,
                            ),
                          ),
                      ],
                    ),
                    if (summary.isNotEmpty) ...[
                      AppSpacing.gap8,
                      Text(
                        summary,
                        style: AppStyles.body(isDark),
                      ),
                    ],
                    if (_contextPills(type, entry.eventPayload).isNotEmpty) ...[
                      AppSpacing.gap10,
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _contextPills(type, entry.eventPayload),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (entry.loot != null && entry.loot!.isNotEmpty) ...[
            AppSpacing.gap12,
            _LootBlock(isDark: isDark, text: entry.loot!),
          ],
          AppSpacing.gap10,
          _TimestampRow(isDark: isDark, at: entry.createdAt),
        ],
      ),
    );
  }

  String _sessionActionBody(SessionJournal entry) {
    final raw = entry.eventPayload?['note']?.toString().trim();
    if (raw != null && raw.isNotEmpty) return raw;
    final line = entry.displaySummaryLine.trim();
    final idx = line.indexOf('\n\n');
    if (idx > 0) {
      return line.substring(0, idx).trim();
    }
    return line;
  }

  /// Доп. плашки из payload, если они дают контекст сверх краткого summary
  List<Widget> _contextPills(
    String? type,
    Map<String, dynamic>? payload,
  ) {
    if (payload == null || payload.isEmpty) return const [];

    final pills = <Widget>[];

    void addPill(String text, Color color) {
      pills.add(
        AppMetaPill(
          isDark: isDark,
          color: color,
          text: text,
          style: AppMetaPillStyle.dense,
        ),
      );
    }

    switch (type) {
      case 'participant_hp_changed':
        final hp = payload['hp'];
        if (hp != null) {
          addPill('${AppStrings.hp}: $hp', AppStyles.warning(isDark));
        }
        break;
      case 'session_mode_changed':
        final mode = payload['mode']?.toString();
        if (mode != null && mode.isNotEmpty) {
          addPill(mode, AppStyles.primaryAccent(isDark));
        }
        break;
      default:
        break;
    }

    return pills;
  }
}

class _LeadIcon extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final Color color;

  const _LeadIcon({
    required this.isDark,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withOpacity(isDark ? 0.14 : 0.10),
        borderRadius: AppRadii.mediumRadius,
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }
}

class _LootBlock extends StatelessWidget {
  final bool isDark;
  final String text;

  const _LootBlock({required this.isDark, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.small,
      decoration: BoxDecoration(
        color: AppStyles.gold(isDark)
            .withValues(alpha: isDark ? 0.16 : 0.10),
        borderRadius: AppRadii.smallRadius,
        border: Border.all(
          color: AppStyles.gold(isDark).withValues(alpha: 0.4),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.stars, size: 18, color: AppStyles.gold(isDark)),
          AppSpacing.w8,
          Expanded(
            child: Text(
              text,
              style: AppStyles.body(isDark).copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimestampRow extends StatelessWidget {
  final bool isDark;
  final DateTime at;

  const _TimestampRow({required this.isDark, required this.at});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.schedule,
          size: 14,
          color: AppStyles.textSecondary(isDark),
        ),
        AppSpacing.w6,
        Text(
          _formatDate(at),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppStyles.textSecondary(isDark),
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final time =
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

    if (DateUtils.isSameDay(date, now)) {
      return AppStrings.journalTimeToday.replaceFirst('{time}', time);
    }
    final yesterday = now.subtract(const Duration(days: 1));
    if (DateUtils.isSameDay(date, yesterday)) {
      return AppStrings.journalTimeYesterday.replaceFirst('{time}', time);
    }

    final difference = now.difference(date);
    if (difference.inDays > 0 && difference.inDays < 7) {
      return AppStrings.journalTimeDaysAgo
          .replaceFirst('{count}', '${difference.inDays}');
    }
    return '${date.day}.${date.month}.${date.year} · $time';
  }
}
