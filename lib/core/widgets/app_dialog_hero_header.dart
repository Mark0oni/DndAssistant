import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../theme/app_accent_scope.dart';
import '../theme/app_radii.dart';
import '../theme/app_styles.dart';
import 'auto_fit_text.dart';

/// Шапка диалога в акцентном цвете (заголовок / подзаголовок / иконка), для [AppDialog]
class AppDialogHeroHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool isDark;
  /// Если задан — фон шапки вместо стандартного акцентного
  final Color? color;
  final bool showClose;

  const AppDialogHeroHeader({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.isDark,
    this.color,
    this.showClose = true,
  });

  @override
  Widget build(BuildContext context) {
    final bg = color ?? AppAccentScope.resolve(context, isDark);
    return Material(
      color: bg,
      child: Padding(
        padding: AppStyles.paddingDialog,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: AppStyles.paddingSmall,
              decoration: BoxDecoration(
                color: AppStyles.white.withOpacity(0.18),
                borderRadius: AppRadii.mediumRadius,
                border: Border.all(
                  color: AppStyles.white.withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              child: Icon(
                icon,
                color: AppStyles.white,
                size: 24,
              ),
            ),
            AppStyles.spacingWidthXLarge,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AutoFitText(
                    title,
                    maxLines: 3,
                    minFontSize: 14,
                    overflow: TextOverflow.ellipsis,
                    style: AppStyles.dialogTitle(isDark),
                  ),
                  if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
                    AppStyles.spacingHeightTiny,
                    AutoFitText(
                      subtitle!,
                      maxLines: 2,
                      minFontSize: 10,
                      overflow: TextOverflow.ellipsis,
                      style: AppStyles.dialogSubtitleStyle(isDark),
                    ),
                  ],
                ],
              ),
            ),
            if (showClose)
              IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.close),
                color: AppStyles.white,
                tooltip: AppStrings.cancel,
              ),
          ],
        ),
      ),
    );
  }
}
