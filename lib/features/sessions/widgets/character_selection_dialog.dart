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
import '../../../core/theme/app_spacing.dart';
import '../../profile/widgets/character_detail_tile.dart';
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
    List<Character> characters,
    bool isDark,
  ) {
    if (characterProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (characters.isEmpty) {
      return EmptyState(
        icon: Icons.person_off,
        title: AppStrings.noCharacters,
        isDark: isDark,
        padding: EdgeInsets.zero,
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: characters.length,
      separatorBuilder: (_, __) => AppSpacing.gap12,
      itemBuilder: (context, index) {
        final c = characters[index];
        final isSel = _selectedCharacter?.id == c.id;
        return CharacterDetailTile(
          character: c,
          isDark: isDark,
          profileCompact: true,
          showMenu: false,
          isSelected: isSel,
          onTap: () => setState(() => _selectedCharacter = c),
        );
      },
    );
  }

  Future<void> _selectCharacter() async {
    if (_selectedCharacter == null || _isSelecting) return;
    final selectedId = _selectedCharacter!.id;
    if (selectedId == null) {
      context.showAppToast(
        AppStrings.characterIdResolveFailed,
        kind: AppToastKind.error,
      );
      return;
    }

    setState(() {
      _isSelecting = true;
    });

    try {
      final provider = context.read<SessionProvider>();
      final characterProvider = context.read<CharacterProvider>();
      final success = await provider.selectCharacter(
        sessionId: widget.sessionId,
        participantId: widget.participant.id,
        characterId: selectedId,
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
          final msg = provider.error;
          context.showAppToast(
            (msg != null && msg.trim().isNotEmpty)
                ? msg
                : AppStrings.cannotSelectCharacter,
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
