import 'package:flutter/material.dart';

import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/widgets/app_surface.dart';

/// Общие виджеты и утилиты для секций детальной справки.
class ReferenceDetailShared {
  ReferenceDetailShared._();

  static bool hasData(Map<String, dynamic> data, String key) {
    return data.containsKey(key) && data[key] != null && data[key] != '';
  }

  static String formatSpeed(dynamic speed) {
    if (speed is Map) {
      return speed.entries.map((e) => '${e.key}: ${e.value}').join(', ');
    }
    return speed.toString();
  }

  static List<Map<String, dynamic>> buildAbilitiesList(
      Map<String, dynamic> data) {
    final abilities = <String, int>{};
    final abilityNames = {
      'strength': 'Сила',
      'dexterity': 'Ловкость',
      'constitution': 'Телосложение',
      'intelligence': 'Интеллект',
      'wisdom': 'Мудрость',
      'charisma': 'Харизма',
    };

    for (final entry in abilityNames.entries) {
      if (hasData(data, entry.key) && data[entry.key] is int) {
        abilities[entry.value] = data[entry.key] as int;
      }
    }

    return abilities.entries
        .map((e) => {'name': e.key, 'value': e.value})
        .toList();
  }

  static Widget buildInfoGrid(
      BuildContext context, Map<String, String> info, bool isDark) {
    if (info.isEmpty) return const SizedBox.shrink();

    return AppSurface(
      isDark: isDark,
      variant: AppSurfaceVariant.card,
      padding: AppSpacing.medium,
      child: LayoutBuilder(
        builder: (layoutContext, constraints) {
          final isWide = constraints.maxWidth > 400;
          final crossAxisCount = isWide ? 2 : 1;
          final items = info.entries.toList();

          if (crossAxisCount == 1) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: items
                  .asMap()
                  .entries
                  .map((entry) => Padding(
                        padding: entry.key < items.length - 1
                            ? AppSpacing.padBottom12
                            : EdgeInsets.zero,
                        child: _buildInfoRow(context, entry.value, isDark),
                      ))
                  .toList(),
            );
          }

          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: AppSpacing.gridGap12,
              mainAxisSpacing: AppSpacing.gridGap12,
              childAspectRatio: 3.5,
            ),
            itemCount: items.length,
            itemBuilder: (gridContext, index) =>
                _buildInfoRow(gridContext, items[index], isDark),
          );
        },
      ),
    );
  }

  static IconData _iconForKey(String key) {
    final iconMap = {
      'Уровень': Icons.stars_rounded,
      'Школа': Icons.auto_awesome_rounded,
      'Время накладывания': Icons.timer_rounded,
      'Дистанция': Icons.near_me_rounded,
      'Компоненты': Icons.science_rounded,
      'Длительность': Icons.hourglass_empty_rounded,
      'Концентрация': Icons.center_focus_strong_rounded,
      'Ритуал': Icons.celebration_rounded,
      'Размер': Icons.aspect_ratio_rounded,
      'Тип': Icons.category_rounded,
      'Мировоззрение': Icons.psychology_rounded,
      'Класс доспеха': Icons.shield_rounded,
      'Очки здоровья': Icons.favorite_rounded,
      'Кости хитов': Icons.casino_rounded,
      'Скорость': Icons.speed_rounded,
      'Рейтинг опасности': Icons.dangerous_rounded,
      'Стоимость': Icons.attach_money_rounded,
      'Вес': Icons.scale_rounded,
      'Урон': Icons.flash_on_rounded,
      'Свойства': Icons.stars_rounded,
      'Характеристики': Icons.fitness_center_rounded,
    };
    return iconMap[key] ?? Icons.info_outline_rounded;
  }

  static Widget _buildInfoRow(
      BuildContext context, MapEntry<String, String> entry, bool isDark) {
    final icon = _iconForKey(entry.key);
    final textTheme = Theme.of(context).textTheme;

    final borderColor = isDark ? Colors.grey.shade700 : Colors.grey.shade300;
    final iconBgColor = isDark ? Colors.grey.shade800 : Colors.grey.shade100;
    final iconColor = isDark ? Colors.grey.shade300 : Colors.grey.shade700;
    final bgColor = (isDark ? Colors.grey.shade800 : Colors.grey.shade50)
        .withOpacity(isDark ? 0.50 : 0.70);

    return Container(
      padding: AppSpacing.medium,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadii.mediumRadius,
        border: Border.all(
          color: borderColor,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: AppRadii.smallRadius,
              border: Border.all(
                color: borderColor,
                width: 1,
              ),
            ),
            child: Icon(
              icon,
              size: 24,
              color: iconColor,
            ),
          ),
          AppSpacing.w16,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.key,
                  style: textTheme.labelSmall?.copyWith(
                    color: AppStyles.textSecondary(isDark),
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
                AppSpacing.gap6,
                Text(
                  entry.value,
                  style: AppStyles.body(isDark).copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget buildTextCard(
      BuildContext context, String text, bool isDark) {
    return AppSurface(
      isDark: isDark,
      variant: AppSurfaceVariant.card,
      padding: AppSpacing.large,
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppStyles.text(isDark),
              height: 1.6,
              fontSize: 15,
            ),
      ),
    );
  }

  static String _abilityShortName(String abilityName) {
    final shortNames = {
      'Сила': 'СИЛ',
      'Ловкость': 'ЛОВ',
      'Телосложение': 'ТЕЛ',
      'Интеллект': 'ИНТ',
      'Мудрость': 'МУД',
      'Харизма': 'ХАР',
    };
    return shortNames[abilityName] ?? abilityName;
  }

  static Widget buildAbilitiesCard(
      BuildContext context, List<Map<String, dynamic>> abilities, bool isDark) {
    final textTheme = Theme.of(context).textTheme;
    return AppSurface(
      isDark: isDark,
      variant: AppSurfaceVariant.card,
      padding: AppSpacing.large,
      child: LayoutBuilder(
        builder: (context, constraints) {
          const crossAxisCount = 3;
          final itemCount = abilities.length;
          final rowCount = (itemCount / crossAxisCount).ceil();
          const crossAxisSpacing = AppSpacing.gridGap6;
          const mainAxisSpacing = AppSpacing.gridGap6;

          final availableWidth = (constraints.maxWidth -
                  (crossAxisSpacing * (crossAxisCount - 1))) /
              crossAxisCount;

          const childAspectRatio = 1.15;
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
              children: abilities.map((ability) {
                final abilityName = ability['name'] as String;
                final shortName = _abilityShortName(abilityName);
                final value = ability['value'] as int;
                final modifier = (value - 10) ~/ 2;
                final modifierText = modifier >= 0 ? '+$modifier' : '$modifier';

                return Container(
                  padding: AppSpacing.levelStepperPanel,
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
                      Flexible(
                        child: Text(
                          shortName,
                          style: AppStyles.bodySmall(isDark).copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppStyles.textSecondary(isDark),
                            height: 1.0,
                            letterSpacing: 0.5,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      AppSpacing.gap3,
                      Flexible(
                        child: Text(
                          '$value',
                          style: AppStyles.body(isDark).copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            height: 1.0,
                            color: AppStyles.text(isDark),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      AppSpacing.gap2,
                      Flexible(
                        child: Container(
                          padding: AppSpacing.modifierChipDense,
                          decoration: BoxDecoration(
                            color: (modifier >= 0
                                    ? AppStyles.success
                                    : AppStyles.gameHighlightRed(isDark))
                                .withOpacity(0.18),
                            borderRadius: AppRadii.smallRadius,
                            border: Border.all(
                              color: modifier >= 0
                                  ? AppStyles.success.withOpacity(0.3)
                                  : AppStyles.gameHighlightRed(isDark)
                                      .withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            modifierText,
                            style: textTheme.labelSmall?.copyWith(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: modifier >= 0
                                  ? AppStyles.success
                                  : AppStyles.gameHighlightRed(isDark),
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
    );
  }

  static Widget buildPropertiesList(
      BuildContext context, List<String> properties, bool isDark) {
    return AppSurface(
      isDark: isDark,
      variant: AppSurfaceVariant.card,
      padding: AppSpacing.large,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: properties.map((property) {
          return Container(
            padding: AppSpacing.horizontalSmall,
            decoration: BoxDecoration(
              color: AppStyles.gold.withOpacity(isDark ? 0.18 : 0.12),
              borderRadius: AppStyles.borderRadiusMediumValue,
              border: Border.all(
                color: AppStyles.gold.withOpacity(0.4),
                width: 1,
              ),
            ),
            child: Text(
              property,
              style: AppStyles.bodySmall(isDark).copyWith(
                fontWeight: FontWeight.w700,
                color: AppStyles.gold,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  static Widget buildListCard(
      BuildContext context, List<String> items, bool isDark) {
    return AppSurface(
      isDark: isDark,
      variant: AppSurfaceVariant.card,
      padding: AppSpacing.large,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: items.map((item) {
          return Padding(
            padding: AppSpacing.padBottom12,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  margin: AppSpacing.listBulletMargin,
                  decoration: BoxDecoration(
                    color: AppStyles.primaryAccent(isDark).withOpacity(0.7),
                    shape: BoxShape.circle,
                  ),
                ),
                Expanded(
                  child: Text(
                    item,
                    style: AppStyles.body(isDark).copyWith(
                      height: 1.6,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
