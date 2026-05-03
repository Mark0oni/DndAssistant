import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/theme_provider.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialog.dart';

/// Диалог добавления предмета
class AddEquipmentDialog {
  static Future<String?> show({
    required BuildContext context,
    String? initialName,
    String? title,
    String? confirmLabel,
  }) async {
    final nameCtl = TextEditingController(text: initialName ?? '');

    final result = await AppDialog.show<String>(
      context,
      title: title ?? AppStrings.addItem,
      maxHeightFactor: 0.5,
      content: StatefulBuilder(
        builder: (ctx, setLocal) {
          final isDark = Provider.of<ThemeProvider>(ctx, listen: false).isDark;
          return TextField(
            controller: nameCtl,
            decoration: AppStyles.inputDecoration(isDark).copyWith(
              labelText: AppStrings.equipmentNameLabel,
              hintText: AppStrings.equipmentNameHint,
            ),
            autofocus: true,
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
          label: confirmLabel ?? AppStrings.add,
          size: AppButtonSize.compact,
          onPressed: () {
            final name = nameCtl.text.trim();
            if (name.isEmpty) return;
            Navigator.pop(context, name);
          },
        ),
      ],
    );

    return result;
  }
}
