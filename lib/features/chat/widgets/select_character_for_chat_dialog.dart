import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../domain/models/character/character_model.dart';

/// Диалог выбора персонажа для отправки в чат.
class SelectCharacterForChatDialog extends StatelessWidget {
  final bool isDark;
  final List<Character> characters;
  final Character? initial;

  const SelectCharacterForChatDialog({
    super.key,
    required this.isDark,
    required this.characters,
    this.initial,
  });

  static Future<Character?> show(
    BuildContext context, {
    required bool isDark,
    required List<Character> characters,
    Character? initial,
  }) {
    final sortedCharacters = List<Character>.from(characters)
      ..sort((a, b) {
        if (a.isFavorite != b.isFavorite) {
          return a.isFavorite ? -1 : 1;
        }
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
    Character? selected = initial ?? (sortedCharacters.isNotEmpty ? sortedCharacters.first : null);
    return AppDialog.show<Character>(
      context,
      title: 'Отправить персонажа',
      subtitle: 'Выберите лист персонажа для отправки в чат',
      icon: Icons.badge_outlined,
      content: StatefulBuilder(
        builder: (context, setState) {
          if (sortedCharacters.isEmpty) {
            return Text(
              'У вас пока нет персонажей',
              style: AppStyles.body(isDark),
            );
          }
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final c in sortedCharacters)
                Padding(
                  padding: AppSpacing.padBottom8,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => selected = c),
                    child: Container(
                      padding: AppStyles.paddingSmall,
                      decoration: BoxDecoration(
                        color: (selected?.id == c.id)
                            ? AppStyles.primaryAccent(isDark).withOpacity(0.16)
                            : AppStyles.card(isDark),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: (selected?.id == c.id)
                              ? AppStyles.primaryAccent(isDark)
                              : AppStyles.textSecondary(isDark).withOpacity(0.25),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            (selected?.id == c.id)
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            color: AppStyles.primaryAccent(isDark),
                          ),
                          AppSpacing.w10,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  c.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                Text(
                                  '${c.characterClass} • ур. ${c.level}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      actions: [
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: AppStrings.cancel,
                type: AppButtonType.secondaryOutlined,
                size: AppButtonSize.compact,
                onPressed: () => Navigator.of(context).pop(null),
              ),
            ),
            AppSpacing.w12,
            Expanded(
              child: AppButton(
                label: AppStrings.sendMessage,
                type: AppButtonType.positive,
                size: AppButtonSize.compact,
                onPressed: () => Navigator.of(context).pop(selected),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}

