import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/models/session/session_model.dart';
import '../../../domain/models/session/session_journal_model.dart';
import '../../../providers/session_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/fantasy_decorations.dart';
import '../../../core/widgets/section_header.dart';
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppStrings.error}: $e'),
            backgroundColor: AppStyles.error,
          ),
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
          try {
            final provider = context.read<SessionProvider>();
            await provider.createJournalEntry(
              sessionId: widget.session.id,
              title: title,
              description: description,
              loot: loot,
            );
            await _loadJournal();
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${AppStrings.error}: $e'),
                  backgroundColor: AppStyles.error,
                ),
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
                      SectionHeader(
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
                      const SizedBox(height: 12),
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
                                padding: EdgeInsets.only(
                                  bottom: index < _entries.length - 1 ? 12 : 0,
                                ),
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
