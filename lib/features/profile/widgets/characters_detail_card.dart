import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/character_provider.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/fantasy_decorations.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../domain/models/character/character_model.dart';
import 'character_detail_tile.dart';

/// Карточка со списком персонажей с детальным отображением
class CharactersDetailCard extends StatelessWidget {
  final bool isDark;

  const CharactersDetailCard({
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

        final characters = List<Character>.from(provider.characters)
          ..sort((a, b) {
            // Избранные вверху
            if (a.isFavorite && !b.isFavorite) return -1;
            if (!a.isFavorite && b.isFavorite) return 1;
            // Остальные по имени
            return a.name.compareTo(b.name);
          });

        if (characters.isEmpty) {
          return EmptyState(
            icon: Icons.person_off,
            title: AppStrings.noCharacters,
            subtitle: AppStrings.createFirstCharacterShort,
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
                child: CharacterDetailTile(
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
