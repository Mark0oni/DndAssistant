import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/theme_provider.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialog.dart';

/// Диалог редактирования атаки
class EditAttackDialog {
  static Future<Map<String, dynamic>?> show({
    required BuildContext context,
    Map<String, dynamic>? initial,
  }) async {
    final nameCtl =
        TextEditingController(text: (initial?['name'] ?? '').toString());
    final dmgCtl =
        TextEditingController(text: (initial?['damage'] ?? '').toString());
    final typeCtl =
        TextEditingController(text: (initial?['damageType'] ?? '').toString());
    final notesCtl =
        TextEditingController(text: (initial?['notes'] ?? '').toString());

    String ability = (initial?['ability'] ?? 'str').toString();
    bool proficient = initial?['proficient'] == true;

    final bonusOverrideCtl = TextEditingController(
      text: initial?['bonusOverride'] == null
          ? ''
          : '${initial?['bonusOverride']}',
    );

    final res = await AppDialog.show<Map<String, dynamic>>(
      context,
      title: initial == null ? AppStrings.newAttack : AppStrings.editAttack,
      maxHeightFactor: 0.74,
      content: StatefulBuilder(
        builder: (ctx, setLocal) {
          final isDark = Provider.of<ThemeProvider>(ctx, listen: false).isDark;
          return Column(
            children: [
              TextField(
                controller: nameCtl,
                decoration: AppStyles.inputDecoration(isDark).copyWith(
                  labelText: AppStrings.attackNameLabel,
                ),
              ),
              AppSpacing.gap10,
              DropdownButtonFormField<String>(
                value: ability,
                isExpanded: true,
                decoration: AppStyles.inputDecoration(isDark).copyWith(
                  labelText: AppStrings.attackAbilityShortLabel,
                ),
                items: const [
                  DropdownMenuItem(
                      value: 'str', child: Text(AppStrings.strengthShort)),
                  DropdownMenuItem(
                      value: 'dex', child: Text(AppStrings.dexterityShort)),
                ],
                onChanged: (v) => setLocal(() => ability = v ?? 'str'),
              ),
              AppSpacing.gap6,
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(AppStrings.weaponProficiencyTitle),
                value: proficient,
                onChanged: (v) => setLocal(() => proficient = v),
              ),
              AppSpacing.gap8,
              TextField(
                controller: bonusOverrideCtl,
                keyboardType: TextInputType.number,
                decoration: AppStyles.inputDecoration(isDark).copyWith(
                  labelText: AppStrings.attackBonusOptionalLabel,
                  hintText: AppStrings.attackBonusAutoHint,
                ),
              ),
              AppSpacing.gap10,
              TextField(
                controller: dmgCtl,
                decoration: AppStyles.inputDecoration(isDark).copyWith(
                  labelText: AppStrings.damageLabel,
                  hintText: AppStrings.damageHintShort,
                ),
              ),
              AppSpacing.gap10,
              TextField(
                controller: typeCtl,
                decoration: AppStyles.inputDecoration(isDark).copyWith(
                  labelText: AppStrings.damageTypeLabel,
                  hintText: AppStrings.damageTypeHintShort,
                ),
              ),
              AppSpacing.gap10,
              TextField(
                controller: notesCtl,
                maxLines: 2,
                decoration: AppStyles.inputDecoration(isDark).copyWith(
                  labelText: AppStrings.attackNotesLabel,
                ),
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
          onPressed: () {
            final name = nameCtl.text.trim().isEmpty
                ? AppStrings.defaultAttackName
                : nameCtl.text.trim();
            int? override;
            final raw = bonusOverrideCtl.text.trim();
            if (raw.isNotEmpty) override = int.tryParse(raw);

            Navigator.pop(context, {
              'name': name,
              'ability': ability,
              'proficient': proficient,
              'bonusOverride': override,
              'damage': dmgCtl.text.trim(),
              'damageType': typeCtl.text.trim(),
              'notes': notesCtl.text.trim(),
            });
          },
        ),
      ],
    );

    return res;
  }
}
