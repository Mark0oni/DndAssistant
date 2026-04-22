import 'package:flutter/material.dart';
import '../../../domain/models/character/character_model.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/app_surface.dart';

/// Виджет таба инвентаря персонажа
class CharacterInventoryTab extends StatelessWidget {
  final Character character;
  final bool isDark;
  final bool readOnly;
  final VoidCallback onEditCurrency;
  final VoidCallback onAddEquipment;
  final Function(int) onRemoveEquipment;

  const CharacterInventoryTab({
    super.key,
    required this.character,
    required this.isDark,
    required this.readOnly,
    required this.onEditCurrency,
    required this.onAddEquipment,
    required this.onRemoveEquipment,
  });

  @override
  Widget build(BuildContext context) {
    final hasCurrency = (character.currency['cp'] ?? 0) > 0 ||
        (character.currency['sp'] ?? 0) > 0 ||
        (character.currency['ep'] ?? 0) > 0 ||
        (character.currency['gp'] ?? 0) > 0 ||
        (character.currency['pp'] ?? 0) > 0;
    final isEmpty = character.equipment.isEmpty && !hasCurrency;

    return AppSurface(
      isDark: isDark,
      variant: AppSurfaceVariant.card,
      padding: AppSpacing.large,
      child: isEmpty
          ? EmptyState(
              icon: Icons.backpack,
              title: 'Нет предметов',
              subtitle: readOnly
                  ? 'У персонажа пока нет предметов'
                  : 'Добавьте предметы, используя кнопку выше',
              isDark: isDark,
              padding: EdgeInsets.zero,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Блок валюты
                if (hasCurrency) ...[
                  ..._buildCurrencyItems(),
                  if (character.equipment.isNotEmpty) AppSpacing.gap8,
                ],
                // Блок снаряжения
                ...character.equipment.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;
                  return Padding(
                    padding: AppSpacing.padBottom8,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: readOnly ? null : () => onRemoveEquipment(index),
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
                                child: Text(
                                  item,
                                  style: AppStyles.body(isDark).copyWith(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                  ),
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

  List<Widget> _buildCurrencyItems() {
    final currencyTypes = [
      {'key': 'pp', 'label': 'Платиновые монеты', 'short': 'ПМ'},
      {'key': 'gp', 'label': 'Золотые монеты', 'short': 'ЗМ'},
      {'key': 'ep', 'label': 'Электрумовые монеты', 'short': 'ЭМ'},
      {'key': 'sp', 'label': 'Серебряные монеты', 'short': 'СМ'},
      {'key': 'cp', 'label': 'Медные монеты', 'short': 'ММ'},
    ];

    return currencyTypes
        .where((type) => (character.currency[type['key']] ?? 0) > 0)
        .map((type) {
      final value = character.currency[type['key']] ?? 0;
      return Padding(
        padding: AppSpacing.padBottom8,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: readOnly ? null : onEditCurrency,
            borderRadius: AppRadii.smallRadius,
            child: Container(
              padding: AppSpacing.dropdownFieldContent,
              decoration: BoxDecoration(
                color: (isDark ? Colors.white : Colors.black).withOpacity(0.08),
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
                          type['label']!,
                          style: AppStyles.body(isDark).copyWith(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        AppSpacing.gap4,
                        Text(
                          '${type['short']}: $value',
                          style: AppStyles.bodySmall(isDark),
                        ),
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
    }).toList();
  }
}
