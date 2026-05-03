import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/models/character/character_model.dart';
import '../../../providers/character_provider.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/app_tile.dart';
import '../../../core/widgets/app_badge.dart';
import '../../../core/utils/character_class_icon.dart';
import '../../characters/screens/character_sheet_screen.dart';
import 'avatar_widget.dart';

/// Плитка персонажа в профиле с переходом на лист персонажа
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
    return AppTile(
      isDark: isDark,
      onTap: () async {
        final changed = await Navigator.of(context).push<bool>(
          MaterialPageRoute(
            builder: (_) => CharacterSheetScreen(character: character),
          ),
        );
        if (!context.mounted || changed != true) return;
        await context.read<CharacterProvider>().loadAll(force: true);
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
                  color: AppStyles.sectionLeadIconBackground(isDark),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppStyles.sectionLeadIconBorder(isDark),
                    width: 2,
                  ),
                ),
                child: Center(
                  child: AvatarWidget(
                    avatarUrl: character.portraitUrl,
                    username: character.name,
                    radius: 24,
                    isDark: isDark,
                    placeholderIcon: character.characterClass.trim().isNotEmpty
                        ? characterClassIcon(character.characterClass)
                        : null,
                  ),
                ),
              ),
              AppSpacing.gap10,
              SizedBox(
                width: AppSpacing.characterTileNameWidth,
                child: Text(
                  character.name,
                  style: AppStyles.characterNameSmall(isDark).copyWith(
                    color: AppStyles.text(isDark),
                  ),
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
                    AppBadge(isDark: isDark, text: character.race, color: AppStyles.bronze),
                    AppBadge(
                      isDark: isDark,
                      text: character.characterClass,
                    ),
                    AppBadge(
                      isDark: isDark,
                      text: '${AppStrings.level} ${character.level}',
                      color: AppStyles.gold(isDark),
                    ),
                  ],
                ),
              ],
            ),
          ),
          AppStyles.spacingWidthMedium,
          Icon(
            Icons.chevron_right,
            color: AppStyles.primaryAccent(isDark).withOpacity(0.7),
            size: 24,
          ),
        ],
      ),
    );
  }
}
