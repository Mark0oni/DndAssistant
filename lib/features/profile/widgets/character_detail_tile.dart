import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/character_provider.dart';
import '../../../providers/session_provider.dart';
import '../../../domain/models/character/character_model.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/character_class_icon.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../features/characters/screens/character_sheet_screen.dart';
import 'avatar_widget.dart';
import 'profile_role_pill.dart';

/// Подбирает размер шрифта, чтобы имя влезло в [maxWidth]×[maxHeight] с переносами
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
            color: AppStyles.gold(isDark),
          ),
          AppSpacing.w12,
          Expanded(
            child: Text(
              favoriteLabel,
              style: AppStyles.body(isDark).copyWith(
                fontWeight: FontWeight.w600,
              ),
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
              style: AppStyles.body(isDark).copyWith(
                color: AppStyles.destructiveControlColor(isDark),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    ),
  ];
}

/// Меню карточки персонажа снизу (как у атак/инвентаря на листе)
Future<String?> _showCharacterCardActionBottomSheet({
  required BuildContext context,
  required Character character,
  required bool isDark,
}) {
  final favoriteLabel = character.isFavorite
      ? AppStrings.characterCardMenuRemoveFavorite
      : AppStrings.characterCardMenuAddFavorite;
  final deleteHue = AppStyles.destructiveControlColor(isDark);

  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppStyles.card(isDark),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadii.large),
      ),
    ),
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: Icon(
              character.isFavorite ? Icons.star : Icons.star_outline,
              color: AppStyles.gold(isDark),
            ),
            title: Text(
              favoriteLabel,
              style: AppStyles.body(isDark).copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            onTap: () => Navigator.pop(ctx, 'favorite'),
          ),
          ListTile(
            leading: Icon(Icons.delete_outline, color: deleteHue),
            title: Text(
              AppStrings.delete,
              style: AppStyles.body(isDark).copyWith(
                color: deleteHue,
                fontWeight: FontWeight.w700,
              ),
            ),
            onTap: () => Navigator.pop(ctx, 'delete'),
          ),
        ],
      ),
    ),
  );
}

/// Детальный виджет элемента списка персонажей с полной информацией
class CharacterDetailTile extends StatelessWidget {
  final Character character;
  final bool isDark;
  final bool showMenu;
  final VoidCallback? onTap;

  /// Компактная карточка для профиля: имя, класс/раса/уровень, показатели, характеристики; меню снизу
  final bool profileCompact;

  /// Выбранная строка в диалоге выбора (рамка только если не избранное — у избранных остаётся золото)
  final bool isSelected;

  const CharacterDetailTile({
    super.key,
    required this.character,
    required this.isDark,
    this.showMenu = true,
    this.onTap,
    this.profileCompact = false,
    this.isSelected = false,
  });

  Future<void> _handleDelete(BuildContext context) async {
    final id = character.id;
    if (id == null || !context.mounted) return;
    final sessionProvider = context.read<SessionProvider>();
    await context.read<CharacterProvider>().delete(
          id,
          sessionProvider: sessionProvider,
        );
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
    if (percentage > 0.5) return AppStyles.success(isDark);
    if (percentage > 0.25) return AppStyles.warning(isDark);
    return AppStyles.gameHighlightRed(isDark);
  }

  Future<void> _openProfileMenu(BuildContext context) async {
    final action = await _showCharacterCardActionBottomSheet(
      context: context,
      character: character,
      isDark: isDark,
    );
    if (!context.mounted || action == null) return;
    await _onMenuAction(context, action);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hpColor = _getHpColor(character.currentHp, character.maxHp, isDark);

    const abilityLabels = {
      'str': AppStrings.referenceAbilityStrengthShort,
      'dex': AppStrings.referenceAbilityDexterityShort,
      'con': AppStrings.referenceAbilityConstitutionShort,
      'int': AppStrings.referenceAbilityIntelligenceShort,
      'wis': AppStrings.referenceAbilityWisdomShort,
      'cha': AppStrings.referenceAbilityCharismaShort,
    };

    final tileRadius = AppStyles.borderRadiusMediumValue;

    Future<void> defaultOnTap() async {
      final changed = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => CharacterSheetScreen(character: character),
        ),
      );
      if (!context.mounted || changed != true) return;
      await context.read<CharacterProvider>().loadAll(force: true);
    }

    final contentPadding = profileCompact
        ? const EdgeInsets.symmetric(horizontal: 10, vertical: 6)
        : const EdgeInsets.symmetric(horizontal: 10, vertical: 8);

    final coreStatsRow = Row(
      children: [
        _CoreStatMiniBadge(
          label: AppStrings.hpShort,
          value: '${character.currentHp}/${character.maxHp}',
          accent: hpColor,
          isDark: isDark,
        ),
        const SizedBox(width: 6),
        _CoreStatMiniBadge(
          label: AppStrings.acShort,
          value: '${character.armorClass}',
          accent: Colors.grey,
          isDark: isDark,
        ),
        const SizedBox(width: 6),
        _CoreStatMiniBadge(
          label: AppStrings.referenceSpeed,
          value: '${character.speed}',
          accent: AppStyles.info,
          isDark: isDark,
        ),
      ],
    );

    final favoriteBorder =
        character.isFavorite ? AppStyles.gold(isDark) : null;
    final primarySelectionBorder =
        isSelected && !character.isFavorite ? AppStyles.primaryAccent(isDark) : null;

    return Material(
      color: AppStyles.transparent,
      child: AppSurface(
        isDark: isDark,
        variant: AppSurfaceVariant.subtle,
        borderRadius: tileRadius,
        borderOverride: primarySelectionBorder ?? favoriteBorder,
        borderWidth: primarySelectionBorder != null || favoriteBorder != null
            ? 2.0
            : 1.0,
        child: InkWell(
          borderRadius: tileRadius,
          onTap: onTap ?? defaultOnTap,
          child: Padding(
            padding: contentPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (profileCompact)
                  _CharacterDetailHeroProfileCompact(
                    character: character,
                    isDark: isDark,
                    showMenu: showMenu,
                    onOpenMenu:
                        showMenu ? () => _openProfileMenu(context) : null,
                    showSelectionCheck: isSelected,
                  )
                else
                  _CharacterDetailHero(
                    character: character,
                    isDark: isDark,
                    showMenu: showMenu,
                    onMenuSelected: (value) => _onMenuAction(context, value),
                  ),
                const SizedBox(height: 8),
                coreStatsRow,
                SizedBox(height: profileCompact ? 6 : 8),
                if (profileCompact)
                  _AbilityStripProfileCompact(
                    character: character,
                    isDark: isDark,
                    abilityLabels: abilityLabels,
                  )
                else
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
                              decoration:
                                  AppStyles.nestedTileDecoration(isDark),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.max,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    label,
                                    style: textTheme.labelSmall?.copyWith(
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
                                    style: textTheme.bodyMedium?.copyWith(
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
                                                ? AppStyles.success(isDark)
                                                : AppStyles.gameHighlightRed(
                                                    isDark))
                                            .withOpacity(0.18),
                                        borderRadius: AppRadii.smallRadius,
                                        border: Border.all(
                                          color: modifier >= 0
                                              ? AppStyles.success(isDark)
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
                                          fontWeight: FontWeight.w800,
                                          color: modifier >= 0
                                              ? AppStyles.success(isDark)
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

/// Компактная шапка профиля: имя + pills; меню — [Icons.more_vert] и нижний лист
class _CharacterDetailHeroProfileCompact extends StatelessWidget {
  final Character character;
  final bool isDark;
  final bool showMenu;
  final VoidCallback? onOpenMenu;
  final bool showSelectionCheck;

  const _CharacterDetailHeroProfileCompact({
    required this.character,
    required this.isDark,
    required this.showMenu,
    required this.onOpenMenu,
    this.showSelectionCheck = false,
  });

  static const double _avatarBox = 48;

  @override
  Widget build(BuildContext context) {
    final className = character.characterClass.trim();
    final raceName = character.race.trim();
    final classIcon =
        className.isNotEmpty ? characterClassIcon(className) : Icons.person;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: _avatarBox,
          height: _avatarBox,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  width: character.isFavorite ? 2.5 : 0,
                  color: character.isFavorite
                      ? AppStyles.gold(isDark)
                      : Colors.transparent,
                ),
              ),
              padding: character.isFavorite
                  ? const EdgeInsets.all(2)
                  : EdgeInsets.zero,
              child: AvatarWidget(
                avatarUrl: character.portraitUrl,
                username: character.name,
                radius: 20,
                isDark: isDark,
                placeholderIcon: character.characterClass.trim().isNotEmpty
                    ? characterClassIcon(character.characterClass)
                    : null,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                character.name,
                style: AppStyles.titleMedium(isDark).copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                  fontSize: 16,
                  color: AppStyles.text(isDark),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 10,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (className.isNotEmpty)
                    _HeroMetaInline(
                      isDark: isDark,
                      icon: classIcon,
                      text: className,
                    ),
                  if (raceName.isNotEmpty)
                    _HeroMetaInline(
                      isDark: isDark,
                      icon: Icons.face_outlined,
                      text: raceName,
                    ),
                  _HeroMetaInline(
                    isDark: isDark,
                    icon: Icons.military_tech,
                    text: AppStrings.characterCardLevelShort(character.level),
                    iconColor: AppStyles.gold(isDark),
                  ),
                  if (character.isFavorite)
                    Tooltip(
                      message: AppStrings.charactersFavoritesBadgeHint,
                      child: Icon(
                        Icons.star_rounded,
                        size: 18,
                        color: AppStyles.gold(isDark),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (showSelectionCheck) ...[
          AppSpacing.w8,
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Container(
              padding: AppSpacing.inkIconInsetMedium,
              decoration: BoxDecoration(
                color: AppStyles.primaryAccent(isDark),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check,
                color: Colors.white,
                size: 16,
              ),
            ),
          ),
        ],
        if (showMenu && onOpenMenu != null)
          Semantics(
            button: true,
            label: AppStrings.characterCardMenuTooltip,
            child: IconButton(
              onPressed: onOpenMenu,
              tooltip: AppStrings.characterCardMenuTooltip,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(
                minWidth: 40,
                minHeight: 40,
              ),
              icon: Icon(
                Icons.more_vert,
                color: AppStyles.textSecondary(isDark),
                size: 22,
              ),
            ),
          ),
      ],
    );
  }
}

class _HeroMetaInline extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final String text;
  final Color? iconColor;

  const _HeroMetaInline({
    required this.isDark,
    required this.icon,
    required this.text,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppStyles.textSecondary(isDark);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 16,
          color: iconColor ?? color,
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
                height: 1.1,
              ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _AbilityStripProfileCompact extends StatelessWidget {
  final Character character;
  final bool isDark;
  final Map<String, String> abilityLabels;

  const _AbilityStripProfileCompact({
    required this.character,
    required this.isDark,
    required this.abilityLabels,
  });

  static const _order = ['str', 'dex', 'con', 'int', 'wis', 'cha'];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < _order.length; i++) ...[
          if (i > 0) const SizedBox(width: 3),
          Expanded(
            child: _AbilityStripCell(
              label: abilityLabels[_order[i]]!,
              score: character.abilityScores[_order[i]] ?? 10,
              isDark: isDark,
              textTheme: textTheme,
            ),
          ),
        ],
      ],
    );
  }
}

class _AbilityStripCell extends StatelessWidget {
  final String label;
  final int score;
  final bool isDark;
  final TextTheme textTheme;

  const _AbilityStripCell({
    required this.label,
    required this.score,
    required this.isDark,
    required this.textTheme,
  });

  @override
  Widget build(BuildContext context) {
    final modifier = ((score - 10) / 2).floor();
    final modifierText = modifier >= 0 ? '+$modifier' : '$modifier';
    final modColor = modifier >= 0
        ? AppStyles.success(isDark)
        : AppStyles.gameHighlightRed(isDark);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 5),
      decoration: AppStyles.nestedTileDecoration(isDark),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppStyles.textSecondary(isDark),
              height: 1.0,
              fontSize: 10,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            '$score',
            style: textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w900,
              height: 1.0,
              color: AppStyles.text(isDark),
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
          ),
          const SizedBox(height: 1),
          Text(
            modifierText,
            style: textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.0,
              fontSize: 10,
              color: modColor,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
          ),
        ],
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

  /// Высота строки «аватар + имя» в компактном режиме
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
                          ? AppStyles.gold(isDark)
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
                    placeholderIcon: character.characterClass.trim().isNotEmpty
                        ? characterClassIcon(character.characterClass)
                        : null,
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
                icon: characterClassIcon(character.characterClass),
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
                color: AppStyles.gold(isDark),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CoreStatMiniBadge extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;
  final bool isDark;

  const _CoreStatMiniBadge({
    required this.label,
    required this.value,
    required this.accent,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final frame = AppStyles.textSecondary(isDark);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: frame.withValues(alpha: isDark ? 0.14 : 0.10),
          borderRadius: AppRadii.smallRadius,
          border: Border.all(
            color: frame.withValues(alpha: isDark ? 0.30 : 0.38),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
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
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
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
