import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/repositories/read/firestore_journal_repository.dart';
import '../../../domain/models/session/session_model.dart';
import '../../../domain/models/session/session_journal_model.dart';
import '../../../providers/session_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/utils/error_handler.dart';
import '../../../core/widgets/fantasy_decorations.dart';
import '../../../core/widgets/section_toolbar.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../services/firebase_chat_auth_service.dart';
import '../widgets/journal_entry_tile.dart';
import '../widgets/create_journal_entry_dialog.dart';

/// Экран журнала сессии
class JournalScreen extends StatefulWidget {
  final Session session;

  /// События строго после старта кампании (игровой стол)
  final DateTime? hideEntriesBefore;

  const JournalScreen({
    super.key,
    required this.session,
    this.hideEntriesBefore,
  });

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

enum _JournalFilter { all, manual, system }

class _JournalScreenState extends State<JournalScreen> {
  final FirestoreJournalRepository _readRepo = FirestoreJournalRepository();
  StreamSubscription<List<SessionJournal>>? _entriesSub;
  List<SessionJournal> _entries = [];
  bool _isLoading = false;
  String? _streamError;
  _JournalFilter _journalFilter = _JournalFilter.all;

  @override
  void initState() {
    super.initState();
    _isLoading = true;
    _bindStream();
  }

  Future<void> _bindStream() async {
    try {
      final userId = context.read<AuthProvider>().userId;
      await FirebaseChatAuthService.instance
          .startIfNeeded(expectedUserId: userId);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _streamError = ErrorHandler.message(e);
        _isLoading = false;
      });
      return;
    }

    if (!mounted) return;

    _entriesSub = _readRepo.watchEntries(sessionId: widget.session.id).listen(
      (entries) {
        if (!mounted) return;
        setState(() {
          _entries = entries;
          _streamError = null;
          _isLoading = false;
        });
      },
      onError: (e) {
        if (!mounted) return;
        setState(() {
          _streamError = ErrorHandler.message(e);
          _isLoading = false;
        });
        context.showAppToast(
          ErrorHandler.message(e),
          kind: AppToastKind.error,
        );
      },
    );
  }

  void _showCreateDialog() {
    final isDark = context.read<ThemeProvider>().isDark;
    showDialog(
      context: context,
      builder: (context) => CreateJournalEntryDialog(
        isDark: isDark,
        onCreate: (title, description, loot) async {
          final u = context.read<AuthProvider>().user;
          final tempEntry = SessionJournal(
            id: -DateTime.now().millisecondsSinceEpoch,
            sessionId: widget.session.id,
            userId: u?.id,
            username: u?.username,
            title: title,
            description: description,
            loot: loot,
            createdAt: DateTime.now(),
          );
          if (mounted) {
            setState(() {
              _entries = [tempEntry, ..._entries];
            });
          }
          try {
            final provider = context.read<SessionProvider>();
            final ok = await provider.createJournalEntry(
              sessionId: widget.session.id,
              title: title,
              description: description,
              loot: loot,
            );
            if (!mounted) return;
            if (ok) {
              return;
            }
            setState(() {
              _entries.removeWhere((e) => e.id == tempEntry.id);
            });
          } catch (e) {
            if (mounted) {
              setState(() {
                _entries.removeWhere((entry) => entry.id == tempEntry.id);
              });
              context.showAppToast(
                ErrorHandler.message(e),
                kind: AppToastKind.error,
              );
            }
          }
        },
      ),
    );
  }

  bool _isJournalNoteEntry(SessionJournal e) {
    if (!e.isSystemEvent) return false;
    if (e.resolvedEventType == 'session_action') {
      final at = e.eventPayload?['actionType']?.toString();
      return at == 'player_note' ||
          at == 'master_note' ||
          at == 'scene_event_note';
    }
    return false;
  }

  bool _isJournalSystemNonNote(SessionJournal e) {
    return e.isSystemEvent && !_isJournalNoteEntry(e);
  }

  List<SessionJournal> _timeGuardedEntries() {
    final c = widget.hideEntriesBefore;
    if (c == null) return _entries;
    return _entries.where((e) => !e.createdAt.isBefore(c)).toList();
  }

  List<SessionJournal> _applyJournalFilter(List<SessionJournal> source) {
    switch (_journalFilter) {
      case _JournalFilter.all:
        return source;
      case _JournalFilter.manual:
        return source.where((e) => e.isManualEntry).toList();
      case _JournalFilter.system:
        return source.where(_isJournalSystemNonNote).toList();
    }
  }

  Widget _filterChip(String label, _JournalFilter value, bool isDark) {
    final selected = _journalFilter == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: SizedBox(
        height: 34,
        child: AppButton(
          label: label,
          onPressed: () => setState(() => _journalFilter = value),
          type: selected
              ? AppButtonType.primary
              : AppButtonType.secondaryOutlined,
          size: AppButtonSize.compact,
          paddingOverride: AppSpacing.pillBadgeTight,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    final timed = _timeGuardedEntries();
    final visible = _applyJournalFilter(timed);

    return SafeArea(
      child: _isLoading && _entries.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: AppStyles.paddingScreen,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionToolbar(
                    title: AppStrings.journal,
                    subtitle: AppStrings.journalSubtitle,
                    icon: Icons.book,
                    isDark: isDark,
                    trailing: FantasyIconButton(
                      icon: Icons.add,
                      onPressed: _showCreateDialog,
                      tooltip: AppStrings.createJournalEntry,
                      isDark: isDark,
                    ),
                  ),
                  AppSpacing.gap12,
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _filterChip(
                            AppStrings.journalFilterAll, _JournalFilter.all, isDark),
                        _filterChip(AppStrings.journalFilterManual,
                            _JournalFilter.manual, isDark),
                        _filterChip(AppStrings.journalFilterSystem,
                            _JournalFilter.system, isDark),
                      ],
                    ),
                  ),
                  AppSpacing.gap12,
                  if (_streamError != null) ...[
                    AppSurface(
                      isDark: isDark,
                      child: Text(
                        _streamError!,
                        style: AppStyles.body(isDark),
                      ),
                    ),
                    AppSpacing.gap12,
                  ],
                  if (timed.isEmpty)
                    EmptyState(
                      icon: Icons.book_outlined,
                      title: AppStrings.noJournalEntries,
                      isDark: isDark,
                      padding: EdgeInsets.zero,
                    )
                  else if (visible.isEmpty)
                    EmptyState(
                      icon: Icons.filter_list_off_outlined,
                      title: AppStrings.journalFilterEmptyCategory,
                      isDark: isDark,
                      padding: EdgeInsets.zero,
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ...visible.asMap().entries.map((entry) {
                          final index = entry.key;
                          return Padding(
                            padding: index < visible.length - 1
                                ? AppSpacing.padBottom12
                                : EdgeInsets.zero,
                            child: JournalEntryTile(
                              entry: entry.value,
                              isDark: isDark,
                              sessionMasterUserId: widget.session.masterId,
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                ],
              ),
            ),
    );
  }

  @override
  void dispose() {
    _entriesSub?.cancel();
    super.dispose();
  }
}
