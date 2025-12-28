import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/theme_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/error_handler.dart';
import '../../../core/widgets/auto_fit_text.dart';

class RegisterDialog extends StatefulWidget {
  const RegisterDialog({super.key});

  @override
  State<RegisterDialog> createState() => _RegisterDialogState();
}

class _RegisterDialogState extends State<RegisterDialog> {
  final _formKey = GlobalKey<FormState>();

  final _loginCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();

  String? _experience;
  String? _role;

  bool _isLoading = false;

  final _experiences = [
    AppStrings.beginner,
    AppStrings.intermediate,
    AppStrings.veteran,
    AppStrings.masterExperience,
  ];
  final _roles = [AppStrings.player, AppStrings.master];

  @override
  void dispose() {
    _loginCtrl.dispose();
    _passCtrl.dispose();
    _confirmPassCtrl.dispose();
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await context.read<AuthProvider>().register(
            login: _loginCtrl.text.trim(),
            password: _passCtrl.text,
            realName: _nameCtrl.text.trim(),
            age: int.tryParse(_ageCtrl.text) ?? 0,
            experience: _experience!,
            preferredRole: _role!,
          );

      if (mounted) Navigator.pop(context);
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
                    Icons.person_add,
                    size: 48,
                    color: AppStyles.primary,
                  ),
                ),
                const SizedBox(height: 24),
                AutoFitText(
                  AppStrings.registration,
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
                  validator: (v) {
                    if (v == null || v.isEmpty) return AppStrings.enterPassword;
                    if (v.length < 6) return AppStrings.minPasswordLength;
                    return null;
                  },
                ),
                AppStyles.spacingMedium,
                TextFormField(
                  controller: _confirmPassCtrl,
                  obscureText: true,
                  style: AppStyles.body(isDark),
                  decoration: AppStyles.inputDecoration(isDark).copyWith(
                    labelText: AppStrings.confirmPassword,
                    labelStyle: AppStyles.bodySecondary(isDark),
                  ),
                  validator: (v) => (v != _passCtrl.text)
                      ? AppStrings.passwordsDoNotMatch
                      : null,
                ),
                AppStyles.spacingMedium,
                TextFormField(
                  controller: _nameCtrl,
                  style: AppStyles.body(isDark),
                  decoration: AppStyles.inputDecoration(isDark).copyWith(
                    labelText: AppStrings.realName,
                    labelStyle: AppStyles.bodySecondary(isDark),
                  ),
                ),
                AppStyles.spacingMedium,
                TextFormField(
                  controller: _ageCtrl,
                  keyboardType: TextInputType.number,
                  style: AppStyles.body(isDark),
                  decoration: AppStyles.inputDecoration(isDark).copyWith(
                    labelText: AppStrings.age,
                    labelStyle: AppStyles.bodySecondary(isDark),
                  ),
                  validator: (v) {
                    final age = int.tryParse(v ?? '');
                    return (age == null || age < 10 || age > 100)
                        ? AppStrings.ageRange
                        : null;
                  },
                ),
                AppStyles.spacingMedium,
                DropdownButtonFormField<String>(
                  value: _experience,
                  decoration: AppStyles.inputDecoration(isDark).copyWith(
                    labelText: AppStrings.experience,
                    labelStyle: AppStyles.bodySecondary(isDark),
                  ),
                  items: _experiences
                      .map((e) => DropdownMenuItem(
                            value: e,
                            child: Text(
                              e,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _experience = v),
                  validator: (v) => v == null ? AppStrings.selectOption : null,
                  isExpanded: true,
                ),
                AppStyles.spacingMedium,
                DropdownButtonFormField<String>(
                  value: _role,
                  decoration: AppStyles.inputDecoration(isDark).copyWith(
                    labelText: AppStrings.role,
                    labelStyle: AppStyles.bodySecondary(isDark),
                  ),
                  items: _roles
                      .map((e) => DropdownMenuItem(
                            value: e,
                            child: Text(
                              e,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _role = v),
                  validator: (v) => v == null ? AppStrings.selectOption : null,
                  isExpanded: true,
                ),
                AppStyles.spacingLarge,
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _register,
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
                            AppStrings.register,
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
