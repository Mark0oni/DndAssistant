import 'package:flutter/material.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/fantasy_decorations.dart';
import '../../../core/widgets/section_header.dart';
import '../../../domain/models/reference/reference_item_model.dart';
import '../../../core/constants/reference_constants.dart';
import '../../../core/constants/reference_filter_data.dart';

/// Виджеты для отображения секций детальной информации элементов
class ReferenceDetailSections {
  /// Построить секции данных в зависимости от категории
  static List<Widget> buildDataSections(
    ReferenceItem item,
    bool isDark,
    String categoryId,
  ) {
    switch (categoryId) {
      case ReferenceConstants.categorySpells:
        return _buildSpellData(item, isDark);
      case ReferenceConstants.categoryMonsters:
        return _buildMonsterData(item, isDark);
      case ReferenceConstants.categoryEquipment:
        return _buildEquipmentData(item, isDark);
      case ReferenceConstants.categoryFeats:
        return _buildFeatData(item, isDark);
      case ReferenceConstants.categoryConditions:
        return _buildConditionData(item, isDark);
      default:
        return [];
    }
  }

  static List<Widget> _buildSpellData(ReferenceItem item, bool isDark) {
    final info = <String, String>{};
    if (_hasData(item.data, 'level')) {
      info['Уровень'] = item.data['level'].toString();
    }
    if (_hasData(item.data, 'school')) {
      info['Школа'] = item.data['school'].toString();
    }
    if (_hasData(item.data, 'castingTime')) {
      info['Время накладывания'] = item.data['castingTime'].toString();
    }
    if (_hasData(item.data, 'range')) {
      info['Дистанция'] = item.data['range'].toString();
    }
    if (_hasData(item.data, 'components')) {
      info['Компоненты'] = item.data['components'].toString();
    }
    if (_hasData(item.data, 'duration')) {
      info['Длительность'] = item.data['duration'].toString();
    }
    if (item.data['concentration'] == 'yes') {
      info['Концентрация'] = 'Требуется';
    }
    if (item.data['ritual'] == 'yes') {
      info['Ритуал'] = 'Да';
    }

    return [
      SectionHeader(
        title: 'Информация о заклинании',
        subtitle: 'Основные параметры',
        icon: Icons.auto_awesome,
        isDark: isDark,
      ),
      AppStyles.spacingSmall,
      _buildInfoGrid(info, isDark),
      if (_hasData(item.data, 'higherLevel')) ...[
        AppStyles.spacingMedium,
        SectionHeader(
          title: 'На высших уровнях',
          subtitle: 'Усиленный эффект',
          icon: Icons.trending_up,
          isDark: isDark,
        ),
        AppStyles.spacingSmall,
        _buildTextCard(item.data['higherLevel'].toString(), isDark),
      ],
    ];
  }

  static List<Widget> _buildMonsterData(ReferenceItem item, bool isDark) {
    final basicInfo = <String, String>{};
    if (_hasData(item.data, 'size')) {
      basicInfo['Размер'] = item.data['size'].toString();
    }
    if (_hasData(item.data, 'type')) {
      final type = item.data['type'].toString();
      basicInfo['Тип'] = ReferenceFilterData.getMonsterTypeRu(type) ?? type;
    }
    if (_hasData(item.data, 'alignment')) {
      basicInfo['Мировоззрение'] = item.data['alignment'].toString();
    }
    if (_hasData(item.data, 'armorClass')) {
      basicInfo['Класс доспеха'] = item.data['armorClass'].toString();
    }
    if (_hasData(item.data, 'hitPoints')) {
      basicInfo['Очки здоровья'] = item.data['hitPoints'].toString();
    }
    if (_hasData(item.data, 'hitDice')) {
      basicInfo['Кости хитов'] = item.data['hitDice'].toString();
    }
    if (_hasData(item.data, 'speed')) {
      basicInfo['Скорость'] = _formatSpeed(item.data['speed']);
    }
    if (_hasData(item.data, 'challengeRating')) {
      basicInfo['Рейтинг опасности'] = item.data['challengeRating'].toString();
    }

    final abilities = _buildAbilitiesList(item.data);
    return [
      SectionHeader(
        title: 'Основная информация',
        subtitle: 'Характеристики существа',
        icon: Icons.info_outline,
        isDark: isDark,
      ),
      AppStyles.spacingSmall,
      _buildInfoGrid(basicInfo, isDark),
      if (abilities.isNotEmpty) ...[
        AppStyles.spacingMedium,
        SectionHeader(
          title: 'Характеристики',
          subtitle: 'Силовые показатели',
          icon: Icons.fitness_center,
          isDark: isDark,
        ),
        AppStyles.spacingSmall,
        _buildAbilitiesCard(abilities, isDark),
      ],
    ];
  }

  static List<Widget> _buildEquipmentData(ReferenceItem item, bool isDark) {
    final info = <String, String>{};
    if (_hasData(item.data, 'type')) {
      info['Тип'] = item.data['type'].toString();
    }
    if (_hasData(item.data, 'cost')) {
      info['Стоимость'] = item.data['cost'].toString();
    }
    if (_hasData(item.data, 'weight')) {
      info['Вес'] = item.data['weight'].toString();
    }
    if (_hasData(item.data, 'damage')) {
      info['Урон'] = item.data['damage'].toString();
    }
    if (_hasData(item.data, 'armorClass')) {
      info['Класс доспеха'] = item.data['armorClass'].toString();
    }

    return [
      SectionHeader(
        title: 'Характеристики',
        subtitle: 'Параметры предмета',
        icon: Icons.shield,
        isDark: isDark,
      ),
      AppStyles.spacingSmall,
      _buildInfoGrid(info, isDark),
      if (_hasData(item.data, 'properties') &&
          item.data['properties'] is List) ...[
        AppStyles.spacingMedium,
        SectionHeader(
          title: 'Свойства',
          subtitle: 'Особенности предмета',
          icon: Icons.stars,
          isDark: isDark,
        ),
        AppStyles.spacingSmall,
        _buildPropertiesList(
          (item.data['properties'] as List).map((e) => e.toString()).toList(),
          isDark,
        ),
      ],
    ];
  }

  static List<Widget> _buildFeatData(ReferenceItem item, bool isDark) {
    if (!_hasData(item.data, 'prerequisite')) return [];

    return [
      SectionHeader(
        title: 'Предварительные условия',
        subtitle: 'Требования для получения',
        icon: Icons.verified_user,
        isDark: isDark,
      ),
      AppStyles.spacingSmall,
      _buildTextCard(item.data['prerequisite'].toString(), isDark),
    ];
  }

  static List<Widget> _buildConditionData(ReferenceItem item, bool isDark) {
    if (!_hasData(item.data, 'effects') || item.data['effects'] is! List) {
      return [];
    }

    final effects =
        (item.data['effects'] as List).map((e) => e.toString()).toList();
    return [
      SectionHeader(
        title: 'Эффекты',
        subtitle: 'Воздействие состояния',
        icon: Icons.warning,
        isDark: isDark,
      ),
      AppStyles.spacingSmall,
      _buildListCard(effects, isDark),
    ];
  }

  // === Вспомогательные методы ===

  static bool _hasData(Map<String, dynamic> data, String key) {
    return data.containsKey(key) && data[key] != null && data[key] != '';
  }

  static String _formatSpeed(dynamic speed) {
    if (speed is Map) {
      return speed.entries.map((e) => '${e.key}: ${e.value}').join(', ');
    }
    return speed.toString();
  }

  static List<Map<String, dynamic>> _buildAbilitiesList(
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
      if (_hasData(data, entry.key) && data[entry.key] is int) {
        abilities[entry.value] = data[entry.key] as int;
      }
    }

    return abilities.entries
        .map((e) => {'name': e.key, 'value': e.value})
        .toList();
  }

  /// Построить сетку информационных блоков
  static Widget _buildInfoGrid(Map<String, String> info, bool isDark) {
    if (info.isEmpty) return const SizedBox.shrink();

    return FantasyCard(
      isDark: isDark,
      padding: const EdgeInsets.all(16),
      child: LayoutBuilder(
        builder: (context, constraints) {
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
                        padding: EdgeInsets.only(
                          bottom: entry.key < items.length - 1 ? 12 : 0,
                        ),
                        child: _buildInfoRow(entry.value, isDark),
                      ))
                  .toList(),
            );
          }

          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 3.5,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) =>
                _buildInfoRow(items[index], isDark),
          );
        },
      ),
    );
  }

  /// Получить иконку для параметра
  static IconData _getIconForKey(String key) {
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

  /// Построить строку информации (метка + значение) в стиле карточки друга
  static Widget _buildInfoRow(MapEntry<String, String> entry, bool isDark) {
    final icon = _getIconForKey(entry.key);

    // Стиль в духе FriendInfoRow
    final borderColor = isDark ? Colors.grey.shade700 : Colors.grey.shade300;
    final iconBgColor = isDark ? Colors.grey.shade800 : Colors.grey.shade100;
    final iconColor = isDark ? Colors.grey.shade300 : Colors.grey.shade700;
    final bgGradient = isDark
        ? [
            Colors.grey.shade800.withOpacity(0.4),
            Colors.grey.shade800.withOpacity(0.6),
          ]
        : [
            Colors.grey.shade100.withOpacity(0.6),
            Colors.grey.shade50.withOpacity(0.8),
          ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: bgGradient,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: borderColor,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.1 : 0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Иконка в декоративном контейнере
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: borderColor,
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              icon,
              size: 24,
              color: iconColor,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.key,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppStyles.textSecondary(isDark),
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 6),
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

  /// Построить карточку с текстом
  static Widget _buildTextCard(String text, bool isDark) {
    return FantasyCard(
      isDark: isDark,
      padding: const EdgeInsets.all(20),
      child: Text(
        text,
        style: AppStyles.body(isDark).copyWith(
          height: 1.6,
          fontSize: 15,
        ),
      ),
    );
  }

  /// Получить сокращенное название характеристики
  static String _getAbilityShortName(String abilityName) {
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

  /// Построить карточку со списком характеристик в стиле profile_screen
  static Widget _buildAbilitiesCard(
      List<Map<String, dynamic>> abilities, bool isDark) {
    return FantasyCard(
      isDark: isDark,
      padding: const EdgeInsets.all(20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final crossAxisCount = 3;
          final itemCount = abilities.length;
          final rowCount = (itemCount / crossAxisCount).ceil();
          final crossAxisSpacing = 6.0;
          final mainAxisSpacing = 6.0;

          final availableWidth = (constraints.maxWidth -
                  (crossAxisSpacing * (crossAxisCount - 1))) /
              crossAxisCount;

          final childAspectRatio = 1.15;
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
                final shortName = _getAbilityShortName(abilityName);
                final value = ability['value'] as int;
                final modifier = (value - 10) ~/ 2;
                final modifierText = modifier >= 0 ? '+$modifier' : '$modifier';

                return Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 6,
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
                      const SizedBox(height: 3),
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
                      const SizedBox(height: 2),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: modifier >= 0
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
                              color: modifier >= 0
                                  ? AppStyles.success.withOpacity(0.3)
                                  : AppStyles.error.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            modifierText,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: modifier >= 0
                                  ? AppStyles.success
                                  : AppStyles.error,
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

  /// Построить карточку со списком свойств
  static Widget _buildPropertiesList(List<String> properties, bool isDark) {
    return FantasyCard(
      isDark: isDark,
      padding: const EdgeInsets.all(20),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: properties.map((property) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppStyles.gold.withOpacity(isDark ? 0.25 : 0.2),
                  AppStyles.gold.withOpacity(isDark ? 0.15 : 0.1),
                ],
              ),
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

  /// Построить карточку со списком (маркированный список)
  static Widget _buildListCard(List<String> items, bool isDark) {
    return FantasyCard(
      isDark: isDark,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: items.map((item) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.only(top: 8, right: 12),
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [
                        AppStyles.primary,
                        AppStyles.primary.withOpacity(0.5),
                      ],
                    ),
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
