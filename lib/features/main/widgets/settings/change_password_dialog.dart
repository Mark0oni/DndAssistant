import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/utils/error_handler.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../../../providers/auth_provider.dart';

class ChangePasswordDialog extends StatefulWidget {
  final bool isDark;

  const ChangePasswordDialog({super.key, required this.isDark});

  @override
  State<ChangePasswordDialog> createState() => ChangePasswordDialogState();
}

class ChangePasswordDialogState extends State<ChangePasswordDialog> {
  late final TextEditingController _oldPasswordController;
  late final TextEditingController _newPasswordController;
  late final TextEditingController _confirmPasswordController;
  bool _obscureOld = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _oldPasswordController = TextEditingController();
    _newPasswordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  bool _validate() {
    final oldPassword = _oldPasswordController.text.trim();
    final newPassword = _newPasswordController.text.trim();
    final confirm = _confirmPasswordController.text.trim();

    if (oldPassword.isEmpty) {
      context.showAppToast(
        AppStrings.enterOldPassword,
        kind: AppToastKind.error,
      );
      return false;
    }
    if (newPassword.isEmpty) {
      context.showAppToast(
        AppStrings.enterNewPassword,
        kind: AppToastKind.error,
      );
      return false;
    }
    if (newPassword.length < AppConstants.minPasswordLength) {
      context.showAppToast(
        AppStrings.newPasswordMinLength,
        kind: AppToastKind.error,
      );
      return false;
    }
    if (confirm.isEmpty) {
      context.showAppToast(
        AppStrings.repeatNewPassword,
        kind: AppToastKind.error,
      );
      return false;
    }
    if (newPassword != confirm) {
      context.showAppToast(
        AppStrings.passwordsDoNotMatchError,
        kind: AppToastKind.error,
      );
      return false;
    }
    if (newPassword == oldPassword) {
      context.showAppToast(
        AppStrings.newPasswordMustDifferFromOld,
        kind: AppToastKind.error,
      );
      return false;
    }
    return true;
  }

  Future<void> _save() async {
    if (_isLoading) return;
    if (!_validate()) return;

    setState(() => _isLoading = true);
    try {
      final ok = await context.read<AuthProvider>().changePassword(
            oldPassword: _oldPasswordController.text.trim(),
            newPassword: _newPasswordController.text.trim(),
          );

      if (!mounted) return;

      if (!ok) {
        setState(() => _isLoading = false);
        final detail = context.read<AuthProvider>().error?.trim();
        context.showAppToast(
          (detail != null && detail.isNotEmpty)
              ? detail
              : AppStrings.passwordChangeError,
          kind: AppToastKind.error,
        );
        return;
      }

      AppMessenger.popRouteAndShow(
        context,
        message: AppStrings.profileAndPasswordUpdated,
        kind: AppToastKind.success,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      context.showAppToast(
        '${AppStrings.errorPrefix} ${ErrorHandler.message(e)}',
        kind: AppToastKind.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      title: AppStrings.profileSettingsPasswordTitle,
      subtitle: AppStrings.profileSettingsPasswordSubtitle,
      icon: Icons.lock_outline,
      isDark: widget.isDark,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _oldPasswordController,
            obscureText: _obscureOld,
            enabled: !_isLoading,
            decoration: AppStyles.inputDecoration(widget.isDark).copyWith(
              labelText: AppStrings.oldPasswordLabel,
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureOld
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: _isLoading
                    ? null
                    : () => setState(() => _obscureOld = !_obscureOld),
              ),
            ),
          ),
          AppSpacing.gap16,
          TextField(
            controller: _newPasswordController,
            obscureText: _obscureNew,
            enabled: !_isLoading,
            decoration: AppStyles.inputDecoration(widget.isDark).copyWith(
              labelText: AppStrings.newPasswordLabel,
              prefixIcon: const Icon(Icons.lock),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureNew
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: _isLoading
                    ? null
                    : () => setState(() => _obscureNew = !_obscureNew),
              ),
            ),
          ),
          AppSpacing.gap16,
          TextField(
            controller: _confirmPasswordController,
            obscureText: _obscureConfirm,
            enabled: !_isLoading,
            decoration: AppStyles.inputDecoration(widget.isDark).copyWith(
              labelText: AppStrings.repeatPasswordLabel,
              prefixIcon: const Icon(Icons.lock),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirm
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: _isLoading
                    ? null
                    : () =>
                        setState(() => _obscureConfirm = !_obscureConfirm),
              ),
            ),
          ),
          if (_isLoading)
            Padding(
              padding: AppSpacing.padTop16,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
      actions: [
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: AppStrings.cancel,
                onPressed: _isLoading ? null : () => Navigator.pop(context),
                type: AppButtonType.secondaryOutlined,
                size: AppButtonSize.compact,
              ),
            ),
            AppSpacing.w12,
            Expanded(
              child: AppButton(
                label: AppStrings.save,
                onPressed: _save,
                isLoading: _isLoading,
                type: AppButtonType.positive,
                size: AppButtonSize.compact,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
