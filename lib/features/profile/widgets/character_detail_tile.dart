import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/character_provider.dart';
import '../../../providers/session_provider.dart';
import '../../../domain/models/character/character_model.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../features/characters/screens/character_sheet_screen.dart';
import 'avatar_widget.dart';
import 'profile_role_pill.dart';

/// Подбирает размер шрифта, чтобы имя влезло в [maxWidth]×[maxHeight] с переносами.
double _pickHeroNameFontSize({
  required String text,
  required double maxWidth,
  required double maxHeight,
  required TextStyle baseStyle,
  required TextDirection textDirection,
  required TextScaler textScaler,
  Locale? locale,
  int maxLines = 4,
}) {
  if (maxWidth <= 0 || maxHeight <= 0) return 12;
  for (double fs = 20.0; fs >= 10.0; fs -= 0.5) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: baseStyle.copyWith(fontSize: fs)),
      textDirection: textDirection,
      maxLines: maxLines,
      textScaler: textScaler,
      locale: locale,
    )..layout(maxWidth: maxWidth);
    final ok = tp.height <= maxHeight && !tp.didExceedMaxLines;
    tp.dispose();
    if (ok) return fs;
  }
  return 10.0;
}

class _HeroAdaptiveName extends StatelessWidget {
  final String text;
  final double maxWidth;
  final double maxHeight;
  final bool isDark;

  const _HeroAdaptiveName({
    required this.text,
    required this.maxWidth,
    required this.maxHeight,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final baseStyle = AppStyles.titleMedium(isDark).copyWith(
      fontWeight: FontWeight.w800,
      height: 1.25,
      color: AppStyles.primaryAccent(isDark),
    );
    final fs = maxWidth > 0 && maxHeight > 0
        ? _pickHeroNameFontSize(
            text: text,
            maxWidth: maxWidth,
            maxHeight: maxHeight,
            baseStyle: baseStyle,
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
            locale: Localizations.maybeLocaleOf(context) ??
                const Locale('ru', 'RU'),
          )
        : 14.0;

    return SizedBox(
      width: maxWidth,
      height: maxHeight,
      child: Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: baseStyle.copyWith(fontSize: fs),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          softWrap: true,
        ),
      ),
    );
  }
}

List<PopupMenuItem<String>> _characterCardMenuItems({
  required Character character,
  required bool isDark,
}) {
  final favoriteLabel = character.isFavorite
      ? AppStrings.characterCardMenuRemoveFavorite
      : AppStrings.characterCardMenuAddFavorite;
  return [
    PopupMenuItem(
      value: 'favorite',
      child: Row(
        children: [
          Icon(
            character.isFavorite ? Icons.star : Icons.star_outline,
            size: 20,
            color: AppStyles.gold,
          ),
          AppSpacing.w12,
          Expanded(
            child: Text(
              favoriteLabel,
              style: TextStyle(color: AppStyles.text(isDark)),
            ),
          ),
        ],
      ),
    ),
    PopupMenuItem(
      value: 'delete',
      child: Row(
        children: [
          Icon(
            Icons.delete_outline,
            size: 20,
            color: AppStyles.destructiveControlColor(isDark),
          ),
          AppSpacing.w12,
          Expanded(
            child: Text(
              AppStrings.delete,
              style: TextStyle(color: AppStyles.destructiveControlColor(isDark)),
            ),
          ),
        ],
      ),
    ),
  ];
}

/// Детальный виджет элемента списка персонажей с полной информацией
class CharacterDetailTile extends StatelessWidget {
  final Character character;
  final bool isDark;
  final bool showMenu;
  final VoidCallback? onTap;

  const CharacterDetailTile({
    super.key,
    required this.character,
    required this.isDark,
    this.showMenu = true,
    this.onTap,
  });

  Future<void> _handleDelete(BuildContext context) async {
    final confirm = await AppConfirmDialog.show(
      context,
      title: AppStrings.deleteCharacterQuestion
          .replaceAll('{name}', character.name),
      isDark: isDark,
    );
    if (confirm == true && context.mounted) {
      final sessionProvider = context.read<SessionProvider>();
      await context.read<CharacterProvider>().delete(
            character.id!,
            sessionProvider: sessionProvider,
          );
    }
  }

  Future<void> _onMenuAction(BuildContext context, String action) async {
    final id = character.id;
    if (id == null) return;

    switch (action) {
      case 'favorite':
        await context.read<CharacterProvider>().toggleFavorite(id);
        break;
      case 'delete':
        await _handleDelete(context);
        break;
    }
  }

  Color _getHpColor(int current, int max, bool isDark) {
    final percentage = current / max;
    if (percentage > 0.5) return AppStyles.success;
    if (percentage > 0.25) return AppStyles.warning;
    return AppStyles.gameHighlightRed(isDark);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hpColor = _getHpColor(character.currentHp, character.maxHp, isDark);

    const abilityLabels = {
      'str': 'СИЛ',
      'dex': 'ЛОВ',
      'con': 'ТЕЛ',
      'int': 'ИНТ',
      'wis': 'МУД',
      'cha': 'ХАР',
    };

    final tileRadius = AppStyles.borderRadiusMediumValue;

    return Material(
      color: AppStyles.transparent,
      child: AppSurface(
        isDark: isDark,
        variant: AppSurfaceVariant.subtle,
        borderRadius: tileRadius,
        child: InkWell(
          borderRadius: tileRadius,
          onTap: onTap ??
              () async {
                final changed = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CharacterSheetScreen(character: character),
                  ),
                );
                if (!context.mounted || changed != true) return;
                await context.read<CharacterProvider>().loadAll(force: true);
              },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _CharacterDetailHero(
                  character: character,
                  isDark: isDark,
                  showMenu: showMenu,
                  onMenuSelected: (value) => _onMenuAction(context, value),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _CombatMiniBadge(
                      label: 'ХП',
                      value: '${character.currentHp}/${character.maxHp}',
                      accent: hpColor,
                      isDark: isDark,
                    ),
                    const SizedBox(width: 6),
                    _CombatMiniBadge(
                      label: 'КД',
                      value: '${character.armorClass}',
                      accent: Colors.grey,
                      isDark: isDark,
                    ),
                    const SizedBox(width: 6),
                    _CombatMiniBadge(
                      label: 'Скорость',
                      value: '${character.speed}',
                      accent: AppStyles.info,
                      isDark: isDark,
                    ),
                  ],
                ),
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  height: 1,
                  decoration: BoxDecoration(
                    color: (isDark
                            ? Colors.grey.shade700
                            : Colors.grey.shade300)
                        .withOpacity(0.75),
                  ),
                ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    const crossAxisCount = 3;
                    const crossAxisSpacing = 4.0;
                    const mainAxisSpacing = 4.0;
                    final availableWidth = (constraints.maxWidth -
                            (crossAxisSpacing * (crossAxisCount - 1))) /
                        crossAxisCount;

                    const childAspectRatio = 1.28;
                    final itemCount = abilityLabels.length;
                    final rowCount = (itemCount / crossAxisCount).ceil();
                    final itemHeight = availableWidth / childAspectRatio;
                    final totalHeight = (itemHeight * rowCount) +
                        (mainAxisSpacing * (rowCount - 1));

                    return SizedBox(
                      height: totalHeight,
                      child: GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: crossAxisSpacing,
                        mainAxisSpacing: mainAxisSpacing,
                        childAspectRatio: childAspectRatio,
                        children: abilityLabels.entries.map((entry) {
                          final ability = entry.key;
                          final label = entry.value;
                          final score =
                              character.abilityScores[ability] ?? 10;
                          final modifier = ((score - 10) / 2).floor();
                          final modifierText =
                              modifier >= 0 ? '+$modifier' : '$modifier';
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: (isDark ? Colors.white : Colors.black)
                                  .withOpacity(0.08),
                              borderRadius: AppRadii.smallRadius,
                              border: Border.all(
                                color: (isDark ? Colors.white : Colors.black)
                                    .withOpacity(0.18),
                                width: 1,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.max,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  label,
                                  style: AppStyles.bodySmall(isDark).copyWith(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: AppStyles.textSecondary(isDark),
                                    height: 1.0,
                                    letterSpacing: 0.4,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '$score',
                                  style: AppStyles.body(isDark).copyWith(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                    height: 1.0,
                                    color: AppStyles.text(isDark),
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                ),
                                const SizedBox(height: 2),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Container(
                                    padding: AppSpacing.modifierChipDense,
                                    decoration: BoxDecoration(
                                      color: (modifier >= 0
                                              ? AppStyles.success
                                              : AppStyles.gameHighlightRed(
                                                  isDark))
                                          .withOpacity(0.18),
                                      borderRadius: AppRadii.smallRadius,
                                      border: Border.all(
                                        color: modifier >= 0
                                            ? AppStyles.success
                                                .withOpacity(0.3)
                                            : AppStyles.gameHighlightRed(
                                                    isDark)
                                                .withOpacity(0.3),
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      modifierText,
                                      style: textTheme.labelSmall?.copyWith(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w800,
                                        color: modifier >= 0
                                            ? AppStyles.success
                                            : AppStyles.gameHighlightRed(
                                                isDark),
                                        height: 1.0,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CharacterDetailHero extends StatelessWidget {
  final Character character;
  final bool isDark;
  final bool showMenu;
  final ValueChanged<String> onMenuSelected;

  const _CharacterDetailHero({
    required this.character,
    required this.isDark,
    required this.showMenu,
    required this.onMenuSelected,
  });

  /// Высота строки «аватар + имя» в компактном режиме.
  static const double _avatarRowHeight = 60;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: _avatarRowHeight,
              height: _avatarRowHeight,
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      width: character.isFavorite ? 2.5 : 0,
                      color: character.isFavorite
                          ? AppStyles.gold
                          : Colors.transparent,
                    ),
                  ),
                  padding: character.isFavorite
                      ? const EdgeInsets.all(2)
                      : EdgeInsets.zero,
                  child: AvatarWidget(
                    avatarUrl: character.portraitUrl,
                    username: character.name,
                    radius: 24,
                    isDark: isDark,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SizedBox(
                height: _avatarRowHeight,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, c) {
                          return _HeroAdaptiveName(
                            text: character.name,
                            maxWidth: c.maxWidth,
                            maxHeight: _avatarRowHeight,
                            isDark: isDark,
                          );
                        },
                      ),
                    ),
                    if (showMenu)
                      TooltipVisibility(
                        visible: false,
                        child: Semantics(
                          button: true,
                          label: AppStrings.characterCardMenuTooltip,
                          child: PopupMenuButton<String>(
                            padding: EdgeInsets.zero,
                            child: SizedBox(
                              width: 34,
                              height: 34,
                              child: Icon(
                                Icons.menu,
                                color: AppStyles.textSecondary(isDark),
                                size: 20,
                              ),
                            ),
                            onSelected: onMenuSelected,
                            itemBuilder: (context) => _characterCardMenuItems(
                              character: character,
                              isDark: isDark,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Flexible(
              fit: FlexFit.loose,
              child: ProfileRolePill(
                isDark: isDark,
                compact: true,
                text: character.characterClass,
                icon: Icons.person_outline,
                color: AppStyles.primaryAccent(isDark),
              ),
            ),
            const SizedBox(width: 4),
            Flexible(
              fit: FlexFit.loose,
              child: ProfileRolePill(
                isDark: isDark,
                compact: true,
                text: character.race,
                icon: Icons.face_outlined,
                color: AppStyles.bronze,
              ),
            ),
            const SizedBox(width: 4),
            Flexible(
              fit: FlexFit.loose,
              child: ProfileRolePill(
                isDark: isDark,
                compact: true,
                text: AppStrings.characterCardLevelShort(character.level),
                icon: Icons.military_tech,
                color: AppStyles.gold,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CombatMiniBadge extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;
  final bool isDark;

  const _CombatMiniBadge({
    required this.label,
    required this.value,
    required this.accent,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: accent.withOpacity(isDark ? 0.14 : 0.10),
          borderRadius: AppRadii.smallRadius,
          border: Border.all(color: accent.withOpacity(0.28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: AppStyles.bodySmall(isDark).copyWith(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: AppStyles.textSecondary(isDark),
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: AppStyles.body(isDark).copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: accent,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
