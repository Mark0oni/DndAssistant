import 'package:flutter/material.dart';
import '../../../domain/models/session/session_participant_model.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/fantasy_decorations.dart';

/// Карточка информации о текущем раунде и ходе
class RoundInfoCard extends StatelessWidget {
  final int currentRound;
  final SessionParticipant? currentTurn;
  final bool isDark;

  const RoundInfoCard({
    super.key,
    required this.currentRound,
    required this.currentTurn,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return FantasyCard(
      isDark: isDark,
      padding: AppStyles.paddingLarge,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppStyles.primary.withOpacity(isDark ? 0.25 : 0.16),
              AppStyles.primary.withOpacity(isDark ? 0.15 : 0.08),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppStyles.primary.withOpacity(0.3),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: AppStyles.primary.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: AppStyles.paddingMedium,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: AppStyles.paddingSmall,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppStyles.primary.withOpacity(isDark ? 0.4 : 0.3),
                        AppStyles.primary.withOpacity(isDark ? 0.3 : 0.2),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppStyles.primary.withOpacity(0.4),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppStyles.primary.withOpacity(0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.casino,
                    color: AppStyles.primary,
                    size: 28,
                  ),
                ),
                AppStyles.spacingWidthLarge,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${AppStrings.round} $currentRound',
                        style: AppStyles.titleLargeBold(isDark).copyWith(
                          shadows: [
                            Shadow(
                              color: AppStyles.primary.withOpacity(0.3),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                      AppStyles.spacingHeightTiny,
                      Text(
                        currentTurn != null
                            ? '${AppStrings.currentTurn}: ${currentTurn!.characterName ?? currentTurn!.username}'
                            : AppStrings.waitingParticipants,
                        style: AppStyles.bodySmall(isDark),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
