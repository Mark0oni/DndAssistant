import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/models/session/session_participant_model.dart';
import '../../../providers/session_provider.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/fantasy_decorations.dart';
import '../../profile/widgets/avatar_widget.dart';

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
    // Стиль полностью соответствует `FriendTile`
    final baseBorderColor =
        (widget.isDark ? Colors.white : Colors.black).withOpacity(0.18);
    final selectedBorderColor = AppStyles.warning.withOpacity(0.55);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isSelected
                  ? [
                      AppStyles.warning
                          .withOpacity(widget.isDark ? 0.22 : 0.16),
                      AppStyles.warning
                          .withOpacity(widget.isDark ? 0.12 : 0.08),
                    ]
                  : [
                      (widget.isDark ? Colors.white : Colors.black)
                          .withOpacity(0.12),
                      (widget.isDark ? Colors.white : Colors.black)
                          .withOpacity(0.06),
                    ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? selectedBorderColor : baseBorderColor,
              width: isSelected ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: (widget.isDark ? Colors.black : Colors.white)
                    .withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Row(
            children: [
              AvatarWidget(
                avatarUrl: participant.avatarUrl,
                username: participant.username,
                radius: 20,
                isMaster: false,
                isDark: widget.isDark,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      participant.username,
                      style: AppStyles.body(widget.isDark).copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (participant.characterName != null &&
                        participant.characterName!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        participant.characterName!,
                        style: AppStyles.bodySmall(widget.isDark).copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // Бейдж "Игрок" в стиле FriendTile
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isSelected
                        ? [
                            AppStyles.warning
                                .withOpacity(widget.isDark ? 0.25 : 0.18),
                            AppStyles.warning
                                .withOpacity(widget.isDark ? 0.15 : 0.1),
                          ]
                        : [
                            AppStyles.primary
                                .withOpacity(widget.isDark ? 0.25 : 0.18),
                            AppStyles.primary
                                .withOpacity(widget.isDark ? 0.15 : 0.1),
                          ],
                  ),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: isSelected
                        ? AppStyles.warning.withOpacity(0.3)
                        : AppStyles.primary.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Text(
                  'Игрок',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? AppStyles.warning : AppStyles.primary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (isSelected)
                Icon(
                  Icons.check_circle,
                  color: AppStyles.warning,
                  size: 22,
                )
              else
                Icon(
                  Icons.chevron_right,
                  color: AppStyles.textSecondary(widget.isDark),
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final removableParticipants = _removableParticipants;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: 400,
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppStyles.card(widget.isDark),
              AppStyles.card(widget.isDark).withOpacity(0.98),
            ],
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(widget.isDark ? 0.5 : 0.2),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        // Важно: не используем IntrinsicHeight вместе с Flexible/ScrollView внутри Dialog,
        // т.к. это часто приводит к layout-assert и остановке отладки в debug режиме.
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DialogHeader(
              icon: Icons.person_remove_outlined,
              title: 'Удалить участника',
              subtitle: 'Выберите игрока для удаления из сессии',
              isDark: widget.isDark,
              color: AppStyles.warning,
            ),
            if (removableParticipants.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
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
                      'Нет участников для удаления',
                      style: AppStyles.body(widget.isDark),
                    ),
                  ],
                ),
              )
            else
              Flexible(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.4,
                  ),
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: AppStyles.paddingDialog,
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
                          }).toList(),
                          if (_isRemoving)
                            const Padding(
                              padding: EdgeInsets.only(top: 16),
                              child: Center(
                                child: CircularProgressIndicator(),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed:
                          _isRemoving ? null : () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppStyles.text(widget.isDark),
                        side: BorderSide(
                          color: AppStyles.primary.withOpacity(0.5),
                          width: 2,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: AppStyles.borderRadiusRoundValue,
                        ),
                      ),
                      child: const Text(
                        'Отмена',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isRemoving || _selectedParticipant == null
                          ? null
                          : _removeParticipant,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppStyles.warning,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: AppStyles.borderRadiusRoundValue,
                        ),
                        elevation: 4,
                        shadowColor: AppStyles.warning.withOpacity(0.4),
                      ),
                      child: const Text(
                        'Удалить',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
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
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Участник ${_selectedParticipant!.username} удален из сессии',
            ),
            backgroundColor: AppStyles.success,
          ),
        );
      } else {
        setState(() => _isRemoving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ошибка при удалении участника'),
            backgroundColor: AppStyles.error,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isRemoving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ошибка: ${e.toString()}'),
          backgroundColor: AppStyles.error,
        ),
      );
    }
  }
}
