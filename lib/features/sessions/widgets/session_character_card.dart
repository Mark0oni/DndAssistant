import 'package:flutter/material.dart';
import '../../../domain/models/character/character_model.dart';
import '../../../domain/models/session/session_participant_model.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_meta_pill.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../core/utils/character_class_icon.dart';
import 'session_participant_friend_style_row.dart';

/// Карточка персонажа в лобби (единая поверхность с тенью, как на экране «Профиль»)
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

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      isDark: isDark,
      variant: AppSurfaceVariant.card,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: AppSpacing.medium,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: AppRadii.smallRadius,
                border: Border.all(
                  color: isMaster
                      ? AppStyles.gold(isDark).withValues(alpha: 0.5)
                      : AppStyles.overlayColor(isDark, isDark ? 0.14 : 0.12),
                  width: isMaster ? 1.5 : 1,
                ),
              ),
              padding: AppSpacing.small,
              child: SessionParticipantFriendStyleRow(
                isDark: isDark,
                avatarUrl: participant.avatarUrl,
                username: participant.username,
                avatarPlaceholderIcon:
                    character.characterClass.trim().isNotEmpty
                        ? characterClassIcon(character.characterClass)
                        : null,
                titleText: character.name,
                belowTitle: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      AppMetaPill(
                        isDark: isDark,
                        color: AppStyles.primaryAccent(isDark),
                        text: '${character.race} ${character.characterClass}',
                        style: AppMetaPillStyle.dense,
                      ),
                      AppMetaPill(
                        isDark: isDark,
                        color: AppStyles.gold(isDark),
                        text: '${AppStrings.level} ${character.level}',
                        style: AppMetaPillStyle.dense,
                      ),
                      AppMetaPill(
                        isDark: isDark,
                        color: participant.isActive
                            ? AppStyles.info
                            : AppStyles.textSecondary(isDark),
                        text: participant.isActive
                            ? AppStrings.lobbyParticipantActive
                            : AppStrings.lobbyParticipantInactive,
                        style: AppMetaPillStyle.dense,
                      ),
                      AppMetaPill(
                        isDark: isDark,
                        color: participant.isReady
                            ? AppStyles.success(isDark)
                            : AppStyles.warning(isDark),
                        text: participant.isReady
                            ? AppStrings.ready
                            : AppStrings.notReady,
                        style: AppMetaPillStyle.dense,
                      ),
                    ],
                  ),
                ],
                badgeLabel: participant.role == 'player'
                    ? AppStrings.player
                    : participant.role,
                badgeColor: AppStyles.primaryAccent(isDark),
                endIconColor: AppStyles.textSecondary(isDark),
              ),
            ),
          ),
          Divider(
            height: 1,
            thickness: 1,
            indent: AppSpacing.medium.left,
            endIndent: AppSpacing.medium.left,
            color: AppStyles.overlayColor(isDark, 0.12),
          ),
          Padding(
            padding: AppSpacing.medium,
            child: Row(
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
                    label: AppStrings.lobbyViewCharacterSheet,
                    icon: Icons.description_outlined,
                    onPressed: onViewSheet,
                    type: AppButtonType.secondaryOutlined,
                    size: AppButtonSize.compact,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
