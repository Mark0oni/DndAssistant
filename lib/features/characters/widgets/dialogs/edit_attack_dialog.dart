import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/theme_provider.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/constants/app_strings.dart';
import 'styled_dialog.dart';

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

    final res = await StyledDialog.show<Map<String, dynamic>>(
      context: context,
      title: initial == null ? 'Новая атака' : 'Редактировать атаку',
      maxHeightFactor: 0.74,
      body: StatefulBuilder(
        builder: (ctx, setLocal) {
          final isDark = Provider.of<ThemeProvider>(ctx, listen: false).isDark;
          return Column(
            children: [
              TextField(
                controller: nameCtl,
                decoration: AppStyles.inputDecoration(isDark).copyWith(
                  labelText: 'Название',
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: ability,
                isExpanded: true,
                decoration: AppStyles.inputDecoration(isDark).copyWith(
                  labelText: 'Характеристика (STR/DEX)',
                ),
                items: const [
                  DropdownMenuItem(
                      value: 'str', child: Text(AppStrings.strengthShort)),
                  DropdownMenuItem(
                      value: 'dex', child: Text(AppStrings.dexterityShort)),
                ],
                onChanged: (v) => setLocal(() => ability = v ?? 'str'),
              ),
              const SizedBox(height: 6),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(AppStrings.weaponProficiencyTitle),
                value: proficient,
                onChanged: (v) => setLocal(() => proficient = v),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: bonusOverrideCtl,
                keyboardType: TextInputType.number,
                decoration: AppStyles.inputDecoration(isDark).copyWith(
                  labelText: 'Бонус атаки (опц.)',
                  hintText: 'Если пусто — считается автоматически',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: dmgCtl,
                decoration: AppStyles.inputDecoration(isDark).copyWith(
                  labelText: 'Урон',
                  hintText: 'например: 1d8+3',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: typeCtl,
                decoration: AppStyles.inputDecoration(isDark).copyWith(
                  labelText: 'Тип урона',
                  hintText: 'колющий/рубящий/дробящий',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: notesCtl,
                maxLines: 2,
                decoration: AppStyles.inputDecoration(isDark).copyWith(
                  labelText: 'Заметки',
                ),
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
          onPressed: () {
            final name =
                nameCtl.text.trim().isEmpty ? 'Атака' : nameCtl.text.trim();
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

    return res;
  }
}
