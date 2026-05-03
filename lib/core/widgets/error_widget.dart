import 'package:flutter/material.dart';
import '../theme/app_styles.dart';
import '../constants/app_strings.dart';
import 'app_button.dart';
import 'fantasy_decorations.dart';

/// Виджет для отображения ошибки с возможностью повтора
class ErrorDisplayWidget extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  final IconData icon;
  final bool isDark;

  const ErrorDisplayWidget({
    super.key,
    required this.message,
    this.onRetry,
    this.icon = Icons.error_outline,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    final themeIsDark = isDark || isDarkTheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: FantasyCard(
          isDark: themeIsDark,
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppStyles.error.withOpacity(themeIsDark ? 0.16 : 0.10),
                  borderRadius: AppStyles.borderRadiusLargeValue,
                  border: Border.all(
                    color: AppStyles.error.withOpacity(0.4),
                    width: 2,
                  ),
                  
                ),
                child: Icon(
                  icon,
                  size: 64,
                  color: AppStyles.error,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                message,
                textAlign: TextAlign.center,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppStyles.error,
                ),
              ),
              if (onRetry != null) ...[
                const SizedBox(height: 32),
                AppButton(
                  label: AppStrings.retry,
                  icon: Icons.refresh,
                  onPressed: onRetry,
                  type: AppButtonType.destructive,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
