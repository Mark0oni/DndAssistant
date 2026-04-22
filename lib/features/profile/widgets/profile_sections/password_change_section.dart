import 'package:flutter/material.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/constants/app_strings.dart';

/// Секция изменения пароля
class PasswordChangeSection extends StatelessWidget {
  final TextEditingController oldPasswordController;
  final TextEditingController newPasswordController;
  final TextEditingController confirmPasswordController;
  final bool obscureOldPassword;
  final bool obscureNewPassword;
  final bool obscureConfirmPassword;
  final ValueChanged<bool> onToggleOldPassword;
  final ValueChanged<bool> onToggleNewPassword;
  final ValueChanged<bool> onToggleConfirmPassword;
  final bool isLoading;
  final bool isDark;

  const PasswordChangeSection({
    super.key,
    required this.oldPasswordController,
    required this.newPasswordController,
    required this.confirmPasswordController,
    required this.obscureOldPassword,
    required this.obscureNewPassword,
    required this.obscureConfirmPassword,
    required this.onToggleOldPassword,
    required this.onToggleNewPassword,
    required this.onToggleConfirmPassword,
    required this.isLoading,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: AppSpacing.medium,
      decoration: BoxDecoration(
        color: AppStyles.primaryAccent(isDark).withOpacity(isDark ? 0.1 : 0.05),
        borderRadius: AppRadii.largeRadius,
        border: Border.all(
          color: AppStyles.primaryAccent(isDark).withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lock_outline,
                size: 18,
                color: AppStyles.primaryAccent(isDark),
              ),
              AppSpacing.w8,
              Text(
                AppStrings.passwordChangeTitle,
                style: textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppStyles.primaryAccent(isDark),
                ),
              ),
            ],
          ),
          AppSpacing.gap16,
          TextField(
            controller: oldPasswordController,
            obscureText: obscureOldPassword,
            enabled: !isLoading,
            decoration: AppStyles.inputDecoration(isDark).copyWith(
              labelText: AppStrings.oldPasswordLabel,
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(
                  obscureOldPassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () => onToggleOldPassword(!obscureOldPassword),
              ),
            ),
          ),
          AppSpacing.gap16,
          TextField(
            controller: newPasswordController,
            obscureText: obscureNewPassword,
            enabled: !isLoading,
            decoration: AppStyles.inputDecoration(isDark).copyWith(
              labelText: AppStrings.newPasswordLabel,
              prefixIcon: const Icon(Icons.lock),
              suffixIcon: IconButton(
                icon: Icon(
                  obscureNewPassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () => onToggleNewPassword(!obscureNewPassword),
              ),
            ),
          ),
          AppSpacing.gap16,
          TextField(
            controller: confirmPasswordController,
            obscureText: obscureConfirmPassword,
            enabled: !isLoading,
            decoration: AppStyles.inputDecoration(isDark).copyWith(
              labelText: AppStrings.repeatPasswordLabel,
              prefixIcon: const Icon(Icons.lock),
              suffixIcon: IconButton(
                icon: Icon(
                  obscureConfirmPassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () =>
                    onToggleConfirmPassword(!obscureConfirmPassword),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
