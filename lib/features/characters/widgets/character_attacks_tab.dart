import 'package:flutter/material.dart';
import '../../../domain/models/character/character_model.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/app_surface.dart';

/// Виджет таба атак персонажа
class CharacterAttacksTab extends StatelessWidget {
  final Character character;
  final bool isDark;
  final bool readOnly;
  final VoidCallback onAddAttack;
  final Function(int) onAttackMenu;

  const CharacterAttacksTab({
    super.key,
    required this.character,
    required this.isDark,
    required this.readOnly,
    required this.onAddAttack,
    required this.onAttackMenu,
  });

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      isDark: isDark,
      variant: AppSurfaceVariant.card,
      padding: AppSpacing.large,
      child: character.attacks.isEmpty
          ? EmptyState(
              icon: Icons.sports_martial_arts,
              title: 'Нет атак',
              subtitle: readOnly
                  ? 'У персонажа пока нет атак'
                  : 'Добавьте первую атаку, используя кнопку выше',
              isDark: isDark,
              padding: EdgeInsets.zero,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ...character.attacks.asMap().entries.map((entry) {
                  final index = entry.key;
                  final attack = entry.value;
                  final name = attack['name']?.toString() ?? 'Атака';
                  final damage = attack['damage']?.toString() ?? '';

                  return Padding(
                    padding: AppSpacing.padBottom8,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: readOnly ? null : () => onAttackMenu(index),
                        borderRadius: AppRadii.smallRadius,
                        child: Container(
                          padding: AppSpacing.dropdownFieldContent,
                          decoration: BoxDecoration(
                            color: (isDark ? Colors.white : Colors.black)
                                .withOpacity(0.08),
                            borderRadius: AppRadii.smallRadius,
                            border: Border.all(
                              color: (isDark ? Colors.white : Colors.black)
                                  .withOpacity(0.18),
                              width: 1,
                            ),
                            
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      style: AppStyles.body(isDark).copyWith(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15,
                                      ),
                                    ),
                                    if (damage.isNotEmpty) ...[
                                      AppSpacing.gap4,
                                      Text(
                                        damage,
                                        style: AppStyles.bodySmall(isDark),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              if (!readOnly)
                                Icon(
                                  Icons.more_vert,
                                  color: AppStyles.textSecondary(isDark),
                                  size: 20,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ],
            ),
    );
  }
}
