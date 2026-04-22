import 'package:flutter/material.dart';
import '../../../domain/models/character/character_model.dart';
import '../../../domain/models/session/session_participant_model.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/fantasy_decorations.dart';
import '../../../core/widgets/app_button.dart';

/// Красивая карточка персонажа для лобби сессии (в стиле CharacterDetailTile)
class SessionCharacterCard extends StatelessWidget {
  final SessionParticipant participant;
  final Character character;
  final bool isDark;
  final bool isMaster;
  final VoidCallback onViewSheet;
  final VoidCallback? onChangeCharacter;
  final bool isOwnCharacter;

  const SessionCharacterCard({
    super.key,
    required this.participant,
    required this.character,
    required this.isDark,
    required this.isMaster,
    required this.onViewSheet,
    this.onChangeCharacter,
    this.isOwnCharacter = false,
  });

  Color _getHpColor(int current, int max, bool isDark) {
    final percentage = current / max;
    if (percentage > 0.5) return AppStyles.success;
    if (percentage > 0.25) return AppStyles.warning;
    return AppStyles.gameHighlightRed(isDark);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final characterName = character.name;
    final hpColor = _getHpColor(character.currentHp, character.maxHp, isDark);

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
          Container(
            decoration: BoxDecoration(
              borderRadius: AppStyles.borderRadiusLargeValue,
              color: AppStyles.card(isDark),
              border: isMaster
                  ? Border.all(
                      color: AppStyles.gold,
                      width: 3,
                    )
                  : null,
            ),
            child: Padding(
              padding: AppStyles.paddingMedium,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: AppSpacing.marginBottom24,
                    decoration: BoxDecoration(
                      color: AppStyles.sectionLeadIconBackground(isDark),
                      borderRadius: AppStyles.borderRadiusLargeValue,
                      border: Border.all(
                        color: AppStyles.sectionLeadIconBorder(isDark),
                        width: 1.5,
                      ),
                      
                    ),
                    child: Padding(
                      padding: AppStyles.paddingLarge,
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CustomPaint(
                                size: const Size(16, 32),
                                painter: OrnamentPainter(
                                  color: AppStyles.sectionLeadIconTint(isDark)
                                      .withOpacity(0.55),
                                ),
                              ),
                              AppStyles.spacingWidthLarge,
                              Expanded(
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            characterName,
                                            style: AppStyles.titleExtraLarge(
                                                    isDark)
                                                .copyWith(
                                              height: 1.2,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                        if (isMaster) ...[
                                          AppSpacing.w8,
                                          Container(
                                            padding: AppSpacing.pillBadgeTight,
                                            decoration: BoxDecoration(
                                              color: AppStyles.gold
                                                  .withOpacity(0.18),
                                              borderRadius:
                                                  AppRadii.smallRadius,
                                              border: Border.all(
                                                color: AppStyles.gold
                                                    .withOpacity(0.6),
                                                width: 1.5,
                                              ),
                                              
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.star,
                                                  size: 14,
                                                  color: AppStyles.gold,
                                                ),
                                                AppSpacing.w4,
                                                Text(
                                                  'Мастер',
                                                  style: textTheme.labelSmall?.copyWith(
                                                    fontWeight: FontWeight.w800,
                                                    color: AppStyles.gold,
                                                    letterSpacing: 0.5,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    AppStyles.spacingHeightSmall,
                                    Text(
                                      participant.username,
                                      style: AppStyles.bodySmallSemiBold(isDark)
                                          .copyWith(
                                        fontStyle: FontStyle.italic,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                              AppStyles.spacingWidthLarge,
                              CustomPaint(
                                size: const Size(16, 32),
                                painter: OrnamentPainter(
                                  color: AppStyles.sectionLeadIconTint(isDark)
                                      .withOpacity(0.55),
                                ),
                              ),
                            ],
                          ),
                          AppStyles.spacingMedium,
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 12,
                            runSpacing: 8,
                            children: [
                              FantasyBadge(
                                text: character.characterClass,
                                color: AppStyles.primaryAccent(isDark),
                                isDark: isDark,
                                padding: AppStyles.paddingHorizontalBadge,
                                borderRadius: 12,
                                letterSpacing: 0.5,
                              ),
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: AppStyles.primaryAccent(isDark).withOpacity(0.6),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              FantasyBadge(
                                text: character.race,
                                color: AppStyles.bronze,
                                isDark: isDark,
                                padding: AppStyles.paddingHorizontalBadge,
                                borderRadius: 12,
                                letterSpacing: 0.5,
                              ),
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: AppStyles.gold.withOpacity(0.6),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Container(
                                padding: AppStyles.paddingHorizontalBadge,
                                decoration: BoxDecoration(
                                  color: AppStyles.gold.withOpacity(isDark ? 0.18 : 0.12),
                                  borderRadius: AppRadii.smallRadius,
                                  border: Border.all(
                                    color: AppStyles.gold.withOpacity(0.6),
                                    width: 1.5,
                                  ),
                                  
                                ),
                                child: Text(
                                  '${AppStrings.levelPrefix}${character.level}',
                                  style: textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    color: AppStyles.gold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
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
                  Container(
                    margin: AppSpacing.marginSymmetricV12,
                    height: 1,
                    decoration: BoxDecoration(
                      color: (isDark ? Colors.grey.shade700 : Colors.grey.shade300)
                          .withOpacity(0.75),
                    ),
                  ),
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
                                      label,
                                      style: textTheme.labelMedium?.copyWith(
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
                                      '$score',
                                      style: textTheme.titleMedium?.copyWith(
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
                  AppSpacing.gap18,
                  Row(
                    children: [
                      if (isOwnCharacter && onChangeCharacter != null) ...[
                        SizedBox(
                          width: AppSpacing.sessionCharacterSwapButtonWidth,
                          height: AppSpacing.sessionCharacterSwapButtonHeight,
                          child: AppButton(
                            label: '',
                            icon: Icons.swap_horiz,
                            onPressed: onChangeCharacter,
                            type: AppButtonType.secondaryOutlined,
                            size: AppButtonSize.compact,
                            paddingOverride: EdgeInsets.zero,
                          ),
                        ),
                        AppSpacing.w12,
                      ],
                      Expanded(
                        child: AppButton(
                          label: 'Посмотреть лист',
                          icon: Icons.description_outlined,
                          onPressed: onViewSheet,
                          type: AppButtonType.secondaryOutlined,
                          size: AppButtonSize.compact,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
