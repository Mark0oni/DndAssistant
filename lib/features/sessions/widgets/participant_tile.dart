import 'package:flutter/material.dart';
import '../../../domain/models/session/session_participant_model.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/fantasy_decorations.dart';
import '../../profile/widgets/avatar_widget.dart';

/// Виджет элемента участника сессии
class ParticipantTile extends StatelessWidget {
  final SessionParticipant participant;
  final bool isCurrentTurn;
  final bool isMaster;
  final bool isDark;
  final bool showDivider;
  final VoidCallback? onTakeTurn;
  final Function(int)? onUpdateHp;
  final VoidCallback? onChangeCharacter;
  final VoidCallback? onViewCharacter;

  const ParticipantTile({
    super.key,
    required this.participant,
    this.isCurrentTurn = false,
    required this.isMaster,
    required this.isDark,
    this.showDivider = true,
    this.onTakeTurn,
    this.onUpdateHp,
    this.onChangeCharacter,
    this.onViewCharacter,
  });

  @override
  Widget build(BuildContext context) {
    final displayName = participant.characterName ?? participant.username;
    final roleLabel = participant.role == 'player'
        ? AppStrings.player
        : participant.role == 'npc'
            ? AppStrings.npc
            : AppStrings.monster;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isCurrentTurn
              ? [
                  AppStyles.primary.withOpacity(isDark ? 0.15 : 0.1),
                  AppStyles.primary.withOpacity(isDark ? 0.08 : 0.05),
                ]
              : [
                  (isDark ? Colors.white : Colors.black).withOpacity(0.06),
                  (isDark ? Colors.white : Colors.black).withOpacity(0.03),
                ],
        ),
        border: showDivider
            ? Border(
                bottom: BorderSide(
                  color: (isDark ? Colors.white : Colors.black)
                      .withOpacity(0.15),
                  width: 1,
                ),
              )
            : null,
        borderRadius: showDivider ? null : BorderRadius.circular(12),
        boxShadow: isCurrentTurn
            ? [
                BoxShadow(
                  color: AppStyles.primary.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          AvatarWidget(
            avatarUrl: participant.avatarUrl,
            username: participant.username,
            radius: 24,
            isMaster: false,
            isDark: isDark,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        displayName,
                        style: AppStyles.body(isDark).copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (isCurrentTurn)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppStyles.primary.withOpacity(0.4),
                              AppStyles.primary.withOpacity(0.3),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppStyles.primary.withOpacity(0.5),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppStyles.primary.withOpacity(0.3),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          AppStrings.currentTurn,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            color: AppStyles.primary,
                            shadows: [
                              Shadow(
                                color: AppStyles.primary.withOpacity(0.5),
                                blurRadius: 4,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      roleLabel,
                      style: AppStyles.bodySecondary(isDark),
                    ),
                    if (participant.currentHp != null &&
                        participant.maxHp != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        '${AppStrings.hp}: ${participant.currentHp}/${participant.maxHp}',
                        style: AppStyles.bodySecondary(isDark),
                      ),
                    ],
                    if (participant.armorClass != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        '${AppStrings.ac}: ${participant.armorClass}',
                        style: AppStyles.bodySecondary(isDark),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (onTakeTurn != null)
            FantasyIconButton(
              icon: Icons.play_arrow,
              onPressed: onTakeTurn,
              tooltip: AppStrings.nextTurn,
              isDark: isDark,
              color: AppStyles.success,
            ),
        ],
      ),
    );
  }
}
