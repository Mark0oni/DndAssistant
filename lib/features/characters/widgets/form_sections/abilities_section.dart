import 'package:flutter/material.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/fantasy_decorations.dart';

/// Секция характеристик
class AbilitiesSection extends StatelessWidget {
  final Map<String, int> abilityScores;
  final VoidCallback onApplyStandardArray;
  final VoidCallback onRoll4d6;
  final Function(String, int) onAbilityChanged; // (abilityName, newValue)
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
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
              const SizedBox(width: 8),
              FantasyIconButton(
                icon: Icons.casino,
                onPressed: onRoll4d6,
                tooltip: AppStrings.roll4d6Tooltip,
                isDark: isDark,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        FantasyCard(
          isDark: isDark,
          padding: const EdgeInsets.all(20),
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
                      padding: const EdgeInsets.symmetric(
                        vertical: 6,
                        horizontal: 4,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            (isDark ? Colors.white : Colors.black)
                                .withOpacity(0.12),
                            (isDark ? Colors.white : Colors.black)
                                .withOpacity(0.06),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: (isDark ? Colors.white : Colors.black)
                              .withOpacity(0.18),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: (isDark ? Colors.black : Colors.white)
                                .withOpacity(0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            name,
                            style: AppStyles.bodySmall(isDark).copyWith(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppStyles.textSecondary(isDark),
                              height: 1.0,
                              letterSpacing: 0.5,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$value',
                            style: AppStyles.body(isDark).copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              height: 1.0,
                              color: AppStyles.text(isDark),
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 1),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: mod >= 0
                                    ? [
                                        AppStyles.success.withOpacity(0.25),
                                        AppStyles.success.withOpacity(0.15),
                                      ]
                                    : [
                                        AppStyles.error.withOpacity(0.25),
                                        AppStyles.error.withOpacity(0.15),
                                      ],
                              ),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: mod >= 0
                                    ? AppStyles.success.withOpacity(0.3)
                                    : AppStyles.error.withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              modifierText,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: mod >= 0
                                    ? AppStyles.success
                                    : AppStyles.error,
                                height: 1.0,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: 2),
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
                                  borderRadius: BorderRadius.circular(20),
                                  child: Container(
                                    width: 24,
                                    height: 24,
                                    padding: const EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                      gradient: value > 1
                                          ? LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                                AppStyles.primary
                                                    .withOpacity(0.25),
                                                AppStyles.primary
                                                    .withOpacity(0.15),
                                              ],
                                            )
                                          : null,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: value > 1
                                            ? AppStyles.primary.withOpacity(0.3)
                                            : AppStyles.steel.withOpacity(0.3),
                                        width: 1,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.remove,
                                      color: value > 1
                                          ? AppStyles.primary
                                          : AppStyles.textSecondary(isDark),
                                      size: 14,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: value < 20
                                      ? () => onAbilityChanged(
                                          name, (value + 1).clamp(1, 20))
                                      : null,
                                  borderRadius: BorderRadius.circular(20),
                                  child: Container(
                                    width: 24,
                                    height: 24,
                                    padding: const EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                      gradient: value < 20
                                          ? LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                                AppStyles.primary
                                                    .withOpacity(0.25),
                                                AppStyles.primary
                                                    .withOpacity(0.15),
                                              ],
                                            )
                                          : null,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: value < 20
                                            ? AppStyles.primary.withOpacity(0.3)
                                            : AppStyles.steel.withOpacity(0.3),
                                        width: 1,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.add,
                                      color: value < 20
                                          ? AppStyles.primary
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
