import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/utils/error_handler.dart';
import '../../../core/widgets/app_button.dart';
import '../../../providers/auth_provider.dart';
import '../../main/screens/home_screen.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _loginCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _loginCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final ok = await context.read<AuthProvider>().login(
            _loginCtrl.text.trim(),
            _passCtrl.text,
          );
      if (!mounted) return;
      if (!ok) {
        ErrorHandler.show(
          context,
          context.read<AuthProvider>().error ?? AppStrings.unauthorized,
        );
        return;
      }
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (_) => false,
      );
    } catch (e) {
      if (mounted) ErrorHandler.show(context, e);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: AppStyles.background(isDark),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppStyles.paddingScreen,
          child: Form(
            key: _formKey,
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
                  AppStrings.loginAccountTitle,
                  style: AppStyles.titleLarge(isDark),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                AppSpacing.gap8,
                Text(
                  AppStrings.loginAccountSubtitle,
                  style: AppStyles.bodySecondary(isDark),
                ),
                AppSpacing.gap24,
                TextFormField(
                  controller: _loginCtrl,
                  decoration: AppStyles.inputDecoration(isDark).copyWith(
                    labelText: '${AppStrings.username} *',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? AppStrings.enterUsername
                      : null,
                ),
                AppSpacing.gap16,
                TextFormField(
                  controller: _passCtrl,
                  obscureText: _obscurePassword,
                  decoration: AppStyles.inputDecoration(isDark).copyWith(
                    labelText: '${AppStrings.password} *',
                    suffixIcon: IconButton(
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? AppStrings.enterPassword
                      : null,
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _isLoading
                        ? null
                        : () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const ForgotPasswordScreen(),
                              ),
                            );
                          },
                    child: const Text(AppStrings.forgotPassword),
                  ),
                ),
                AppSpacing.gap12,
                AppButton(
                  label: AppStrings.login,
                  icon: Icons.login,
                  onPressed: _isLoading ? null : _submit,
                  isLoading: _isLoading,
                  isFullWidth: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
