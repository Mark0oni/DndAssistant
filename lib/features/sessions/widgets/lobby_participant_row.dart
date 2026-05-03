import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/utils/character_class_icon.dart';
import '../../../core/widgets/app_meta_pill.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/app_tile.dart';
import '../../../domain/models/session/session_participant_model.dart';
import '../../profile/widgets/avatar_widget.dart';
import '../../profile/widgets/presence_dot_badge.dart';

/// Одна строка участника лобби в компоновке [FriendTile]: аватар + ник + две пилюли + кик
class LobbyParticipantRow extends StatelessWidget {
  final bool isDark;
  final SessionParticipant participant;
  final int sessionMasterUserId;
  final VoidCallback? onOpenSheet;
  final VoidCallback? onKick;

  const LobbyParticipantRow({
    super.key,
    required this.isDark,
    required this.participant,
    required this.sessionMasterUserId,
    this.onOpenSheet,
    this.onKick,
  });

  bool get _isPlayer => participant.role == 'player';

  String get _titleLine {
    if (_isPlayer) {
      final u = participant.username.trim();
      return u.isNotEmpty ? u : AppStrings.player;
    }
    final cn = participant.characterName?.trim();
    if (cn != null && cn.isNotEmpty) return cn;
    final u = participant.username.trim();
    return u.isNotEmpty ? u : AppStrings.player;
  }

  IconData? get _avatarPlaceholder {
    final c = participant.characterClass?.trim() ?? '';
    if (c.isNotEmpty) return characterClassIcon(c);
    return null;
  }

  bool get _hasCharacterSlotFilled {
    if (_isPlayer) return participant.characterId != null;
    final cn = participant.characterName?.trim();
    return cn != null && cn.isNotEmpty;
  }

  String get _characterPillLabel {
    if (!_hasCharacterSlotFilled) {
      return AppStrings.lobbyCharacterPillNotSelected;
    }
    final cn = participant.characterName?.trim();
    if (cn != null && cn.isNotEmpty) return cn;
    if (_isPlayer) {
      final u = participant.username.trim();
      if (u.isNotEmpty) return u;
    }
    return AppStrings.lobbyCharacterPillNotSelected;
  }

  Color get _characterPillColor {
    if (!_hasCharacterSlotFilled) {
      return AppStyles.textSecondary(isDark);
    }
    return AppStyles.sessionListingPublicAccent(isDark);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final presenceColor = participant.isActive
        ? AppStyles.success(isDark)
        : AppStyles.textSecondary(isDark);
    final isMasterParticipant = participant.userId == sessionMasterUserId;

    return AppTile(
        isDark: isDark,
        onTap: onOpenSheet ?? () {},
        padding: AppSpacing.dropdownFieldContent,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AvatarWidget(
                  avatarUrl: participant.avatarUrl,
                  username: _titleLine,
                  radius: 20,
                  isMaster: isMasterParticipant,
                  isDark: isDark,
                  placeholderIcon: _avatarPlaceholder,
                ),
                Positioned(
                  right: -1,
                  bottom: -1,
                  child: PresenceDotBadge(
                    presenceColor: presenceColor,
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
                    _titleLine,
                    style: textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppStyles.text(isDark),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  AppSpacing.gap8,
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    clipBehavior: Clip.none,
                    child: Row(
                      children: [
                        AppMetaPill(
                          isDark: isDark,
                          color: participant.isReady
                              ? AppStyles.success(isDark)
                              : AppStyles.textSecondary(isDark),
                          text: participant.isReady
                              ? AppStrings.lobbyReadyButton
                              : AppStrings.lobbyNotReadyButton,
                          style: AppMetaPillStyle.capsule,
                        ),
                        const SizedBox(width: 8),
                        AppMetaPill(
                          isDark: isDark,
                          color: _characterPillColor,
                          text: _characterPillLabel,
                          style: AppMetaPillStyle.capsule,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (onKick != null) ...[
              AppSpacing.w8,
              AppIconButton(
                icon: Icons.close_rounded,
                isDark: isDark,
                size: AppIconButtonSize.s40,
                variant: AppIconButtonVariant.destructive,
                tooltip: AppStrings.kickParticipantTooltip,
                onPressed: onKick,
              ),
            ],
          ],
        ),
      );
  }
}
