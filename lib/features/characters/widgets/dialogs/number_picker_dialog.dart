import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/theme_provider.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialog.dart';

/// Диалог для выбора числа
class NumberPickerDialog {
  static Future<int?> show({
    required BuildContext context,
    required String title,
    required String subtitle,
    required int initial,
    required int min,
    required int max,
  }) async {
    int v = initial.clamp(min, max);

    return AppDialog.show<int>(
      context,
      title: title,
      maxHeightFactor: 0.46,
      content: StatefulBuilder(
        builder: (ctx, setLocal) {
          final isDark = Provider.of<ThemeProvider>(ctx, listen: false).isDark;
          final secondary = AppStyles.textSecondary(isDark);
          final textTheme = Theme.of(ctx).textTheme;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(color: secondary),
              ),
              AppSpacing.gap14,
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: v > min ? () => setLocal(() => v--) : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  AppSpacing.w8,
                  Container(
                    padding: AppSpacing.symmetricH32V16,
                    decoration: BoxDecoration(
                      color: AppStyles.primaryAccent(isDark).withOpacity(isDark ? 0.18 : 0.12),
                      borderRadius: AppRadii.largeRadius,
                      border: Border.all(
                        color: AppStyles.primaryAccent(isDark).withOpacity(0.4),
                        width: 2,
                      ),
                      
                    ),
                    child: Text(
                      '$v',
                      style: textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: AppStyles.primaryAccent(isDark),
                      ),
                    ),
                  ),
                  AppSpacing.w8,
                  IconButton(
                    onPressed: v < max ? () => setLocal(() => v++) : null,
                    icon: const Icon(Icons.add_circle_outline),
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
          label: AppStrings.ok,
          onPressed: () => Navigator.pop(context, v),
          size: AppButtonSize.compact,
        ),
      ],
    );
  }
}

