import 'package:flutter/material.dart';
import '../../../domain/models/character/character_model.dart';
import '../../../core/constants/app_strings.dart';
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
  final Function(int) onEquipmentMenu;

  const CharacterInventoryTab({
    super.key,
    required this.character,
    required this.isDark,
    required this.readOnly,
    required this.onEditCurrency,
    required this.onAddEquipment,
    required this.onRemoveEquipment,
    required this.onEquipmentMenu,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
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
              title: AppStrings.noItems,
              isDark: isDark,
              padding: EdgeInsets.zero,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Блок валюты
                if (hasCurrency) ...[
                  ..._buildCurrencyItems(context),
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
                        onTap: readOnly ? null : () => onEquipmentMenu(index),
                        borderRadius: AppRadii.smallRadius,
                        child: Container(
                          padding: AppSpacing.dropdownFieldContent,
                          decoration:
                              AppStyles.nestedTileDecoration(isDark),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item,
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: AppStyles.text(isDark),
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

  List<Widget> _buildCurrencyItems(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final currencyTypes = [
      {
        'key': 'pp',
        'label': AppStrings.currencyPlatinumLabel,
        'short': AppStrings.currencyPlatinumShort
      },
      {
        'key': 'gp',
        'label': AppStrings.currencyGoldLabel,
        'short': AppStrings.currencyGoldShort
      },
      {
        'key': 'ep',
        'label': AppStrings.currencyElectrumLabel,
        'short': AppStrings.currencyElectrumShort
      },
      {
        'key': 'sp',
        'label': AppStrings.currencySilverLabel,
        'short': AppStrings.currencySilverShort
      },
      {
        'key': 'cp',
        'label': AppStrings.currencyCopperLabel,
        'short': AppStrings.currencyCopperShort
      },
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
              decoration: AppStyles.nestedTileDecoration(isDark),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          type['label']!,
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppStyles.text(isDark),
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
                    IconButton(
                      onPressed: onEditCurrency,
                      icon: Icon(
                        Icons.more_vert,
                        color: AppStyles.textSecondary(isDark),
                        size: 20,
                      ),
                      splashRadius: 20,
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
