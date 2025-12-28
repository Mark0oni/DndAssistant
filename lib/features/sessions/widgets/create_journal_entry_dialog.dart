import 'package:flutter/material.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/fantasy_decorations.dart';

/// Диалог создания записи в журнале
class CreateJournalEntryDialog extends StatefulWidget {
  final bool isDark;
  final Function(String title, String description, String? loot) onCreate;

  const CreateJournalEntryDialog({
    super.key,
    required this.isDark,
    required this.onCreate,
  });

  @override
  State<CreateJournalEntryDialog> createState() =>
      _CreateJournalEntryDialogState();
}

class _CreateJournalEntryDialogState extends State<CreateJournalEntryDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _lootController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _lootController.dispose();
    super.dispose();
  }

  void _handleCreate() {
    if (_formKey.currentState!.validate()) {
      final title = _titleController.text.trim();
      final description = _descriptionController.text.trim();
      final loot = _lootController.text.trim();

      widget.onCreate(
        title,
        description,
        loot.isEmpty ? null : loot,
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: AppStyles.borderRadiusLargeValue,
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: AppStyles.borderRadiusLargeValue,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppStyles.card(widget.isDark),
              AppStyles.card(widget.isDark).withOpacity(0.95),
            ],
          ),
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FantasyHeader(
                  title: AppStrings.createJournalEntry,
                  isDark: widget.isDark,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 0,
                    vertical: 0,
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _titleController,
                  decoration: AppStyles.inputDecoration(widget.isDark).copyWith(
                    labelText: AppStrings.journalEntryTitle,
                    hintText: AppStrings.enterJournalTitle,
                  ),
                  style: AppStyles.body(widget.isDark),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return AppStrings.enterJournalTitle;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  decoration: AppStyles.inputDecoration(widget.isDark).copyWith(
                    labelText: AppStrings.journalEntryDescription,
                    hintText: AppStrings.enterJournalDescription,
                  ),
                  style: AppStyles.body(widget.isDark),
                  maxLines: 5,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return AppStrings.enterJournalDescription;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _lootController,
                  decoration: AppStyles.inputDecoration(widget.isDark).copyWith(
                    labelText: AppStrings.journalEntryLoot,
                    hintText: AppStrings.enterJournalLoot,
                  ),
                  style: AppStyles.body(widget.isDark),
                  maxLines: 3,
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(AppStrings.cancel),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _handleCreate,
                      style: AppStyles.buttonPrimary,
                      child: const Text(AppStrings.createJournalEntry),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
