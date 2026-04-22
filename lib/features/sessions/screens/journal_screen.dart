import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/models/session/session_model.dart';
import '../../../domain/models/session/session_journal_model.dart';
import '../../../providers/session_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/utils/error_handler.dart';
import '../../../core/widgets/fantasy_decorations.dart';
import '../../../core/widgets/section_toolbar.dart';
import '../../../core/widgets/empty_state.dart';
import '../widgets/journal_entry_tile.dart';
import '../widgets/create_journal_entry_dialog.dart';

/// Экран журнала сессии
class JournalScreen extends StatefulWidget {
  final Session session;

  const JournalScreen({
    super.key,
    required this.session,
  });

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  List<SessionJournal> _entries = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Откладываем загрузку до завершения build фазы
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadJournal();
      }
    });
  }

  Future<void> _loadJournal() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final provider = context.read<SessionProvider>();
      final entries = await provider.getSessionJournal(widget.session.id);

      if (mounted) {
        setState(() {
          _entries = entries;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        context.showAppToast(
          ErrorHandler.message(e),
          kind: AppToastKind.error,
        );
      }
    }
  }

  void _showCreateDialog() {
    final isDark = context.read<ThemeProvider>().isDark;
    showDialog(
      context: context,
      builder: (context) => CreateJournalEntryDialog(
        isDark: isDark,
        onCreate: (title, description, loot) async {
          final tempEntry = SessionJournal(
            id: -DateTime.now().millisecondsSinceEpoch,
            sessionId: widget.session.id,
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
              await _loadJournal();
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

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;

    return SafeArea(
        child: _isLoading && _entries.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _loadJournal,
                child: SingleChildScrollView(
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
                      if (_entries.isEmpty)
                        EmptyState(
                          icon: Icons.book_outlined,
                          title: AppStrings.noJournalEntries,
                          subtitle: AppStrings.createFirstJournalEntry,
                          isDark: isDark,
                          padding: EdgeInsets.zero,
                        )
                      else
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ..._entries.asMap().entries.map((entry) {
                              final index = entry.key;
                              return Padding(
                                padding: index < _entries.length - 1
                                    ? AppSpacing.padBottom12
                                    : EdgeInsets.zero,
                                child: JournalEntryTile(
                                  entry: entry.value,
                                  isDark: isDark,
                                ),
                              );
                            }).toList(),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
    );
  }
}
