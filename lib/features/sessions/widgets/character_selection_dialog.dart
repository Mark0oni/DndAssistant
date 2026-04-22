import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/models/character/character_model.dart';
import '../../../domain/models/session/session_participant_model.dart';
import '../../../providers/session_provider.dart';
import '../../../providers/character_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/utils/error_handler.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/app_dialog.dart';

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

    return AppDialog(
      title: AppStrings.selectCharacter,
      subtitle: AppStrings.selectCharacterForSession,
      icon: Icons.person_outline,
      isDark: isDark,
      maxHeight: MediaQuery.of(context).size.height * 0.85,
      content: _buildCharacterContent(
        context,
        characterProvider,
        characters,
        isDark,
      ),
      actions: [
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: AppStrings.cancel,
                onPressed:
                    _isSelecting ? null : () => Navigator.pop(context, false),
                type: AppButtonType.secondaryOutlined,
                size: AppButtonSize.compact,
              ),
            ),
            AppSpacing.w12,
            Expanded(
              child: AppButton(
                label: AppStrings.choose,
                onPressed: (_selectedCharacter != null && !_isSelecting)
                    ? _selectCharacter
                    : null,
                isLoading: _isSelecting,
                size: AppButtonSize.compact,
              ),
            ),
          ],
        ),
      ],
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
      separatorBuilder: (context, index) => AppSpacing.gap12,
      itemBuilder: (context, index) {
        final textTheme = Theme.of(context).textTheme;
        final character = characters[index];
        final isSelected = _selectedCharacter?.id == character.id;
        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              setState(() => _selectedCharacter = character);
            },
            borderRadius: AppRadii.largeRadius,
            child: Container(
              padding: AppSpacing.medium,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppStyles.primaryAccent(isDark).withOpacity(isDark ? 0.14 : 0.10)
                    : AppStyles.card(isDark),
                borderRadius: AppRadii.largeRadius,
                border: Border.all(
                  color: isSelected
                      ? AppStyles.primaryAccent(isDark)
                      : AppStyles.primaryAccent(isDark).withOpacity(0.2),
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppStyles.sectionLeadIconBackground(isDark),
                      borderRadius: AppRadii.mediumRadius,
                      border: Border.all(
                        color: AppStyles.sectionLeadIconBorder(isDark),
                        width: 2,
                      ),
                      
                    ),
                    child: Icon(
                      Icons.person,
                      color: AppStyles.sectionLeadIconTint(isDark),
                      size: 32,
                    ),
                  ),
                  AppSpacing.w16,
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
                                  color: isSelected ? AppStyles.primaryAccent(isDark) : null,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (isSelected)
                              Container(
                                padding: AppSpacing.inkIconInsetMedium,
                                decoration: BoxDecoration(
                                  color: AppStyles.primaryAccent(isDark),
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
                        AppSpacing.gap8,
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            Container(
                              padding: AppSpacing.symmetricH10V6,
                              decoration: BoxDecoration(
                                color: AppStyles.primaryAccent(isDark)
                                    .withOpacity(isDark ? 0.18 : 0.12),
                                borderRadius: AppRadii.smallRadius,
                                border: Border.all(
                                  color: AppStyles.primaryAccent(isDark).withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                '${character.race} ${character.characterClass}',
                                style: textTheme.labelMedium?.copyWith(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppStyles.primaryAccent(isDark),
                                ),
                              ),
                            ),
                            Container(
                              padding: AppSpacing.symmetricH10V6,
                              decoration: BoxDecoration(
                                color: AppStyles.gold
                                    .withOpacity(isDark ? 0.18 : 0.12),
                                borderRadius: AppRadii.smallRadius,
                                border: Border.all(
                                  color: AppStyles.gold.withOpacity(0.4),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                '${AppStrings.level} ${character.level}',
                                style: textTheme.labelMedium?.copyWith(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppStyles.gold,
                                ),
                              ),
                            ),
                            Container(
                              padding: AppSpacing.symmetricH10V6,
                              decoration: BoxDecoration(
                                color: AppStyles.success
                                    .withOpacity(isDark ? 0.18 : 0.12),
                                borderRadius: AppRadii.smallRadius,
                                border: Border.all(
                                  color: AppStyles.success.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                '${character.currentHp}/${character.maxHp} ${AppStrings.hp}',
                                style: textTheme.labelMedium?.copyWith(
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
          context.showAppToast(
            AppStrings.cannotSelectCharacter,
            kind: AppToastKind.error,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSelecting = false;
        });
        context.showAppToast(
          ErrorHandler.message(e),
          kind: AppToastKind.error,
        );
      }
    }
  }
}
