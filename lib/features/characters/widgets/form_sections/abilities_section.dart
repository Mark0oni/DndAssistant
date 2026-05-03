import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/section_toolbar.dart';
import '../../../../core/widgets/fantasy_decorations.dart';
import '../../../../core/widgets/app_surface.dart';
import '../../theory/character_creation_theory_help_button.dart';
import '../ability_spread_points_banner_card.dart';

/// Секция характеристик: тап по ячейке открывает числовой диалог на экране-родителе
class AbilitiesSection extends StatelessWidget {
  final Map<String, int> abilityScores;
  final VoidCallback onApplyStandardArray;
  final VoidCallback onRoll4d6;
  final Future<void> Function(String abilityNameRu) onAbilityTileTap;
  final bool isDark;

  /// Подстрочник у заголовка (зависит от режима: point buy или свободно)
  final String subtitleText;

  /// Счётчик очков; null — скрыть
  final AbilitySpreadPointsBanner? pointsBanner;

  /// Сброс к 8× и режиму PHB (только при создании персонажа)
  final VoidCallback? onResetToPointBuyBase;

  /// Теория по характеристикам («?» перед кнопками стандарта и кубиков)
  final VoidCallback? onTheoryHelp;

  const AbilitiesSection({
    super.key,
    required this.abilityScores,
    required this.onApplyStandardArray,
    required this.onRoll4d6,
    required this.onAbilityTileTap,
    required this.isDark,
    required this.subtitleText,
    this.pointsBanner,
    this.onResetToPointBuyBase,
    this.onTheoryHelp,
  });

  int _modifier(int score) => ((score - 10) / 2).floor();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final banner = pointsBanner;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionToolbar(
          title: AppStrings.abilitiesTitle,
          subtitle: subtitleText,
          icon: Icons.fitness_center,
          isDark: isDark,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (onTheoryHelp != null)
                CharacterCreationTheoryHelpButton(
                  onPressed: onTheoryHelp!,
                  tooltipLabel:
                      AppStrings.characterCreationTheoryHelpTooltipAbilities,
                  isDark: isDark,
                ),
              if (onTheoryHelp != null) AppSpacing.w8,
              FantasyIconButton(
                icon: Icons.grid_view,
                onPressed: onApplyStandardArray,
                tooltip: AppStrings.standardArrayTooltip,
                isDark: isDark,
              ),
              AppSpacing.w8,
              FantasyIconButton(
                icon: Icons.casino,
                onPressed: onRoll4d6,
                tooltip: AppStrings.roll4d6Tooltip,
                isDark: isDark,
              ),
              if (onResetToPointBuyBase != null) ...[
                AppSpacing.w8,
                FantasyIconButton(
                  icon: Icons.restart_alt_rounded,
                  onPressed: onResetToPointBuyBase,
                  tooltip: AppStrings.abilitiesResetPointBuyTooltip,
                  isDark: isDark,
                ),
              ],
            ],
          ),
        ),
        if (banner != null)
          AbilitySpreadPointsBannerCard(
            banner: banner,
            isDark: isDark,
          ),
        AppSpacing.gap12,
        AppSurface(
          isDark: isDark,
          variant: AppSurfaceVariant.card,
          padding: AppStyles.paddingLarge,
          child: LayoutBuilder(
            builder: (context, constraints) {
              const crossAxisCount = 3;
              final itemCount = abilityScores.length;
              final rowCount = (itemCount / crossAxisCount).ceil();
              const crossAxisSpacing = 6.0;
              const mainAxisSpacing = 6.0;
              const childAspectRatio = 0.88;

              double maxInnerW = constraints.maxWidth;
              if (!maxInnerW.isFinite) {
                maxInnerW = MediaQuery.sizeOf(context).width;
              }
              maxInnerW = maxInnerW.clamp(1.0, 1e6);
              final rowGapsWidth =
                  crossAxisSpacing * (crossAxisCount - 1);
              final availableWidth = math.max(
                1.0,
                (maxInnerW - rowGapsWidth) / crossAxisCount,
              );
              final itemHeight = math.max(
                1.0,
                availableWidth / childAspectRatio,
              );

              final totalHeight = math.max(
                1.0,
                itemHeight * rowCount +
                    mainAxisSpacing * (rowCount - 1),
              );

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
                  children: abilityScores.entries.map((e) {
                    final name = e.key;
                    final value = e.value;
                    final mod = _modifier(value);
                    final modifierText = mod >= 0 ? '+$mod' : '$mod';

                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => onAbilityTileTap(name),
                        borderRadius: AppRadii.smallRadius,
                        child: Container(
                          padding: AppSpacing.gridCellTight,
                          decoration: AppStyles.nestedTileDecoration(isDark),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                name,
                                style: textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppStyles.textSecondary(isDark),
                                  height: 1.1,
                                  letterSpacing: 0.2,
                                  fontSize: 11.5,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                softWrap: true,
                                overflow: TextOverflow.ellipsis,
                              ),
                              AppSpacing.gap2,
                              Text(
                                '$value',
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  height: 1.0,
                                  color: AppStyles.text(isDark),
                                ),
                                textAlign: TextAlign.center,
                              ),
                              AppSpacing.gap1,
                              Container(
                                padding: AppSpacing.modifierPill,
                                decoration: BoxDecoration(
                                  color: (mod >= 0
                                          ? AppStyles.success(isDark)
                                          : AppStyles.gameHighlightRed(isDark))
                                      .withValues(alpha: 0.18),
                                  borderRadius: AppRadii.smallRadius,
                                  border: Border.all(
                                    color: mod >= 0
                                        ? AppStyles.success(isDark)
                                            .withValues(alpha: 0.3)
                                        : AppStyles.gameHighlightRed(isDark)
                                            .withValues(alpha: 0.3),
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  modifierText,
                                  style: textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: mod >= 0
                                        ? AppStyles.success(isDark)
                                        : AppStyles.gameHighlightRed(isDark),
                                    height: 1.0,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
