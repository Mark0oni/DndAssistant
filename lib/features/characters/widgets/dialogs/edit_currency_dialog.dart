import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/theme_provider.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../domain/models/character/character_model.dart';
import 'styled_dialog.dart';

/// Диалог редактирования денег
class EditCurrencyDialog {
  static Future<Map<String, int>?> show({
    required BuildContext context,
    required Character character,
  }) async {
    final cp = TextEditingController(text: '${character.currency['cp'] ?? 0}');
    final sp = TextEditingController(text: '${character.currency['sp'] ?? 0}');
    final ep = TextEditingController(text: '${character.currency['ep'] ?? 0}');
    final gp = TextEditingController(text: '${character.currency['gp'] ?? 0}');
    final pp = TextEditingController(text: '${character.currency['pp'] ?? 0}');

    int toInt(TextEditingController c) =>
        int.tryParse(c.text.trim())?.clamp(0, 999999) ?? 0;

    final isDark = Provider.of<ThemeProvider>(context, listen: false).isDark;
    final result = await StyledDialog.show<Map<String, int>>(
      context: context,
      title: 'Деньги',
      maxHeightFactor: 0.74,
      body: Column(
        children: [
          _moneyField(isDark, 'Медные (ММ)', cp),
          const SizedBox(height: 10),
          _moneyField(isDark, 'Серебряные (СМ)', sp),
          const SizedBox(height: 10),
          _moneyField(isDark, 'Электрум (ЭМ)', ep),
          const SizedBox(height: 10),
          _moneyField(isDark, 'Золотые (ЗМ)', gp),
          const SizedBox(height: 10),
          _moneyField(isDark, 'Платиновые (ПМ)', pp),
        ],
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppStyles.text(isDark),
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
            Navigator.pop(context, {
              'cp': toInt(cp),
              'sp': toInt(sp),
              'ep': toInt(ep),
              'gp': toInt(gp),
              'pp': toInt(pp),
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

    return result;
  }

  static Widget _moneyField(
      bool isDark, String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: AppStyles.inputDecoration(isDark).copyWith(labelText: label),
    );
  }
}
