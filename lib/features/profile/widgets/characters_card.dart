import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/character_provider.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/fantasy_decorations.dart';
import '../../../core/widgets/empty_state.dart';
import 'character_tile.dart';

/// Карточка со списком персонажей
class CharactersCard extends StatelessWidget {
  final bool isDark;

  const CharactersCard({
    super.key,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<CharacterProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return FantasyCard(
            isDark: isDark,
            padding: const EdgeInsets.all(24),
            child: const Center(child: CircularProgressIndicator()),
          );
        }

        final characters = provider.characters;

        if (characters.isEmpty) {
          return EmptyState(
            icon: Icons.person_off,
            title: AppStrings.noCharactersMessage,
            subtitle: AppStrings.createFirstCharacter,
            isDark: isDark,
            padding: EdgeInsets.zero,
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...characters.asMap().entries.map((entry) {
              final index = entry.key;
              final char = entry.value;
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index < characters.length - 1 ? 12 : 0,
                ),
                child: CharacterTile(
                  character: char,
                  isDark: isDark,
                ),
              );
            }).toList(),
          ],
        );
      },
    );
  }
}
