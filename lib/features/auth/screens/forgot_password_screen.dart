import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/utils/error_handler.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_overlay_toast.dart';
import '../../../core/widgets/section_toolbar.dart';
import '../../../providers/auth_provider.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _loading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _emailChecked = false;
  String? _resetToken;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  bool _hasLatinLetters(String value) => RegExp(r'[A-Za-z]').hasMatch(value);

  Future<void> _checkEmail() async {
    final email = _emailCtrl.text.trim().toLowerCase();
    if (email.isEmpty) {
      ErrorHandler.show(context, AppStrings.emailRequired);
      return;
    }
    final emailOk = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
    if (!emailOk) {
      ErrorHandler.show(context, AppStrings.emailInvalid);
      return;
    }
    setState(() => _loading = true);
    try {
      final auth = context.read<AuthProvider>();
      final data = await auth.requestPasswordReset(email);
      if (!mounted) return;
      if (data == null) {
        ErrorHandler.show(context, auth.error ?? AppStrings.error);
        return;
      }
      final exists = data['exists'] == true;
      if (!exists) {
        setState(() {
          _emailChecked = false;
          _resetToken = null;
        });
        ErrorHandler.show(context, AppStrings.forgotEmailNotFound);
        return;
      }
      final token = data['resetToken'];
      if (token is! String || token.trim().isEmpty) {
        ErrorHandler.show(context, AppStrings.error);
        return;
      }
      setState(() {
        _emailChecked = true;
        _resetToken = token.trim();
      });
      AppMessenger.showSuccess(context, AppStrings.forgotEmailVerified);
    } catch (e) {
      if (mounted) ErrorHandler.show(context, e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _submitReset() async {
    final token = _resetToken?.trim() ?? '';
    if (token.length < 16) {
      ErrorHandler.show(context, AppStrings.forgotResetTokenMissing);
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final auth = context.read<AuthProvider>();
    try {
      final ok = await auth.resetPasswordWithToken(
        token: token,
        newPassword: _passCtrl.text,
      );
      if (!mounted) return;
      if (!ok) {
        ErrorHandler.show(context, auth.error ?? AppStrings.error);
        return;
      }
      AppMessenger.showSuccess(context, AppStrings.passwordResetSuccess);
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) ErrorHandler.show(context, e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppStyles.paddingScreen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(AppStyles.navigationBackIcon),
                ),
              ),
              AppSpacing.gap8,
              Text(
                AppStrings.forgotAccessTitle,
                style: textTheme.displayMedium?.copyWith(
                  height: 1.1,
                  color: AppStyles.text(isDark),
                ),
                softWrap: true,
              ),
              AppSpacing.gap8,
              Text(
                AppStrings.forgotAccessSubtitle,
                style: AppStyles.bodySecondary(isDark),
                softWrap: true,
              ),
              AppSpacing.gap24,
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: AppStyles.inputDecoration(isDark).copyWith(
                  labelText: AppStrings.emailLabel,
                ),
              ),
              AppSpacing.gap12,
              AppButton(
                label: AppStrings.forgotCheckEmailButton,
                type: AppButtonType.secondaryOutlined,
                onPressed: _loading ? null : _checkEmail,
                isFullWidth: true,
              ),
              if (_emailChecked) ...[
                AppSpacing.gap20,
                SectionToolbar(
                  padding: EdgeInsets.zero,
                  title: AppStrings.forgotPasswordHintTitle,
                  subtitle: AppStrings.forgotPasswordHintSubtitle,
                  icon: Icons.lock_outline_rounded,
                  isDark: isDark,
                ),
                AppSpacing.gap8,
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _passCtrl,
                        obscureText: _obscurePassword,
                        decoration: AppStyles.inputDecoration(isDark).copyWith(
                          labelText: '${AppStrings.password} *',
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword),
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                        validator: (v) {
                          final value = v ?? '';
                          if (value.length < AppConstants.minPasswordLength) {
                            return AppStrings.minPasswordLength;
                          }
                          if (!_hasLatinLetters(value)) {
                            return AppStrings.passwordLatinRequired;
                          }
                          return null;
                        },
                      ),
                      AppSpacing.gap16,
                      TextFormField(
                        controller: _confirmCtrl,
                        obscureText: _obscureConfirmPassword,
                        decoration: AppStyles.inputDecoration(isDark).copyWith(
                          labelText: '${AppStrings.confirmPassword} *',
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                              () => _obscureConfirmPassword =
                                  !_obscureConfirmPassword,
                            ),
                            icon: Icon(
                              _obscureConfirmPassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                        validator: (v) => v != _passCtrl.text
                            ? AppStrings.passwordsDoNotMatch
                            : null,
                      ),
                    ],
                  ),
                ),
                AppSpacing.gap24,
                AppButton(
                  label: AppStrings.saveNewPassword,
                  onPressed: _loading ? null : _submitReset,
                  isLoading: _loading,
                  isFullWidth: true,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
