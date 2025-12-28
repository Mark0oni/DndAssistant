import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/models/character/character_model.dart';
import '../../../domain/models/session/session_participant_model.dart';
import '../../../providers/session_provider.dart';
import '../../../providers/character_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/fantasy_decorations.dart';

/// Диалог выбора персонажа для участия в сессии
class CharacterSelectionDialog extends StatefulWidget {
  final int sessionId;
  final SessionParticipant participant;
  final VoidCallback onSelected;

  const CharacterSelectionDialog({
    super.key,
    required this.sessionId,
    required this.participant,
    required this.onSelected,
  });

  @override
  State<CharacterSelectionDialog> createState() =>
      _CharacterSelectionDialogState();
}

class _CharacterSelectionDialogState extends State<CharacterSelectionDialog> {
  Character? _selectedCharacter;
  bool _isSelecting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CharacterProvider>().loadAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    final characterProvider = context.watch<CharacterProvider>();
    final authProvider = context.watch<AuthProvider>();
    final currentUserId = authProvider.userId;
    
    final characters = currentUserId != null
        ? characterProvider.characters
            .where((character) => character.userId == currentUserId)
            .toList()
        : <Character>[];

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppStyles.card(isDark),
              AppStyles.card(isDark).withOpacity(0.98),
            ],
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.5 : 0.2),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DialogHeader(
              icon: Icons.person_outline,
              title: AppStrings.selectCharacter,
              subtitle: AppStrings.selectCharacterForSession,
              isDark: isDark,
            ),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: _buildCharacterContent(
                  context,
                  characterProvider,
                  characters,
                  isDark,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSelecting
                          ? null
                          : () {
                              Navigator.pop(context, false);
                            },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppStyles.text(isDark),
                        side: BorderSide(
                          color: AppStyles.primary.withOpacity(0.5),
                          width: 2,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: AppStyles.borderRadiusRoundValue,
                        ),
                      ),
                      child: Text(
                        AppStrings.cancel,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: (_selectedCharacter != null && !_isSelecting)
                          ? _selectCharacter
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            (_selectedCharacter != null && !_isSelecting)
                                ? AppStyles.primary
                                : AppStyles.primary.withOpacity(0.5),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: AppStyles.borderRadiusRoundValue,
                        ),
                        elevation: 4,
                        shadowColor: AppStyles.primary.withOpacity(0.4),
                      ),
                      child: _isSelecting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : Text(
                              AppStrings.choose,
                              style: const TextStyle(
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

  Widget _buildCharacterContent(
    BuildContext context,
    CharacterProvider characterProvider,
    List characters,
    bool isDark,
  ) {
    if (characterProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (characters.isEmpty) {
      return EmptyState(
        icon: Icons.person_off,
        title: AppStrings.noCharacters,
        subtitle: AppStrings.createCharacterInSection,
        isDark: isDark,
        padding: EdgeInsets.zero,
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: characters.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final character = characters[index];
        final isSelected = _selectedCharacter?.id == character.id;
        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              setState(() => _selectedCharacter = character);
            },
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isSelected
                      ? [
                          AppStyles.primary.withOpacity(isDark ? 0.25 : 0.2),
                          AppStyles.primary.withOpacity(isDark ? 0.15 : 0.12),
                        ]
                      : [
                          AppStyles.card(isDark),
                          AppStyles.card(isDark).withOpacity(0.98),
                        ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? AppStyles.primary
                      : AppStyles.primary.withOpacity(0.2),
                  width: isSelected ? 2 : 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppStyles.primary.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppStyles.primary.withOpacity(isDark ? 0.3 : 0.2),
                          AppStyles.primary.withOpacity(isDark ? 0.2 : 0.12),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppStyles.primary.withOpacity(0.4),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppStyles.primary.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.person,
                      color: AppStyles.primary,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                character.name,
                                style: AppStyles.body(isDark).copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 18,
                                  color: isSelected ? AppStyles.primary : null,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (isSelected)
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: AppStyles.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppStyles.primary
                                        .withOpacity(isDark ? 0.25 : 0.18),
                                    AppStyles.primary
                                        .withOpacity(isDark ? 0.15 : 0.1),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppStyles.primary.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                '${character.race} ${character.characterClass}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppStyles.primary,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppStyles.gold
                                        .withOpacity(isDark ? 0.3 : 0.2),
                                    AppStyles.gold
                                        .withOpacity(isDark ? 0.2 : 0.12),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppStyles.gold.withOpacity(0.4),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                '${AppStrings.level} ${character.level}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppStyles.gold,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppStyles.success
                                        .withOpacity(isDark ? 0.25 : 0.18),
                                    AppStyles.success
                                        .withOpacity(isDark ? 0.15 : 0.1),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppStyles.success.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                '${character.currentHp}/${character.maxHp} ${AppStrings.hp}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppStyles.success,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _selectCharacter() async {
    if (_selectedCharacter == null || _isSelecting) return;

    setState(() {
      _isSelecting = true;
    });

    try {
      final provider = context.read<SessionProvider>();
      final characterProvider = context.read<CharacterProvider>();
      final success = await provider.selectCharacter(
        sessionId: widget.sessionId,
        participantId: widget.participant.id,
        characterId: _selectedCharacter!.id!,
        characterProvider: characterProvider,
      );

      if (mounted) {
        if (success) {
          Navigator.pop(context, true);
          widget.onSelected();
        } else {
          setState(() {
            _isSelecting = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(AppStrings.cannotSelectCharacter),
              backgroundColor: AppStyles.error,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSelecting = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppStrings.error}: $e'),
            backgroundColor: AppStyles.error,
          ),
        );
      }
    }
  }
}
