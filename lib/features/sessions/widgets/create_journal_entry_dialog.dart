import 'package:flutter/material.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_dialog.dart';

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
    return AppDialog(
      title: AppStrings.createJournalEntry,
      subtitle: AppStrings.createJournalEntryDialogSubtitle,
      icon: Icons.menu_book_outlined,
      isDark: widget.isDark,
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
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
            AppSpacing.gap16,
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
            AppSpacing.gap16,
            TextFormField(
              controller: _lootController,
              decoration: AppStyles.inputDecoration(widget.isDark).copyWith(
                labelText: AppStrings.journalEntryLoot,
                hintText: AppStrings.enterJournalLoot,
              ),
              style: AppStyles.body(widget.isDark),
              maxLines: 3,
            ),
          ],
        ),
      ),
      actions: [
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: AppStrings.cancel,
                onPressed: () => Navigator.pop(context),
                type: AppButtonType.secondaryOutlined,
                size: AppButtonSize.compact,
              ),
            ),
            AppSpacing.w12,
            Expanded(
              child: AppButton(
                label: AppStrings.journalEntryCreateAction,
                onPressed: _handleCreate,
                type: AppButtonType.positive,
                size: AppButtonSize.compact,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
