import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import '../theme/app_styles.dart';

/// Универсальный инлайн-блок ошибки для диалогов и форм
/// 
/// Используется в местах, где нужно показать запрет/валидацию рядом с полем,
/// а не тостом (например: «нельзя добавить себя»)
class AppInlineError extends StatelessWidget {
  final bool isDark;
  final String message;

  const AppInlineError({
    super.key,
    required this.isDark,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppStyles.error.withValues(alpha: isDark ? 0.14 : 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppStyles.error.withValues(alpha: isDark ? 0.55 : 0.45),
          width: 1,
        ),
      ),
      child: Padding(
        padding: AppSpacing.symmetricH12V10,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: AppStyles.error,
              size: 22,
            ),
            AppSpacing.w10,
            Expanded(
              child: Text(
                message,
                style: textTheme.bodySmall?.copyWith(
                  color: AppStyles.error,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

