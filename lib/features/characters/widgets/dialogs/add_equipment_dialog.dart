import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/theme_provider.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/constants/app_strings.dart';
import 'styled_dialog.dart';

/// Диалог добавления предмета
class AddEquipmentDialog {
  static Future<String?> show({
    required BuildContext context,
  }) async {
    final nameCtl = TextEditingController();

    final result = await StyledDialog.show<String>(
      context: context,
      title: 'Добавить предмет',
      maxHeightFactor: 0.5,
      body: StatefulBuilder(
        builder: (ctx, setLocal) {
          final isDark = Provider.of<ThemeProvider>(ctx, listen: false).isDark;
          return TextField(
            controller: nameCtl,
            decoration: AppStyles.inputDecoration(isDark).copyWith(
              labelText: 'Название предмета',
              hintText: 'Например: Меч +1',
            ),
            autofocus: true,
          );
        },
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppStyles.text(
                Provider.of<ThemeProvider>(context, listen: false).isDark),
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
            final name = nameCtl.text.trim();
            if (name.isEmpty) return;
            Navigator.pop(context, name);
          },
          child: Text(
            AppStrings.add,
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
}
