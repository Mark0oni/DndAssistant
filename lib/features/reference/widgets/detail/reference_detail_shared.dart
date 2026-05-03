import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/reference_constants.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/widgets/app_surface.dart';
import '../../content/reference_game_terms_localizer.dart';
import '../../content/reference_human_readable_dictionary.dart';

/// Общие виджеты и утилиты для секций детальной справки
class ReferenceDetailShared {
  ReferenceDetailShared._();

  static ({String title, String subtitle, IconData icon, Color accent})
      categoryStyle(String categoryId, bool isDark) {
    switch (categoryId) {
      case ReferenceConstants.categorySpells:
        return (
          title: 'Магия',
          subtitle: 'Заклинания, школы и эффекты',
          icon: Icons.auto_awesome_rounded,
          accent: Colors.deepPurpleAccent,
        );
      case ReferenceConstants.categoryMonsters:
        return (
          title: 'Бой',
          subtitle: 'Черты, действия и тактика существа',
          icon: Icons.pets_rounded,
          accent: AppStyles.gameHighlightRed(isDark),
        );
      case ReferenceConstants.categoryEquipment:
        return (
          title: 'Снаряжение',
          subtitle: 'Параметры предметов и свойства',
          icon: Icons.shield_rounded,
          accent: AppStyles.gold(isDark),
        );
      case ReferenceConstants.categoryFeats:
        return (
          title: 'Умения',
          subtitle: 'Требования и преимущества',
          icon: Icons.stars_rounded,
          accent: const Color(0xFF43A047),
        );
      case ReferenceConstants.categoryConditions:
        return (
          title: 'Состояния',
          subtitle: 'Ограничения и игровые эффекты',
          icon: Icons.warning_amber_rounded,
          accent: const Color(0xFF00ACC1),
        );
      case ReferenceConstants.categoryBeginnerRules:
        return (
          title: 'Правила для новичка',
          subtitle: 'База D&D 5e в понятном формате',
          icon: Icons.school_rounded,
          // Используем тот же акцент, что и у раздела заклинаний,
          // чтобы визуально совпадал принцип оформления reference-экранов
          accent: Colors.deepPurpleAccent,
        );
      case ReferenceConstants.categoryFavorites:
        // Совпадает с [ReferenceCategoryTile] для этой категории
        return (
          title: AppStrings.referenceSectionFavoritesTitle,
          subtitle: AppStrings.referenceSectionFavoritesSubtitle,
          icon: Icons.star_rounded,
          accent: AppStyles.gold(isDark),
        );
      default:
        return (
          title: 'Справочник',
          subtitle: 'Игровая информация',
          icon: Icons.menu_book_rounded,
          accent: AppStyles.primaryAccent(isDark),
        );
    }
  }

  static Widget buildCategoryBanner(
    BuildContext context, {
    required String categoryId,
    required bool isDark,
  }) {
    final style = categoryStyle(categoryId, isDark);
    return Container(
      padding: AppSpacing.symmetricH16V12,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            style.accent.withOpacity(isDark ? 0.25 : 0.16),
            style.accent.withOpacity(isDark ? 0.12 : 0.08),
          ],
        ),
        borderRadius: AppRadii.mediumRadius,
        border: Border.all(
          color: style.accent.withOpacity(0.45),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: style.accent.withOpacity(0.20),
              borderRadius: AppRadii.smallRadius,
            ),
            child: Icon(style.icon, color: style.accent),
          ),
          AppSpacing.w10,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  style.title,
                  style: AppStyles.titleMedium(isDark).copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  style.subtitle,
                  style: AppStyles.bodySmall(isDark).copyWith(
                    color: AppStyles.textSecondary(isDark),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static bool hasData(Map<String, dynamic> data, String key) {
    return data.containsKey(key) && data[key] != null && data[key] != '';
  }

  static String formatSpeed(dynamic speed) {
    if (speed is Map) {
      String mapSpeedKey(String key) {
        switch (key.toLowerCase()) {
          case 'walk':
            return AppStrings.movementWalk;
          case 'fly':
            return AppStrings.movementFly;
          case 'swim':
            return AppStrings.movementSwim;
          case 'climb':
            return AppStrings.movementClimb;
          case 'burrow':
            return AppStrings.movementBurrow;
          default:
            return formatHumanReadableText(key, capitalize: true);
        }
      }

      return speed.entries
          .map((e) =>
              '${mapSpeedKey(e.key.toString())}: ${formatHumanReadableText(e.value.toString())}')
          .join(', ');
    }
    return formatHumanReadableText(speed.toString());
  }

  static List<String> toStringList(dynamic value) {
    if (value == null) return const [];
    if (value is List) {
      return value.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
    }
    final text = value.toString();
    if (text.trim().isEmpty) return const [];
    return [text];
  }

  /// Приводит сырой текст API/кэша к человекочитаемому виду для UI
  static String formatHumanReadableText(
    String input, {
    bool capitalize = false,
  }) {
    var text = input.trim();
    if (text.isEmpty) return text;

    // Убираем обрамляющие скобки/кавычки от сериализованных значений
    if ((text.startsWith('{') && text.endsWith('}')) ||
        (text.startsWith('[') && text.endsWith(']')) ||
        (text.startsWith('"') && text.endsWith('"'))) {
      text = text.substring(1, text.length - 1).trim();
    }

    // Нормализуем "json-подобные" строки вида:
    // "deception":8, "insight":4 -> deception: 8, insight: 4
    text = text.replaceAllMapped(
      RegExp(r'"\s*([^"]+?)\s*"(?=\s*:)'),
      (match) => match.group(1)?.trim() ?? '',
    );
    text = text.replaceAllMapped(
      RegExp(r':\s*"?([^",]+?)"?(?=,|$)'),
      (match) {
        final raw = match.group(1)?.trim() ?? '';
        final mapped =
            ReferenceHumanReadableDictionary.valueMap[raw.toLowerCase()];
        final value = mapped ?? raw;
        return ': $value';
      },
    );

    text = _stripMarkdown(text);

    text = text
        .replaceAll('_', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(' ,', ',')
        .replaceAll(' .', '.')
        .trim();

    // Нормализуем частые булевые/служебные значения
    final lower = text.toLowerCase();
    if (lower == 'true' || lower == 'yes')
      return AppStrings.referenceFiltersYes;
    if (lower == 'false' || lower == 'no') return AppStrings.referenceFiltersNo;
    if (lower == 'none' || lower == 'null' || lower == 'n/a')
      return AppStrings.dash;

    final mapped = ReferenceHumanReadableDictionary.valueMap[lower];
    if (mapped != null) {
      text = mapped;
    }

    // Локальная нормализация CSV-подобных списков: "acid, fire, cold"
    if (text.contains(',')) {
      final parts = text
          .split(',')
          .map((part) => part.trim())
          .where((part) => part.isNotEmpty)
          .toList(growable: false);
      if (parts.length > 1) {
        final localizedParts = parts.map((part) {
          final direct =
              ReferenceHumanReadableDictionary.valueMap[part.toLowerCase()];
          final chunk = direct ?? part;
          return ReferenceGameTermsLocalizer.localize(chunk);
        }).toList(growable: false);
        text = localizedParts.join(', ');
      }
    }

    text = ReferenceGameTermsLocalizer.localize(text);

    if (capitalize && text.isNotEmpty) {
      return '${text[0].toUpperCase()}${text.substring(1)}';
    }
    return text;
  }

  static String _stripMarkdown(String input) {
    var text = input;
    if (text.isEmpty) return text;

    // Ссылки markdown: [текст](url) -> текст
    text = text.replaceAllMapped(
      RegExp(r'\[([^\]]+)\]\(([^)]+)\)'),
      (m) => (m.group(1) ?? '').trim(),
    );

    // Строковый код в одну линию и блоки fenced code из markdown
    text = text.replaceAllMapped(RegExp(r'```([\s\S]*?)```'), (m) {
      return (m.group(1) ?? '').trim();
    });
    text = text.replaceAllMapped(RegExp(r'`([^`]+)`'), (m) {
      return (m.group(1) ?? '').trim();
    });

    // Заголовки markdown (#, ##, ...)
    text = text.replaceAllMapped(
      RegExp(r'^\s{0,3}#{1,6}\s*(.+)$', multiLine: true),
      (m) => (m.group(1) ?? '').trim(),
    );

    // Цитаты markdown
    text = text.replaceAllMapped(
      RegExp(r'^\s{0,3}>\s?(.*)$', multiLine: true),
      (m) => (m.group(1) ?? '').trim(),
    );

    // Жирный/курсив/зачеркнутый
    text = text.replaceAllMapped(
      RegExp(r'\*\*([\s\S]*?)\*\*'),
      (m) => (m.group(1) ?? '').trim(),
    );
    text = text.replaceAllMapped(
      RegExp(r'__([\s\S]*?)__'),
      (m) => (m.group(1) ?? '').trim(),
    );
    text = text.replaceAllMapped(
      RegExp(r'(?<=\s|^)\*([^*\n]+)\*(?=\s|$)'),
      (m) => (m.group(1) ?? '').trim(),
    );
    text = text.replaceAllMapped(
      RegExp(r'(?<=\s|^)_([^_\n]+)_(?=\s|$)'),
      (m) => (m.group(1) ?? '').trim(),
    );
    text = text.replaceAllMapped(
      RegExp(r'~~([\s\S]*?)~~'),
      (m) => (m.group(1) ?? '').trim(),
    );

    // Горизонтальные линии
    text = text.replaceAll(RegExp(r'^\s*([-*_]\s*){3,}$', multiLine: true), '');

    // Markdown-списки в начале строк (*, -, +, 1.)
    text = text.replaceAll(RegExp(r'^\s*[*+-]\s+', multiLine: true), '');
    text = text.replaceAll(RegExp(r'^\s*\d+\.\s+', multiLine: true), '');

    // Убираем служебные плейсхолдеры вида "$1:" / "$2" после некорректного шаблона
    text = text.replaceAll(RegExp(r'\$\d+\s*:\s*'), '');
    text = text.replaceAll(RegExp(r'\$\d+'), '');

    return text;
  }

  static List<Map<String, dynamic>> buildAbilitiesList(
      Map<String, dynamic> data) {
    final abilities = <String, int>{};
    final abilityNames = {
      'strength': AppStrings.referenceAbilityStrength,
      'dexterity': AppStrings.referenceAbilityDexterity,
      'constitution': AppStrings.referenceAbilityConstitution,
      'intelligence': AppStrings.referenceAbilityIntelligence,
      'wisdom': AppStrings.referenceAbilityWisdom,
      'charisma': AppStrings.referenceAbilityCharisma,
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
    BuildContext context,
    Map<String, String> info,
    bool isDark, {
    bool forceSingleColumn = false,
  }) {
    if (info.isEmpty) return const SizedBox.shrink();

    return AppSurface(
      isDark: isDark,
      variant: AppSurfaceVariant.card,
      padding: AppSpacing.medium,
      child: LayoutBuilder(
        builder: (layoutContext, constraints) {
          final isWide = constraints.maxWidth > 400;
          final crossAxisCount = forceSingleColumn ? 1 : (isWide ? 2 : 1);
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
      AppStrings.referenceAbilityStrength: Icons.fitness_center_rounded,
      AppStrings.referenceAbilityDexterity: Icons.fitness_center_rounded,
      AppStrings.referenceAbilityConstitution: Icons.fitness_center_rounded,
      AppStrings.referenceAbilityIntelligence: Icons.fitness_center_rounded,
      AppStrings.referenceAbilityWisdom: Icons.fitness_center_rounded,
      AppStrings.referenceAbilityCharisma: Icons.fitness_center_rounded,
      AppStrings.levelShort: Icons.stars_rounded,
      AppStrings.schoolShort: Icons.auto_awesome_rounded,
      AppStrings.referenceCastingTime: Icons.timer_rounded,
      AppStrings.referenceRange: Icons.near_me_rounded,
      AppStrings.referenceComponents: Icons.science_rounded,
      AppStrings.referenceDuration: Icons.hourglass_empty_rounded,
      AppStrings.referenceConcentration: Icons.center_focus_strong_rounded,
      AppStrings.referenceRitual: Icons.celebration_rounded,
      AppStrings.referenceSize: Icons.aspect_ratio_rounded,
      AppStrings.typeShort: Icons.category_rounded,
      AppStrings.referenceAlignment: Icons.psychology_rounded,
      AppStrings.referenceArmorClass: Icons.shield_rounded,
      AppStrings.referenceHitPoints: Icons.favorite_rounded,
      AppStrings.referenceHitDice: Icons.casino_rounded,
      AppStrings.referenceSpeed: Icons.speed_rounded,
      AppStrings.referenceChallengeRating: Icons.dangerous_rounded,
      AppStrings.referenceSenses: Icons.visibility_rounded,
      AppStrings.referenceLanguages: Icons.translate_rounded,
      AppStrings.skills: Icons.psychology_alt_rounded,
      AppStrings.savingThrows: Icons.verified_user_rounded,
      AppStrings.referenceDamageResistances: Icons.health_and_safety_rounded,
      AppStrings.referenceDamageImmunities: Icons.shield_moon_rounded,
      AppStrings.referenceConditionImmunities: Icons.block_rounded,
      AppStrings.referenceCost: Icons.attach_money_rounded,
      AppStrings.referenceWeight: Icons.scale_rounded,
      AppStrings.referenceDamage: Icons.flash_on_rounded,
      AppStrings.referenceProperties: Icons.stars_rounded,
      AppStrings.referenceAbilities: Icons.fitness_center_rounded,
    };
    return iconMap[key] ?? Icons.info_outline_rounded;
  }

  static Widget _buildInfoRow(
      BuildContext context, MapEntry<String, String> entry, bool isDark) {
    final icon = _iconForKey(entry.key);
    final textTheme = Theme.of(context).textTheme;
    final formattedValue = _formatInfoValue(entry.key, entry.value);

    final borderColor =
        isDark ? Colors.grey.shade700 : AppStyles.nestedTileBorderColor(isDark);
    final iconBgColor =
        isDark ? Colors.grey.shade800 : AppStyles.iconBackgroundLight;
    final iconColor = isDark ? Colors.grey.shade300 : AppStyles.bronze;
    final bgColor = isDark
        ? Colors.grey.shade800.withOpacity(0.50)
        : AppStyles.nestedTileFill(isDark);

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
                  mapHumanReadableKey(entry.key),
                  style: textTheme.labelSmall?.copyWith(
                    color: AppStyles.textSecondary(isDark),
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
                AppSpacing.gap6,
                Text(
                  formattedValue,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                  softWrap: true,
                  overflow: TextOverflow.visible,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _formatInfoValue(String key, String value) {
    final normalizedKey = key.trim().toLowerCase();
    final humanValue = formatHumanReadableText(value);

    // Для боевых характеристик показываем каждый элемент столбиком
    final shouldBreakLines = normalizedKey == AppStrings.skills.toLowerCase() ||
        normalizedKey == AppStrings.savingThrows.toLowerCase() ||
        normalizedKey == AppStrings.referenceDamageResistances.toLowerCase() ||
        normalizedKey == AppStrings.referenceDamageImmunities.toLowerCase() ||
        normalizedKey ==
            AppStrings.referenceConditionImmunities.toLowerCase() ||
        normalizedKey == AppStrings.referenceLanguages.toLowerCase() ||
        normalizedKey == AppStrings.referenceSenses.toLowerCase();

    if (!shouldBreakLines) return humanValue;

    final parts = commaSeparatedToLines(humanValue);
    if (parts.length <= 1) return humanValue;
    return parts.join('\n');
  }

  static List<String> commaSeparatedToLines(String input) {
    final normalized = formatHumanReadableText(input)
        .replaceAll(';', ',')
        .replaceAll(' / ', ', ');
    return normalized
        .split(',')
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList(growable: false);
  }

  static Widget buildTextCard(
    BuildContext context,
    String text,
    bool isDark, {
    Color? accentColor,
  }) {
    final normalized = text.trim();
    if (normalized.isEmpty) {
      return const SizedBox.shrink();
    }

    final sections = normalized
        .split(RegExp(r'\n{2,}'))
        .map((section) => section.trim())
        .where((section) => section.isNotEmpty)
        .toList(growable: false);

    return AppSurface(
      isDark: isDark,
      variant: AppSurfaceVariant.card,
      padding: AppSpacing.large,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: sections.asMap().entries.map((entry) {
          final index = entry.key;
          final section = entry.value;
          return Padding(
            padding:
                EdgeInsets.only(bottom: index < sections.length - 1 ? 12 : 0),
            child: _buildSectionBlock(
              context,
              section,
              isDark,
              accentColor: accentColor,
            ),
          );
        }).toList(),
      ),
    );
  }

  static String _abilityShortName(String abilityName) {
    final shortNames = {
      AppStrings.referenceAbilityStrength:
          AppStrings.referenceAbilityStrengthShort,
      AppStrings.referenceAbilityDexterity:
          AppStrings.referenceAbilityDexterityShort,
      AppStrings.referenceAbilityConstitution:
          AppStrings.referenceAbilityConstitutionShort,
      AppStrings.referenceAbilityIntelligence:
          AppStrings.referenceAbilityIntelligenceShort,
      AppStrings.referenceAbilityWisdom: AppStrings.referenceAbilityWisdomShort,
      AppStrings.referenceAbilityCharisma:
          AppStrings.referenceAbilityCharismaShort,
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
                  decoration: AppStyles.nestedTileDecoration(isDark),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          shortName,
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
                      ),
                      AppSpacing.gap3,
                      Flexible(
                        child: Text(
                          '$value',
                          style: textTheme.titleSmall?.copyWith(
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
                                    ? AppStyles.success(isDark)
                                    : AppStyles.gameHighlightRed(isDark))
                                .withOpacity(0.18),
                            borderRadius: AppRadii.smallRadius,
                            border: Border.all(
                              color: modifier >= 0
                                  ? AppStyles.success(isDark).withOpacity(0.3)
                                  : AppStyles.gameHighlightRed(isDark)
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

  static List<Map<String, String>> parseSkills(dynamic rawSkills) {
    final source = rawSkills?.toString().trim() ?? '';
    if (source.isEmpty) return const [];

    final normalized = formatHumanReadableText(source)
        .replaceAll('\r\n', '\n')
        .replaceAll(';', ',');
    final chunks = normalized
        .split(RegExp(r'[\n,]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList(growable: false);

    final out = <Map<String, String>>[];
    for (final chunk in chunks) {
      final match = RegExp(r'^\s*([^:]+)\s*:\s*(.+?)\s*$').firstMatch(chunk);
      if (match == null) continue;
      final rawName = (match.group(1) ?? '').trim();
      final rawValue = (match.group(2) ?? '').trim();
      if (rawName.isEmpty || rawValue.isEmpty) continue;
      out.add({
        'name': formatHumanReadableText(rawName, capitalize: true),
        'value': rawValue,
      });
    }
    return out;
  }

  static Widget buildSkillsCard(
    BuildContext context,
    List<Map<String, String>> skills,
    bool isDark,
  ) {
    if (skills.isEmpty) return const SizedBox.shrink();

    final textTheme = Theme.of(context).textTheme;
    return AppSurface(
      isDark: isDark,
      variant: AppSurfaceVariant.card,
      padding: AppSpacing.large,
      child: LayoutBuilder(
        builder: (context, constraints) {
          const crossAxisCount = 3;
          final itemCount = skills.length;
          final rowCount = (itemCount / crossAxisCount).ceil();
          const crossAxisSpacing = AppSpacing.gridGap6;
          const mainAxisSpacing = AppSpacing.gridGap6;

          final availableWidth = (constraints.maxWidth -
                  (crossAxisSpacing * (crossAxisCount - 1))) /
              crossAxisCount;

          // Ниже aspect ratio — выше ячейка: длинные подписи навыков не рвутся на одну букву
          const childAspectRatio = 0.88;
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
              children: skills.map((skill) {
                final name = skill['name'] ?? '';
                final valueRaw = skill['value'] ?? '';
                final parsedValue =
                    int.tryParse(valueRaw.replaceAll(RegExp(r'[^0-9+-]'), ''));
                final valueText = parsedValue?.toString() ?? valueRaw;

                return Container(
                  padding: AppSpacing.levelStepperPanel,
                  decoration: AppStyles.nestedTileDecoration(isDark),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Flexible(
                        child: SizedBox(
                          width: double.infinity,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.center,
                            child: Text(
                              name.toUpperCase(),
                              style: textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: AppStyles.textSecondary(isDark),
                                height: 1.05,
                                letterSpacing: 0.15,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.visible,
                            ),
                          ),
                        ),
                      ),
                      AppSpacing.gap3,
                      Flexible(
                        child: Text(
                          valueText,
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                            height: 1.0,
                            color: AppStyles.text(isDark),
                          ),
                          textAlign: TextAlign.center,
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
              color: AppStyles.gold(isDark)
                  .withValues(alpha: isDark ? 0.18 : 0.12),
              borderRadius: AppStyles.borderRadiusMediumValue,
              border: Border.all(
                color: AppStyles.gold(isDark).withValues(alpha: 0.4),
                width: 1,
              ),
            ),
            child: Text(
              formatHumanReadableText(property, capitalize: true),
              style: AppStyles.bodySmall(isDark).copyWith(
                fontWeight: FontWeight.w700,
                color: AppStyles.gold(isDark),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  static Widget buildListCard(
    BuildContext context,
    List<String> items,
    bool isDark, {
    Color? accentColor,
  }) {
    final expandedItems = items.expand((item) {
      final normalized = item.replaceAll('\r\n', '\n');
      // Разделяем «склеенные» пункты вида "* ...\n* ..."
      final starParts = normalized
          .split(RegExp(r'\n(?=\*)'))
          .map((part) => part.trim())
          .where((part) => part.isNotEmpty)
          .toList(growable: false);
      return starParts.isNotEmpty ? starParts : [normalized];
    }).toList(growable: false);

    final sanitizedItems = expandedItems
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
    if (sanitizedItems.isEmpty) {
      return const SizedBox.shrink();
    }

    return AppSurface(
      isDark: isDark,
      variant: AppSurfaceVariant.card,
      padding: AppSpacing.large,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: sanitizedItems.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return Padding(
            padding: EdgeInsets.only(
              bottom: index < sanitizedItems.length - 1 ? 10 : 0,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 22,
                  height: 22,
                  margin: const EdgeInsets.only(top: 2),
                  decoration: BoxDecoration(
                    color: (accentColor ?? AppStyles.primaryAccent(isDark))
                        .withOpacity(0.16),
                    borderRadius: AppRadii.smallRadius,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.circle,
                    size: 8,
                    color: accentColor ?? AppStyles.primaryAccent(isDark),
                  ),
                ),
                AppSpacing.w10,
                Expanded(
                  child: _buildRichLine(
                    context,
                    item,
                    isDark,
                    accentColor: accentColor,
                    enableBulletPrefix: false,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  static Widget _buildSectionBlock(
      BuildContext context, String section, bool isDark,
      {Color? accentColor}) {
    final lines = section
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: lines.asMap().entries.map((entry) {
        final index = entry.key;
        final line = entry.value;
        return Padding(
          padding: EdgeInsets.only(bottom: index < lines.length - 1 ? 8 : 0),
          child: _buildRichLine(
            context,
            line,
            isDark,
            accentColor: accentColor,
          ),
        );
      }).toList(),
    );
  }

  static Widget _buildRichLine(
    BuildContext context,
    String line,
    bool isDark, {
    Color? accentColor,
    bool enableBulletPrefix = true,
  }) {
    final bulletLine =
        line.startsWith('•') || line.startsWith('-') || line.startsWith('*');
    final rawContent =
        bulletLine ? line.substring(1).trimLeft() : line.trimRight();
    final content = _normalizeLegacyStructuredText(rawContent);
    final keyValueMatch = RegExp(r'^([^:]{2,60}):\s*(.+)$').firstMatch(content);

    TextStyle bodyStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppStyles.text(isDark),
              height: 1.55,
            ) ??
        AppStyles.body(isDark).copyWith(height: 1.55);

    Widget richText;
    if (keyValueMatch != null) {
      final key = keyValueMatch.group(1)!.trim();
      final value = formatHumanReadableText(keyValueMatch.group(2)!.trim());
      richText = RichText(
        text: TextSpan(
          style: bodyStyle,
          children: [
            TextSpan(
              text: '${mapHumanReadableKey(key)}: ',
              style: bodyStyle.copyWith(
                fontWeight: FontWeight.w800,
                color: accentColor ?? AppStyles.primaryAccent(isDark),
              ),
            ),
            TextSpan(text: value),
          ],
        ),
      );
    } else {
      richText = _buildEmphasizedNarrativeLine(
        content,
        bodyStyle,
        accentColor ?? AppStyles.primaryAccent(isDark),
      );
    }

    if (!bulletLine || !enableBulletPrefix) return richText;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 7,
          height: 7,
          margin: const EdgeInsets.only(top: 8),
          decoration: BoxDecoration(
            color: (accentColor ?? AppStyles.primaryAccent(isDark))
                .withOpacity(0.8),
            shape: BoxShape.circle,
          ),
        ),
        AppSpacing.w10,
        Expanded(child: richText),
      ],
    );
  }

  static Widget _buildEmphasizedNarrativeLine(
    String content,
    TextStyle bodyStyle,
    Color accent,
  ) {
    final pattern = RegExp(
      r'(DC\s*\d+|КД\s*\d+|\d+\s*\([^)]+\)|\d+d\d+|перезарядка\s*\d+\s*-\s*\d+)',
      caseSensitive: false,
    );
    final matches = pattern.allMatches(content).toList(growable: false);
    if (matches.isEmpty) {
      return Text(content, style: bodyStyle);
    }

    final spans = <TextSpan>[];
    var cursor = 0;
    for (final match in matches) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: content.substring(cursor, match.start)));
      }
      final token = content.substring(match.start, match.end);
      spans.add(
        TextSpan(
          text: token,
          style: bodyStyle.copyWith(
            fontWeight: FontWeight.w800,
            color: accent,
          ),
        ),
      );
      cursor = match.end;
    }
    if (cursor < content.length) {
      spans.add(TextSpan(text: content.substring(cursor)));
    }

    return RichText(
      text: TextSpan(style: bodyStyle, children: spans),
    );
  }

  /// Normalizes raw map-like strings into "Name: description"
  static String _normalizeLegacyStructuredText(String input) {
    var text = input.trim();
    if (text.isEmpty) return text;

    if (text.startsWith('{') && text.endsWith('}')) {
      text = text.substring(1, text.length - 1).trim();
    }

    final parts = text
        .split(RegExp(r',\s*'))
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList(growable: false);

    String? nameValue;
    final descriptions = <String>[];

    for (final part in parts) {
      final pair = RegExp(r'^([^:]+):\s*(.+)$').firstMatch(part);
      if (pair == null) {
        descriptions.add(part);
        continue;
      }

      final rawKey = pair.group(1)!.trim().toLowerCase();
      final value = formatHumanReadableText(pair.group(2)!.trim());
      if (value.isEmpty) continue;

      final isNameKey = rawKey == 'name' ||
          rawKey == AppStrings.rawNameKeyRu ||
          rawKey == 'title' ||
          rawKey == AppStrings.rawNameKeyRuAlt;
      if (isNameKey) {
        nameValue = value;
        continue;
      }

      final isDescriptionKey = rawKey == 'description' ||
          rawKey == AppStrings.rawDescriptionKeyRu ||
          rawKey == 'desc' ||
          rawKey == 'text';
      if (isDescriptionKey) {
        descriptions.add(value);
        continue;
      }

      // Для прочих ключей оставляем только значение, без технического префикса
      descriptions.add(value);
    }

    if (nameValue != null && descriptions.isNotEmpty) {
      return '$nameValue: ${descriptions.join(', ')}';
    }
    if (nameValue != null) return nameValue;
    if (descriptions.isNotEmpty) return descriptions.join(', ');
    return text;
  }

  static String mapHumanReadableKey(String key) {
    final normalized = key.trim().replaceAll('_', ' ').toLowerCase();
    return ReferenceHumanReadableDictionary.keyMap[normalized] ??
        formatHumanReadableText(key, capitalize: true);
  }
}
