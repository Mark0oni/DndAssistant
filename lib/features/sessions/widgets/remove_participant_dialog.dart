import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/models/session/session_participant_model.dart';
import '../../../providers/session_provider.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/utils/error_handler.dart';
import '../../../core/utils/character_class_icon.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_dialog.dart';
import 'session_participant_friend_style_row.dart';

/// Диалог удаления участника из сессии
class RemoveParticipantDialog extends StatefulWidget {
  final int sessionId;
  final List<SessionParticipant> participants;
  final bool isDark;

  const RemoveParticipantDialog({
    super.key,
    required this.sessionId,
    required this.participants,
    required this.isDark,
  });

  @override
  State<RemoveParticipantDialog> createState() =>
      _RemoveParticipantDialogState();
}

class _RemoveParticipantDialogState extends State<RemoveParticipantDialog> {
  SessionParticipant? _selectedParticipant;
  bool _isRemoving = false;

  List<SessionParticipant> get _removableParticipants {
    return widget.participants.where((p) => p.role == 'player').toList();
  }

  Widget _participantTile({
    required SessionParticipant participant,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final selectedBorderColor =
        AppStyles.warning(widget.isDark).withValues(alpha: 0.55);
    final badgeColor = isSelected
        ? AppStyles.warning(widget.isDark)
        : AppStyles.primaryAccent(widget.isDark);

    final belowTitle = <Widget>[];
    if (participant.characterName != null &&
        participant.characterName!.isNotEmpty) {
      belowTitle.add(
        Text(
          participant.characterName!,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppStyles.textSecondary(widget.isDark),
              ),
        ),
      );
    }

    return Padding(
      padding: AppSpacing.padBottom12,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.mediumRadius,
        child: Container(
          padding: AppSpacing.dropdownFieldContent,
          decoration: BoxDecoration(
            color: isSelected
                ? AppStyles.warning(widget.isDark)
                    .withValues(alpha: widget.isDark ? 0.14 : 0.10)
                : AppStyles.nestedTileFill(widget.isDark),
            borderRadius: AppRadii.mediumRadius,
            border: Border.all(
              color: isSelected
                  ? selectedBorderColor
                  : AppStyles.nestedTileBorderColor(widget.isDark),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: SessionParticipantFriendStyleRow(
            isDark: widget.isDark,
            avatarUrl: participant.avatarUrl,
            username: participant.username,
            avatarPlaceholderIcon:
                (participant.characterClass?.trim().isNotEmpty ?? false)
                    ? characterClassIcon(participant.characterClass)
                    : null,
            titleText: participant.username,
            belowTitle: belowTitle,
            badgeLabel: AppStrings.player,
            badgeColor: badgeColor,
            endIcon:
                isSelected ? Icons.check_circle : Icons.chevron_right,
            endIconColor: isSelected
                ? AppStyles.warning(widget.isDark)
                : AppStyles.textSecondary(widget.isDark),
            endIconSize: isSelected ? 22 : 20,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final removableParticipants = _removableParticipants;
    final textTheme = Theme.of(context).textTheme;

    return AppDialog(
      title: AppStrings.removeParticipantDialogTitle,
      subtitle: AppStrings.removeParticipantDialogSubtitle,
      icon: Icons.person_remove_outlined,
      isDark: widget.isDark,
      maxHeight: MediaQuery.of(context).size.height * 0.8,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
            if (removableParticipants.isEmpty)
              Padding(
                padding: AppSpacing.tiny,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.people_outline,
                      size: 48,
                      color: AppStyles.textSecondary(widget.isDark),
                    ),
                    AppStyles.spacingHeightSmall,
                    Text(
                      AppStrings.noRemovableParticipantsMessage,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppStyles.text(widget.isDark),
                      ),
                    ),
                  ],
                ),
              )
            else
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.4,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ...removableParticipants.map((participant) {
                        final isSelected =
                            _selectedParticipant?.id == participant.id;

                        return _participantTile(
                          participant: participant,
                          isSelected: isSelected,
                          onTap: () => setState(() {
                            _selectedParticipant = participant;
                          }),
                        );
                      }),
                      if (_isRemoving)
                        const Padding(
                          padding: AppSpacing.padTop16,
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
        ],
      ),
      actions: [
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: AppStrings.cancel,
                onPressed: _isRemoving ? null : () => Navigator.pop(context),
                type: AppButtonType.secondaryOutlined,
                size: AppButtonSize.compact,
              ),
            ),
            AppSpacing.w12,
            Expanded(
              child: AppButton(
                label: AppStrings.delete,
                onPressed: _removeParticipant,
                isLoading: _isRemoving,
                type: AppButtonType.destructive,
                size: AppButtonSize.compact,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _removeParticipant() async {
    if (_selectedParticipant == null) return;

    setState(() => _isRemoving = true);

    try {
      final success = await context.read<SessionProvider>().removeParticipant(
            sessionId: widget.sessionId,
            participantId: _selectedParticipant!.id,
          );

      if (!mounted) return;

      if (success) {
        AppMessenger.popRouteAndShow(
          context,
          message: AppStrings.participantRemovedFromSession
              .replaceAll('{name}', _selectedParticipant!.username),
          kind: AppToastKind.success,
          popResult: true,
        );
      } else {
        setState(() => _isRemoving = false);
        context.showAppToast(
          AppStrings.participantRemoveFailed,
          kind: AppToastKind.error,
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isRemoving = false);
      context.showAppToast(
        ErrorHandler.message(e),
        kind: AppToastKind.error,
      );
    }
  }
}
