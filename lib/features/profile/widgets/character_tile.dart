import 'package:flutter/material.dart';
import '../../../domain/models/character/character_model.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/fantasy_decorations.dart';

/// Виджет элемента списка персонажей
class CharacterTile extends StatelessWidget {
  final Character character;
  final bool isDark;

  const CharacterTile({
    super.key,
    required this.character,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return FantasyCard(
      isDark: isDark,
      onTap: () {
        Navigator.pushNamed(context, '/character/${character.id}');
      },
      padding: AppStyles.paddingMedium,
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppStyles.primary.withOpacity(isDark ? 0.3 : 0.2),
                      AppStyles.primary.withOpacity(isDark ? 0.2 : 0.12),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: AppStyles.primary.withOpacity(0.4),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppStyles.primary.withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    character.name.isNotEmpty
                        ? character.name[0].toUpperCase()
                        : '?',
                    style: AppStyles.characterInitial(isDark).copyWith(
                      shadows: [
                        Shadow(
                          color: AppStyles.primary.withOpacity(0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: 90,
                child: Text(
                  character.name,
                  style: AppStyles.characterNameSmall(isDark),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          AppStyles.spacingWidthXLarge,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    FantasyBadge(
                      text: character.race,
                      color: AppStyles.bronze,
                      isDark: isDark,
                    ),
                    FantasyBadge(
                      text: character.characterClass,
                      color: AppStyles.primary,
                      isDark: isDark,
                    ),
                    FantasyBadge(
                      text: '${AppStrings.level} ${character.level}',
                      color: AppStyles.gold,
                      isDark: isDark,
                      fontWeight: FontWeight.w800,
                    ),
                  ],
                ),
              ],
            ),
          ),
          AppStyles.spacingWidthMedium,
          Icon(
            Icons.chevron_right,
            color: AppStyles.primary.withOpacity(0.7),
            size: 24,
          ),
        ],
      ),
    );
  }
}
