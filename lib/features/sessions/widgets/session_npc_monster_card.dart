import 'package:flutter/material.dart';
import '../../../domain/models/session/session_participant_model.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/fantasy_decorations.dart';
import '../../../core/widgets/app_button.dart';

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
    return AppStyles.gameHighlightRed(isDark);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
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
                              AppSpacing.w12,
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
                                    AppSpacing.gap16,
                                    Container(
                                      padding: AppSpacing.horizontalBadge,
                                      decoration: BoxDecoration(
                                        color: (participant.role == 'npc'
                                                ? AppStyles.bronze
                                                : AppStyles.primaryAccent(
                                                    isDark))
                                            .withOpacity(isDark ? 0.18 : 0.12),
                                        borderRadius: AppRadii.smallRadius,
                                        border: Border.all(
                                          color: participant.role == 'npc'
                                              ? AppStyles.bronze
                                                  .withOpacity(0.4)
                                              : AppStyles.primaryAccent(
                                                      isDark)
                                                  .withOpacity(0.4),
                                          width: 1.5,
                                        ),
                                        
                                      ),
                                      child: Text(
                                        roleLabel,
                                        style: textTheme.labelLarge?.copyWith(
                                          fontWeight: FontWeight.w800,
                                          color: participant.role == 'npc'
                                              ? AppStyles.bronze
                                              : AppStyles.primaryAccent(
                                                  isDark),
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
                                  color: AppStyles.sectionLeadIconTint(isDark)
                                      .withOpacity(0.55),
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
                    child: AppButton(
                      label: AppStrings.delete,
                      icon: Icons.delete_outline,
                      onPressed: onDelete,
                      type: AppButtonType.destructiveOutlined,
                      isFullWidth: true,
                      size: AppButtonSize.compact,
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
