import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/character_provider.dart';
import '../../../providers/session_provider.dart';
import '../../../domain/models/character/character_model.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/fantasy_decorations.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/favorite_star_button.dart';
import '../../../features/characters/screens/character_sheet_screen.dart';

/// Детальный виджет элемента списка персонажей с полной информацией
class CharacterDetailTile extends StatelessWidget {
  final Character character;
  final bool isDark;

  const CharacterDetailTile({
    super.key,
    required this.character,
    required this.isDark,
  });

  Future<void> _handleDelete(BuildContext context) async {
    final confirm = await AppConfirmDialog.show(
      context,
      title: AppStrings.deleteQuestion,
      message: AppStrings.deleteCharacterQuestion.replaceAll('{name}', character.name),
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

  Color _getHpColor(int current, int max) {
    final percentage = current / max;
    if (percentage > 0.5) return AppStyles.success;
    if (percentage > 0.25) return AppStyles.warning;
    return AppStyles.error;
  }

  @override
  Widget build(BuildContext context) {
    final characterName = character.name;
    final hpColor = _getHpColor(character.currentHp, character.maxHp);

    final abilityLabels = {
      'str': 'СИЛ',
      'dex': 'ЛОВ',
      'con': 'ТЕЛ',
      'int': 'ИНТ',
      'wis': 'МУД',
      'cha': 'ХАР',
    };

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: AppStyles.borderRadiusLargeValue,
      ),
      child: Stack(
        children: [
          InkWell(
            borderRadius: AppStyles.borderRadiusLargeValue,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CharacterSheetScreen(character: character),
                ),
              );
            },
            child: Container(
              decoration: BoxDecoration(
                borderRadius: AppStyles.borderRadiusLargeValue,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppStyles.card(isDark),
                    AppStyles.card(isDark).withOpacity(0.95),
                  ],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Заголовок персонажа в фэнтезийном стиле
                    Container(
                      margin: const EdgeInsets.only(bottom: 24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppStyles.primary.withOpacity(isDark ? 0.15 : 0.1),
                            AppStyles.primary.withOpacity(isDark ? 0.1 : 0.06),
                          ],
                        ),
                        borderRadius: AppStyles.borderRadiusLargeValue,
                        border: Border.all(
                          color: AppStyles.primary.withOpacity(0.2),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppStyles.primary.withOpacity(0.15),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            // Имя персонажа с декоративными элементами
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CustomPaint(
                                  size: const Size(16, 32),
                                  painter: OrnamentPainter(
                                    color: AppStyles.primary.withOpacity(0.5),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    characterName,
                                    style:
                                        AppStyles.titleMedium(isDark).copyWith(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                      color: AppStyles.primary,
                                      shadows: [
                                        Shadow(
                                          color: AppStyles.primary
                                              .withOpacity(0.4),
                                          blurRadius: 6,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                // Кнопка избранного
                                FavoriteStarButton(
                                  isFavorite: character.isFavorite,
                                  onTap: () async {
                                    await context
                                        .read<CharacterProvider>()
                                        .toggleFavorite(character.id!);
                                  },
                                ),
                                const SizedBox(width: 12),
                                CustomPaint(
                                  size: const Size(16, 32),
                                  painter: OrnamentPainter(
                                    color: AppStyles.primary.withOpacity(0.5),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            // Информация о классе, расе и уровне
                            Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 12,
                              runSpacing: 8,
                              children: [
                                // Класс
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        AppStyles.primary
                                            .withOpacity(isDark ? 0.3 : 0.2),
                                        AppStyles.primary
                                            .withOpacity(isDark ? 0.2 : 0.12),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppStyles.primary.withOpacity(0.4),
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            AppStyles.primary.withOpacity(0.2),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    character.characterClass,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppStyles.primary,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                                // Разделитель
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    gradient: RadialGradient(
                                      colors: [
                                        AppStyles.primary.withOpacity(0.7),
                                        AppStyles.primary.withOpacity(0.3),
                                      ],
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                // Раса
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        AppStyles.bronze
                                            .withOpacity(isDark ? 0.3 : 0.2),
                                        AppStyles.bronze
                                            .withOpacity(isDark ? 0.2 : 0.12),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppStyles.bronze.withOpacity(0.4),
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            AppStyles.bronze.withOpacity(0.2),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    character.race,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppStyles.bronze,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                                // Разделитель
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    gradient: RadialGradient(
                                      colors: [
                                        AppStyles.gold.withOpacity(0.7),
                                        AppStyles.gold.withOpacity(0.3),
                                      ],
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                // Уровень
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        AppStyles.gold
                                            .withOpacity(isDark ? 0.4 : 0.3),
                                        AppStyles.gold
                                            .withOpacity(isDark ? 0.3 : 0.2),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppStyles.gold.withOpacity(0.6),
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppStyles.gold.withOpacity(0.3),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    '${AppStrings.levelPrefix}${character.level}',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w900,
                                      color: AppStyles.gold,
                                      letterSpacing: 0.5,
                                      shadows: [
                                        Shadow(
                                          color:
                                              AppStyles.gold.withOpacity(0.3),
                                          blurRadius: 2,
                                          offset: const Offset(0, 1),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Сетка информационных блоков
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final crossAxisCount = 3;
                        final crossAxisSpacing = 6.0;
                        final mainAxisSpacing = 6.0;
                        final availableWidth = (constraints.maxWidth -
                                (crossAxisSpacing * (crossAxisCount - 1))) /
                            crossAxisCount;

                        Widget _buildInfoBlock({
                          String? label,
                          required String value,
                          Color? color,
                        }) {
                          return FantasyInfoBlock(
                            label: label,
                            value: value,
                            color: color,
                            isDark: isDark,
                          );
                        }

                        // Блоки информации (только ХП, КД, Скорость)
                        final infoBlocks = [
                          _buildInfoBlock(
                            label: 'ХП',
                            value: '${character.currentHp}/${character.maxHp}',
                            color: hpColor,
                          ),
                          _buildInfoBlock(
                            label: 'КД',
                            value: '${character.armorClass}',
                            color: Colors.grey,
                          ),
                          _buildInfoBlock(
                            label: 'Скорость',
                            value: '${character.speed}',
                            color: AppStyles.info,
                          ),
                        ];

                        final rowCount =
                            (infoBlocks.length / crossAxisCount).ceil();
                        final childAspectRatio = 2.2;
                        final itemHeight = availableWidth / childAspectRatio;
                        final totalHeight = (itemHeight * rowCount) +
                            (mainAxisSpacing * (rowCount - 1));

                        return SizedBox(
                          height: totalHeight,
                          child: GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: EdgeInsets.zero,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              crossAxisSpacing: crossAxisSpacing,
                              mainAxisSpacing: mainAxisSpacing,
                              childAspectRatio: childAspectRatio,
                            ),
                            itemCount: infoBlocks.length,
                            itemBuilder: (context, index) => infoBlocks[index],
                          ),
                        );
                      },
                    ),
                    // Вторая полоска-разделитель перед характеристиками
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 12),
                      height: 1,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            isDark
                                ? Colors.grey.shade700
                                : Colors.grey.shade300,
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                    // Характеристики в 3 столбца по 2 строки
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final crossAxisCount = 3;
                        final itemCount = abilityLabels.length;
                        final rowCount = (itemCount / crossAxisCount).ceil();
                        final crossAxisSpacing = 6.0;
                        final mainAxisSpacing = 6.0;

                        final availableWidth = (constraints.maxWidth -
                                (crossAxisSpacing * (crossAxisCount - 1))) /
                            crossAxisCount;

                        final childAspectRatio = 1.15;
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
                                    color:
                                        (isDark ? Colors.white : Colors.black)
                                            .withOpacity(0.18),
                                    width: 1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          (isDark ? Colors.black : Colors.white)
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
                                        label,
                                        style: AppStyles.bodySmall(isDark)
                                            .copyWith(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color:
                                              AppStyles.textSecondary(isDark),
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
                                        '$score',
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
                                                    AppStyles.success
                                                        .withOpacity(0.25),
                                                    AppStyles.success
                                                        .withOpacity(0.15),
                                                  ]
                                                : [
                                                    AppStyles.error
                                                        .withOpacity(0.25),
                                                    AppStyles.error
                                                        .withOpacity(0.15),
                                                  ],
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          border: Border.all(
                                            color: modifier >= 0
                                                ? AppStyles.success
                                                    .withOpacity(0.3)
                                                : AppStyles.error
                                                    .withOpacity(0.3),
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
                    const SizedBox(height: 18),
                    // Кнопка удаления
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _handleDelete(context),
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: const Text(AppStrings.delete),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppStyles.error,
                          side: BorderSide(
                            color: AppStyles.error.withOpacity(0.5),
                            width: 1.5,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: AppStyles.borderRadiusRoundValue,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
