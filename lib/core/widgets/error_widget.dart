import 'package:flutter/material.dart';
import '../theme/app_styles.dart';
import '../constants/app_strings.dart';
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
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppStyles.error.withOpacity(themeIsDark ? 0.25 : 0.2),
                      AppStyles.error.withOpacity(themeIsDark ? 0.15 : 0.12),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppStyles.error.withOpacity(0.4),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppStyles.error.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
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
                style: AppStyles.titleMedium(themeIsDark).copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppStyles.error,
                  shadows: [
                    Shadow(
                      color: AppStyles.error.withOpacity(0.3),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
              if (onRetry != null) ...[
                const SizedBox(height: 32),
                ElevatedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text(AppStrings.retry),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppStyles.error,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppStyles.borderRadiusRoundValue,
                    ),
                    elevation: 4,
                    shadowColor: AppStyles.error.withOpacity(0.4),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
