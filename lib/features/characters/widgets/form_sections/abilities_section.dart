import 'package:flutter/material.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/section_toolbar.dart';
import '../../../../core/widgets/fantasy_decorations.dart';
import '../../../../core/widgets/app_surface.dart';

/// Секция характеристик
class AbilitiesSection extends StatelessWidget {
  final Map<String, int> abilityScores;
  final VoidCallback onApplyStandardArray;
  final VoidCallback onRoll4d6;
  final Function(String, int) onAbilityChanged; // (имя характеристики, новое значение)
  final bool isDark;

  const AbilitiesSection({
    super.key,
    required this.abilityScores,
    required this.onApplyStandardArray,
    required this.onRoll4d6,
    required this.onAbilityChanged,
    required this.isDark,
  });

  int _modifier(int score) => ((score - 10) / 2).floor();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionToolbar(
          title: AppStrings.abilitiesTitle,
          subtitle: AppStrings.abilitiesSubtitle,
          icon: Icons.fitness_center,
          isDark: isDark,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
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
            ],
          ),
        ),
        AppSpacing.gap12,
        AppSurface(
          isDark: isDark,
          variant: AppSurfaceVariant.card,
          padding: AppStyles.paddingLarge,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = 3;
              final itemCount = abilityScores.length;
              final rowCount = (itemCount / crossAxisCount).ceil();
              final crossAxisSpacing = 6.0;
              final mainAxisSpacing = 6.0;

              final availableWidth = (constraints.maxWidth -
                      (crossAxisSpacing * (crossAxisCount - 1))) /
                  crossAxisCount;

              final childAspectRatio = 0.95;
              final itemHeight = availableWidth / childAspectRatio;

              final totalHeight =
                  (itemHeight * rowCount) + (mainAxisSpacing * (rowCount - 1));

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

                    return Container(
                      padding: AppSpacing.gridCellTight,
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
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            name,
                            style: textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppStyles.textSecondary(isDark),
                              height: 1.0,
                              letterSpacing: 0.5,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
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
                                      ? AppStyles.success
                                      : AppStyles.gameHighlightRed(isDark))
                                  .withOpacity(0.18),
                              borderRadius: AppRadii.smallRadius,
                              border: Border.all(
                                color: mod >= 0
                                    ? AppStyles.success.withOpacity(0.3)
                                    : AppStyles.gameHighlightRed(isDark)
                                        .withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              modifierText,
                              style: textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: mod >= 0
                                    ? AppStyles.success
                                    : AppStyles.gameHighlightRed(isDark),
                                height: 1.0,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          AppSpacing.gap2,
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: value > 1
                                      ? () => onAbilityChanged(
                                          name, (value - 1).clamp(1, 20))
                                      : null,
                                  borderRadius: AppRadii.pillRadius,
                                  child: Container(
                                    width: 24,
                                    height: 24,
                                    padding: AppSpacing.inkIconInset,
                                    decoration: BoxDecoration(
                                      color: value > 1
                                          ? AppStyles.primaryAccent(isDark).withOpacity(0.18)
                                          : Colors.transparent,
                                      borderRadius: AppRadii.pillRadius,
                                      border: Border.all(
                                        color: value > 1
                                            ? AppStyles.primaryAccent(isDark).withOpacity(0.3)
                                            : AppStyles.steel.withOpacity(0.3),
                                        width: 1,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.remove,
                                      color: value > 1
                                          ? AppStyles.primaryAccent(isDark)
                                          : AppStyles.textSecondary(isDark),
                                      size: 14,
                                    ),
                                  ),
                                ),
                              ),
                              AppSpacing.w4,
                              Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: value < 20
                                      ? () => onAbilityChanged(
                                          name, (value + 1).clamp(1, 20))
                                      : null,
                                  borderRadius: AppRadii.pillRadius,
                                  child: Container(
                                    width: 24,
                                    height: 24,
                                    padding: AppSpacing.inkIconInset,
                                    decoration: BoxDecoration(
                                      color: value < 20
                                          ? AppStyles.primaryAccent(isDark).withOpacity(0.18)
                                          : Colors.transparent,
                                      borderRadius: AppRadii.pillRadius,
                                      border: Border.all(
                                        color: value < 20
                                            ? AppStyles.primaryAccent(isDark).withOpacity(0.3)
                                            : AppStyles.steel.withOpacity(0.3),
                                        width: 1,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.add,
                                      color: value < 20
                                          ? AppStyles.primaryAccent(isDark)
                                          : AppStyles.textSecondary(isDark),
                                      size: 14,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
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
