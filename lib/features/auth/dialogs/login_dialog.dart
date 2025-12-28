import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/theme_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/error_handler.dart';
import '../../../core/widgets/auto_fit_text.dart';

class LoginDialog extends StatefulWidget {
  const LoginDialog({super.key});

  @override
  State<LoginDialog> createState() => _LoginDialogState();
}

class _LoginDialogState extends State<LoginDialog> {
  final _formKey = GlobalKey<FormState>();
  final _loginCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _loginCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await context.read<AuthProvider>().login(
            _loginCtrl.text.trim(),
            _passCtrl.text,
          );

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ErrorHandler.show(context, e);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDark;

    final mediaQuery = MediaQuery.of(context);
    final availableHeight =
        mediaQuery.size.height - mediaQuery.viewInsets.bottom;
    final maxDialogHeight =
        (availableHeight * 0.9).clamp(300.0, double.infinity);

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      clipBehavior: Clip.antiAlias,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: maxDialogHeight,
          maxWidth: mediaQuery.size.width * 0.95,
        ),
        padding: AppStyles.paddingScreen,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppStyles.card(isDark),
              AppStyles.card(isDark).withOpacity(0.98),
            ],
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.5 : 0.2),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppStyles.primary.withOpacity(isDark ? 0.2 : 0.15),
                        AppStyles.primary.withOpacity(isDark ? 0.15 : 0.1),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppStyles.primary.withOpacity(0.3),
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.login,
                    size: 48,
                    color: AppStyles.primary,
                  ),
                ),
                const SizedBox(height: 24),
                AutoFitText(
                  AppStrings.loginTitle,
                  maxLines: 2,
                  minFontSize: 16,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppStyles.titleMedium(isDark).copyWith(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: AppStyles.primary,
                    shadows: [
                      Shadow(
                        color: AppStyles.primary.withOpacity(0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
                AppStyles.spacingLarge,
                TextFormField(
                  controller: _loginCtrl,
                  style: AppStyles.body(isDark),
                  decoration: AppStyles.inputDecoration(isDark).copyWith(
                    labelText: AppStrings.username,
                    labelStyle: AppStyles.bodySecondary(isDark),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? AppStrings.enterUsername
                      : null,
                ),
                AppStyles.spacingMedium,
                TextFormField(
                  controller: _passCtrl,
                  obscureText: true,
                  style: AppStyles.body(isDark),
                  decoration: AppStyles.inputDecoration(isDark).copyWith(
                    labelText: AppStrings.password,
                    labelStyle: AppStyles.bodySecondary(isDark),
                  ),
                  validator: (v) => (v == null || v.isEmpty)
                      ? AppStrings.enterPassword
                      : null,
                ),
                AppStyles.spacingLarge,
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppStyles.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppStyles.borderRadiusRoundValue,
                      ),
                      elevation: 6,
                      shadowColor: AppStyles.primary.withOpacity(0.4),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            AppStrings.login,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
