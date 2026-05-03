import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/app_meta_pill.dart';
import '../../../core/widgets/app_tile.dart';
import '../../../domain/models/session/session_participant_model.dart';
import '../../profile/widgets/avatar_widget.dart';
import '../../profile/widgets/presence_dot_badge.dart';

/// Карточка участника лобби в стиле FriendTile:
/// аватар + presence-dot + chevron, и только нужные статусы
class LobbyParticipantTile extends StatelessWidget {
  final bool isDark;
  final SessionParticipant participant;

  const LobbyParticipantTile({
    super.key,
    required this.isDark,
    required this.participant,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final onlineColor = participant.isActive
        ? AppStyles.success(isDark)
        : AppStyles.textSecondary(isDark);
    final readyColor = participant.isReady
        ? AppStyles.success(isDark)
        : AppStyles.textSecondary(isDark);
    final readyText = participant.isReady
        ? AppStrings.lobbyReadyButton
        : AppStrings.lobbyNotReadyButton;
    final characterSelected = participant.characterId != null;
    final characterText = characterSelected
        ? AppStrings.characterSelectedForSession
        : AppStrings.characterNotSelectedForSession;

    final title = (participant.characterName?.trim().isNotEmpty ?? false)
        ? participant.characterName!.trim()
        : participant.username;

    return AppTile(
      isDark: isDark,
      onTap: () {},
      padding: AppSpacing.dropdownFieldContent,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              AvatarWidget(
                avatarUrl: participant.avatarUrl,
                username: participant.username,
                radius: 20,
                isMaster: false,
                isDark: isDark,
              ),
              Positioned(
                right: -1,
                bottom: -1,
                child: PresenceDotBadge(
                  presenceColor: onlineColor,
                  tooltip: participant.isActive
                      ? AppStrings.lobbyParticipantActive
                      : AppStrings.lobbyParticipantInactive,
                  outerDiameter: PresenceDotBadge.small,
                ),
              ),
            ],
          ),
          AppSpacing.w12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppStyles.text(isDark),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                AppSpacing.gap8,
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    AppMetaPill(
                      isDark: isDark,
                      color: AppStyles.primaryAccent(isDark),
                      text: AppStrings.player,
                      style: AppMetaPillStyle.capsule,
                      leadingIcon: Icons.person_outline,
                      leadingIconSize: 14,
                    ),
                    AppMetaPill(
                      isDark: isDark,
                      color: readyColor,
                      text: readyText,
                      style: AppMetaPillStyle.capsule,
                      leadingIcon:
                          participant.isReady ? Icons.check : Icons.remove,
                      leadingIconSize: 14,
                    ),
                  ],
                ),
                AppSpacing.gap8,
                Text(
                  characterText,
                  style: AppStyles.caption(isDark).copyWith(
                    color: characterSelected
                        ? AppStyles.text(isDark)
                        : AppStyles.textSecondary(isDark),
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          AppSpacing.w12,
          Icon(
            Icons.chevron_right,
            color: AppStyles.textSecondary(isDark),
            size: 20,
          ),
        ],
      ),
    );
  }
}

