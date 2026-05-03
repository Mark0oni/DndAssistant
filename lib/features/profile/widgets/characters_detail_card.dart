import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/character_provider.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/fantasy_decorations.dart';
import '../../../domain/models/character/character_model.dart';
import 'character_detail_tile.dart';

/// Карточка со списком персонажей: та же композиция, что у блока «Друзья» —
/// один внешний [AppSurface], строки внутри на всю ширину
class CharactersDetailCard extends StatelessWidget {
  final bool isDark;
  final VoidCallback? onAddCharacter;

  const CharactersDetailCard({
    super.key,
    required this.isDark,
    this.onAddCharacter,
  });

  Widget _headerRow(BuildContext context, int favoriteCount) {
    final gray = AppStyles.textSecondary(isDark);
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: gray.withOpacity(isDark ? 0.2 : 0.15),
            borderRadius: AppRadii.smallRadius,
            border: Border.all(
              color: gray.withOpacity(0.3),
              width: 1,
            ),
          ),
          alignment: Alignment.center,
          child: Icon(Icons.groups_outlined, color: gray, size: 20),
        ),
        AppSpacing.w12,
        Expanded(
          child: Text(
            AppStrings.characters,
            style: textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppStyles.text(isDark),
            ),
          ),
        ),
        Tooltip(
          message: AppStrings.charactersFavoritesBadgeHint,
          child: Container(
            padding: AppSpacing.symmetricH12V6,
            decoration: BoxDecoration(
              color: gray.withOpacity(isDark ? 0.16 : 0.1),
              borderRadius: AppRadii.pillRadius,
              border: Border.all(
                color: gray.withOpacity(0.35),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.star_rounded,
                  size: 17,
                  color:
                      favoriteCount > 0 ? AppStyles.gold(isDark) : gray,
                ),
                const SizedBox(width: 4),
                Text(
                  '$favoriteCount',
                  style: AppStyles.bodySmall(isDark).copyWith(
                    color: gray,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (onAddCharacter != null) ...[
          AppSpacing.w8,
          FantasyIconButton(
            icon: Icons.add,
            onPressed: onAddCharacter,
            tooltip: AppStrings.addTooltip,
            isDark: isDark,
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CharacterProvider>(
      builder: (context, provider, child) {
        int favoriteCount(Iterable<Character> list) =>
            list.where((c) => c.isFavorite).length;

        if (provider.isLoading) {
          return AppSurface(
            isDark: isDark,
            variant: AppSurfaceVariant.card,
            padding: AppStyles.paddingMedium,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _headerRow(context, favoriteCount(provider.characters)),
                AppSpacing.gap12,
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
            ),
          );
        }

        final characters = List<Character>.from(provider.characters);
        final favorites = favoriteCount(characters);

        if (characters.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSurface(
                isDark: isDark,
                variant: AppSurfaceVariant.card,
                padding: AppStyles.paddingMedium,
                child: _headerRow(context, favorites),
              ),
              AppSpacing.gap12,
              EmptyState(
                icon: Icons.person_off,
                title: AppStrings.noCharacters,
                isDark: isDark,
                padding: EdgeInsets.zero,
              ),
            ],
          );
        }

        return AppSurface(
          isDark: isDark,
          variant: AppSurfaceVariant.card,
          padding: AppStyles.paddingMedium,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _headerRow(context, favorites),
              AppSpacing.gap12,
              ...characters.asMap().entries.map((entry) {
                final index = entry.key;
                final char = entry.value;
                return Padding(
                  padding: index < characters.length - 1
                      ? AppSpacing.padBottom12
                      : EdgeInsets.zero,
                  child: CharacterDetailTile(
                    character: char,
                    isDark: isDark,
                    profileCompact: true,
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
