import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../domain/models/character/character_model.dart';
import '../../profile/widgets/character_detail_tile.dart';

/// Диалог выбора персонажа для отправки в чат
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
      title: AppStrings.chatSelectCharacterTitle,
      subtitle: AppStrings.chatSelectCharacterSubtitle,
      icon: Icons.badge_outlined,
      content: StatefulBuilder(
        builder: (context, setState) {
          if (sortedCharacters.isEmpty) {
            return Text(
              AppStrings.chatNoCharactersYet,
              style: AppStyles.body(isDark),
            );
          }
          return ListView.separated(
            shrinkWrap: true,
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: sortedCharacters.length,
            separatorBuilder: (_, __) => AppSpacing.gap12,
            itemBuilder: (context, index) {
              final c = sortedCharacters[index];
              final isSel = selected?.id == c.id;
              return CharacterDetailTile(
                character: c,
                isDark: isDark,
                profileCompact: true,
                showMenu: false,
                isSelected: isSel,
                onTap: () => setState(() => selected = c),
              );
            },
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

