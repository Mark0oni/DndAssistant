import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/theme_provider.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../domain/models/character/character_model.dart';
import 'styled_dialog.dart';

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

    await StyledDialog.show<void>(
      context: context,
      title: '${AppStrings.spellSlotsLevel} $level',
      maxHeightFactor: 0.5,
      body: StatefulBuilder(
        builder: (ctx, setLocal) {
          final isDark = Provider.of<ThemeProvider>(ctx, listen: false).isDark;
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
                        style: TextStyle(
                          fontSize: 12,
                          color: AppStyles.textSecondary(isDark),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: max > 0 ? () => setMax(max - 1) : null,
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Container(
                            width: 50,
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppStyles.primary.withOpacity(isDark ? 0.25 : 0.2),
                                  AppStyles.primary.withOpacity(isDark ? 0.15 : 0.12),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppStyles.primary.withOpacity(0.4),
                                width: 2,
                              ),
                            ),
                            child: Text(
                              '$max',
                              textAlign: TextAlign.center,
                              style: AppStyles.body(isDark).copyWith(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                color: AppStyles.primary,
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
                        style: TextStyle(
                          fontSize: 12,
                          color: AppStyles.textSecondary(isDark),
                        ),
                      ),
                      const SizedBox(height: 8),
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
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppStyles.info.withOpacity(isDark ? 0.25 : 0.2),
                                  AppStyles.info.withOpacity(isDark ? 0.15 : 0.12),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppStyles.info.withOpacity(0.4),
                                width: 2,
                              ),
                            ),
                            child: Text(
                              '$used',
                              textAlign: TextAlign.center,
                              style: AppStyles.body(isDark).copyWith(
                                fontSize: 24,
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
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppStyles.text(Provider.of<ThemeProvider>(context, listen: false).isDark),
            side: BorderSide(
              color: AppStyles.primary.withOpacity(0.5),
              width: 2,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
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
        const SizedBox(width: 12),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppStyles.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: AppStyles.borderRadiusRoundValue,
            ),
            elevation: 4,
            shadowColor: AppStyles.primary.withOpacity(0.4),
          ),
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
          child: Text(
            AppStrings.save,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
        ),
      ],
    );
  }
}

