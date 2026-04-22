import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/theme_provider.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../domain/models/character/character_model.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialog.dart';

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
    final result = await AppDialog.show<Map<String, int>>(
      context,
      title: AppStrings.currencyTitle,
      maxHeightFactor: 0.74,
      content: Column(
        children: [
          _moneyField(isDark, AppStrings.currencyCopper, cp),
          AppSpacing.gap10,
          _moneyField(isDark, AppStrings.currencySilver, sp),
          AppSpacing.gap10,
          _moneyField(isDark, AppStrings.currencyElectrum, ep),
          AppSpacing.gap10,
          _moneyField(isDark, AppStrings.currencyGold, gp),
          AppSpacing.gap10,
          _moneyField(isDark, AppStrings.currencyPlatinum, pp),
        ],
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
            Navigator.pop(context, {
              'cp': toInt(cp),
              'sp': toInt(sp),
              'ep': toInt(ep),
              'gp': toInt(gp),
              'pp': toInt(pp),
            });
          },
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
