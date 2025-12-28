import 'package:flutter/material.dart';
import '../../../domain/models/session/session_participant_model.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/fantasy_decorations.dart';

/// Карточка NPC/монстра для лобби сессии
class SessionNpcMonsterCard extends StatelessWidget {
  final SessionParticipant participant;
  final bool isDark;
  final bool isMaster;
  final VoidCallback onDelete;

  const SessionNpcMonsterCard({
    super.key,
    required this.participant,
    required this.isDark,
    required this.isMaster,
    required this.onDelete,
  });

  Color _getHpColor(int? current, int? max) {
    if (current == null || max == null || max == 0)
      return AppStyles.textSecondary(isDark);
    final percentage = current / max;
    if (percentage > 0.5) return AppStyles.success;
    if (percentage > 0.25) return AppStyles.warning;
    return AppStyles.error;
  }

  @override
  Widget build(BuildContext context) {
    final displayName = participant.characterName ?? participant.username;
    final roleLabel =
        participant.role == 'npc' ? AppStrings.npc : AppStrings.monster;
    final hpColor = _getHpColor(participant.currentHp, participant.maxHp);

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
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppStyles.card(isDark),
                  AppStyles.card(isDark).withOpacity(0.95),
                ],
              ),
              border: isMaster
                  ? Border.all(
                      color: AppStyles.gold,
                      width: 3,
                    )
                  : null,
              boxShadow: isMaster
                  ? [
                      BoxShadow(
                        color: AppStyles.gold.withOpacity(0.5),
                        blurRadius: 16,
                        spreadRadius: 2,
                        offset: const Offset(0, 4),
                      ),
                      BoxShadow(
                        color: AppStyles.gold.withOpacity(0.3),
                        blurRadius: 8,
                        spreadRadius: 1,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Padding(
              padding: AppStyles.paddingMedium,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: EdgeInsets.only(
                        bottom: AppStyles.spacingHeightXLarge.height!),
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
                      padding: AppStyles.paddingLarge,
                      child: Column(
                        children: [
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
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            displayName,
                                            style: AppStyles.titleExtraLarge(
                                                    isDark)
                                                .copyWith(
                                              height: 1.2,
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
                                        if (isMaster) ...[
                                          AppStyles.spacingWidthMedium,
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.star,
                                                size: 14,
                                                color: AppStyles.gold,
                                              ),
                                              AppStyles.spacingWidthSmall,
                                              Text(
                                                'Мастер',
                                                style: AppStyles.bodySmallBold(
                                                        isDark)
                                                    .copyWith(
                                                  color: AppStyles.gold,
                                                  letterSpacing: 0.5,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: participant.role == 'npc'
                                              ? [
                                                  AppStyles.bronze.withOpacity(
                                                      isDark ? 0.3 : 0.2),
                                                  AppStyles.bronze.withOpacity(
                                                      isDark ? 0.2 : 0.12),
                                                ]
                                              : [
                                                  AppStyles.error.withOpacity(
                                                      isDark ? 0.3 : 0.2),
                                                  AppStyles.error.withOpacity(
                                                      isDark ? 0.2 : 0.12),
                                                ],
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: participant.role == 'npc'
                                              ? AppStyles.bronze
                                                  .withOpacity(0.4)
                                              : AppStyles.error
                                                  .withOpacity(0.4),
                                          width: 1.5,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: participant.role == 'npc'
                                                ? AppStyles.bronze
                                                    .withOpacity(0.2)
                                                : AppStyles.error
                                                    .withOpacity(0.2),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Text(
                                        roleLabel,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                          color: participant.role == 'npc'
                                              ? AppStyles.bronze
                                              : AppStyles.error,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              AppStyles.spacingWidthLarge,
                              CustomPaint(
                                size: const Size(16, 32),
                                painter: OrnamentPainter(
                                  color: AppStyles.primary.withOpacity(0.5),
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
                      final crossAxisCount = 2;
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

                      final infoBlocks = <Widget>[];

                      if (participant.currentHp != null &&
                          participant.maxHp != null) {
                        infoBlocks.add(
                          _buildInfoBlock(
                            label: 'ХП',
                            value:
                                '${participant.currentHp}/${participant.maxHp}',
                            color: hpColor,
                          ),
                        );
                      }
                      if (participant.armorClass != null) {
                        infoBlocks.add(
                          _buildInfoBlock(
                            label: 'КД',
                            value: '${participant.armorClass}',
                            color: Colors.grey,
                          ),
                        );
                      }

                      if (infoBlocks.isEmpty) {
                        return const SizedBox.shrink();
                      }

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
                  AppStyles.spacingHeightMedium,
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: const Text('Удалить'),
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
        ],
      ),
    );
  }
}
