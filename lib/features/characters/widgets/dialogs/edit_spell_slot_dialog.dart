import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/theme_provider.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../domain/models/character/character_model.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialog.dart';

/// Диалог редактирования ячеек заклинаний
class EditSpellSlotDialog {
  static Future<void> show({
    required BuildContext context,
    required Character character,
    required int level,
    required Function(Character) onSave,
  }) async {
    final key = '$level';
    final slot = character.spellSlots[key] ?? {'max': 0, 'used': 0};
    final tmp = Map<String, Map<String, int>>.from(
      {key: Map<String, int>.from(slot)},
    );

    await AppDialog.show<void>(
      context,
      title: '${AppStrings.spellSlotsLevel} $level',
      maxHeightFactor: 0.5,
      content: StatefulBuilder(
        builder: (ctx, setLocal) {
          final isDark = Provider.of<ThemeProvider>(ctx, listen: false).isDark;
          final textTheme = Theme.of(ctx).textTheme;
          final slotData = tmp[key] ?? {'max': 0, 'used': 0};
          int max = (slotData['max'] ?? 0).clamp(0, 99);
          int used = (slotData['used'] ?? 0).clamp(0, max);

          void setMax(int v) {
            final newMax = v.clamp(0, 99);
            final newUsed = used.clamp(0, newMax);
            tmp[key] = {'max': newMax, 'used': newUsed};
            setLocal(() {
              max = newMax;
              used = newUsed;
            });
          }

          void setUsed(int v) {
            final newUsed = v.clamp(0, max);
            tmp[key] = {'max': max, 'used': newUsed};
            setLocal(() => used = newUsed);
          }

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Column(
                    children: [
                      Text(
                        AppStrings.max,
                        style: textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppStyles.textSecondary(isDark),
                        ),
                      ),
                      AppSpacing.gap8,
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: max > 0 ? () => setMax(max - 1) : null,
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Container(
                            width: 50,
                            padding: AppSpacing.symmetricH12V8,
                            decoration: BoxDecoration(
                              color: AppStyles.primaryAccent(isDark).withOpacity(isDark ? 0.18 : 0.12),
                              borderRadius: AppRadii.mediumRadius,
                              border: Border.all(
                                color: AppStyles.primaryAccent(isDark).withOpacity(0.4),
                                width: 2,
                              ),
                            ),
                            child: Text(
                              '$max',
                              textAlign: TextAlign.center,
                              style: textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w900,
                                color: AppStyles.primaryAccent(isDark),
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => setMax(max + 1),
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      Text(
                        AppStrings.used,
                        style: textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppStyles.textSecondary(isDark),
                        ),
                      ),
                      AppSpacing.gap8,
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed:
                                used > 0 ? () => setUsed(used - 1) : null,
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Container(
                            width: 50,
                            padding: AppSpacing.symmetricH12V8,
                            decoration: BoxDecoration(
                              color: AppStyles.info.withOpacity(isDark ? 0.18 : 0.12),
                              borderRadius: AppRadii.mediumRadius,
                              border: Border.all(
                                color: AppStyles.info.withOpacity(0.4),
                                width: 2,
                              ),
                            ),
                            child: Text(
                              '$used',
                              textAlign: TextAlign.center,
                              style: textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w900,
                                color: AppStyles.info,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed:
                                used < max ? () => setUsed(used + 1) : null,
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          );
        },
      ),
      actions: [
        AppButton(
          label: AppStrings.cancel,
          onPressed: () => Navigator.pop(context),
          type: AppButtonType.secondaryOutlined,
          size: AppButtonSize.compact,
        ),
        AppSpacing.w12,
        AppButton(
          label: AppStrings.save,
          size: AppButtonSize.compact,
          onPressed: () async {
            final slotData = tmp[key];
            if (slotData != null &&
                (slotData['max'] ?? 0) == 0 &&
                (slotData['used'] ?? 0) == 0) {
              final newSlots =
                  Map<String, Map<String, int>>.from(character.spellSlots);
              newSlots.remove(key);
              await onSave(character.copyWith(spellSlots: newSlots));
            } else {
              final newSlots =
                  Map<String, Map<String, int>>.from(character.spellSlots);
              newSlots[key] = tmp[key]!;
              await onSave(character.copyWith(spellSlots: newSlots));
            }
            Navigator.pop(context);
          },
        ),
      ],
    );
  }
}

