import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/utils/error_handler.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/section_toolbar.dart';
import '../../../providers/auth_provider.dart';
import '../../main/screens/home_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _loginCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _birthDateCtrl = TextEditingController();

  final _experiences = [AppStrings.beginner, AppStrings.amateur, AppStrings.experienced];
  final _roles = [AppStrings.player, AppStrings.master];

  String? _experience;
  String? _role;
  bool _isLoading = false;
  bool _isCheckingUsername = false;
  bool? _isUsernameAvailable;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  Timer? _usernameDebounce;

  @override
  void initState() {
    super.initState();
    _loginCtrl.addListener(_onLoginChanged);
  }

  @override
  void dispose() {
    _usernameDebounce?.cancel();
    _loginCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmPassCtrl.dispose();
    _nameCtrl.dispose();
    _birthDateCtrl.dispose();
    super.dispose();
  }

  bool _hasLatinLetters(String value) => RegExp(r'[A-Za-z]').hasMatch(value);

  int? _calculateAge(DateTime? birthDate) {
    if (birthDate == null) return null;
    final now = DateTime.now();
    var age = now.year - birthDate.year;
    final hasBirthdayThisYear =
        now.month > birthDate.month || (now.month == birthDate.month && now.day >= birthDate.day);
    if (!hasBirthdayThisYear) {
      age -= 1;
    }
    return age;
  }

  DateTime? _parseBirthDate(String input) {
    final value = input.trim();
    if (!RegExp(r'^\d{2}\.\d{2}\.\d{4}$').hasMatch(value)) {
      return null;
    }
    final parts = value.split('.');
    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) return null;
    if (year < 1900 || month < 1 || month > 12 || day < 1) return null;
    final date = DateTime(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      return null;
    }
    return date;
  }

  void _onLoginChanged() {
    final login = _loginCtrl.text.trim();
    if (login.isEmpty) {
      setState(() {
        _isUsernameAvailable = null;
        _isCheckingUsername = false;
      });
      return;
    }
    _usernameDebounce?.cancel();
    // Дебаунс нужен, чтобы не спамить API при каждом вводе символа.
    _usernameDebounce = Timer(const Duration(milliseconds: 400), () async {
      setState(() => _isCheckingUsername = true);
      final available = await context.read<AuthProvider>().checkUsernameAvailable(login);
      if (!mounted) return;
      setState(() {
        _isCheckingUsername = false;
        _isUsernameAvailable = available;
      });
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final birthDate = _parseBirthDate(_birthDateCtrl.text);
    final age = _calculateAge(birthDate);
    if (age == null || age < AppConstants.minUserAge || age > AppConstants.maxUserAge) {
      ErrorHandler.show(context, AppStrings.birthDateInvalid);
      return;
    }
    if (_isUsernameAvailable == false) {
      ErrorHandler.show(context, AppStrings.usernameTaken);
      return;
    }

    setState(() => _isLoading = true);
    final auth = context.read<AuthProvider>();
    try {
      final ok = await auth.register(
        login: _loginCtrl.text.trim(),
        email: _emailCtrl.text.trim().toLowerCase(),
        password: _passCtrl.text,
        realName: _nameCtrl.text.trim(),
        age: age,
        experience: _experience!,
        preferredRole: _role!,
      );
      if (!mounted) return;
      if (!ok) {
        ErrorHandler.show(context, auth.error ?? AppStrings.error);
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
    final usernameSuffix = _isCheckingUsername
        ? const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : (_isUsernameAvailable == null
            ? null
            : Icon(
                _isUsernameAvailable! ? Icons.check_circle : Icons.error,
                color: _isUsernameAvailable! ? Colors.green : Colors.red,
              ));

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
                  icon: const Icon(Icons.arrow_back_ios_new),
                ),
              ),
              AppSpacing.gap8,
              Text(AppStrings.registerTitle, style: AppStyles.titleLarge(isDark), maxLines: 1, overflow: TextOverflow.ellipsis),
              AppSpacing.gap8,
              Text(AppStrings.registerSubtitle, style: AppStyles.bodySecondary(isDark)),
              AppSpacing.gap20,
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _loginCtrl,
                      decoration: AppStyles.inputDecoration(isDark).copyWith(
                        labelText: '${AppStrings.username} *',
                        suffixIcon: usernameSuffix,
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? AppStrings.enterUsername : null,
                    ),
                    AppSpacing.gap16,
                    TextFormField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: AppStyles.inputDecoration(isDark).copyWith(
                        labelText: AppStrings.emailLabel,
                      ),
                      validator: (v) {
                        final value = (v ?? '').trim();
                        if (value.isEmpty) return AppStrings.emailRequired;
                        final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
                        return ok ? null : AppStrings.emailInvalid;
                      },
                    ),
                    AppSpacing.gap16,
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: AppStyles.inputDecoration(isDark).copyWith(
                        labelText: AppStrings.realName,
                      ),
                    ),
                    AppSpacing.gap16,
                    TextFormField(
                      controller: _birthDateCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        _BirthDateInputFormatter(),
                      ],
                      decoration: AppStyles.inputDecoration(isDark).copyWith(
                        labelText: AppStrings.birthDateLabel,
                        hintText: AppStrings.birthDateHint,
                        suffixIcon: const Icon(Icons.badge_outlined),
                      ),
                      validator: (v) {
                        final birthDate = _parseBirthDate(v ?? '');
                        final age = _calculateAge(birthDate);
                        if (age == null ||
                            age < AppConstants.minUserAge ||
                            age > AppConstants.maxUserAge) {
                          return AppStrings.birthDateInvalid;
                        }
                        return null;
                      },
                    ),
                    AppSpacing.gap16,
                    SectionToolbar(
                      padding: EdgeInsets.zero,
                      title: AppStrings.registerPasswordHintTitle,
                      subtitle: AppStrings.registerPasswordHintSubtitle,
                      icon: Icons.lock_outline_rounded,
                      isDark: isDark,
                    ),
                    AppSpacing.gap8,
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
                      controller: _confirmPassCtrl,
                      obscureText: _obscureConfirmPassword,
                      decoration: AppStyles.inputDecoration(isDark).copyWith(
                        labelText: '${AppStrings.confirmPassword} *',
                        suffixIcon: IconButton(
                          onPressed: () => setState(
                            () => _obscureConfirmPassword = !_obscureConfirmPassword,
                          ),
                          icon: Icon(
                            _obscureConfirmPassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                      validator: (v) =>
                          v != _passCtrl.text ? AppStrings.passwordsDoNotMatch : null,
                    ),
                    AppSpacing.gap16,
                    SectionToolbar(
                      padding: EdgeInsets.zero,
                      title: AppStrings.registerExperienceHintTitle,
                      subtitle: AppStrings.registerExperienceHintSubtitle,
                      icon: Icons.school_outlined,
                      isDark: isDark,
                    ),
                    AppSpacing.gap8,
                    DropdownButtonFormField<String>(
                      initialValue: _experience,
                      decoration: AppStyles.inputDecoration(isDark).copyWith(
                        labelText: '${AppStrings.experience} *',
                      ),
                      items: _experiences
                          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                          .toList(),
                      onChanged: (v) => setState(() => _experience = v),
                      validator: (v) => v == null ? AppStrings.selectOption : null,
                    ),
                    AppSpacing.gap16,
                    SectionToolbar(
                      padding: EdgeInsets.zero,
                      title: AppStrings.registerRoleHintTitle,
                      subtitle: AppStrings.registerRoleHintSubtitle,
                      icon: Icons.groups_2_outlined,
                      isDark: isDark,
                    ),
                    AppSpacing.gap8,
                    DropdownButtonFormField<String>(
                      initialValue: _role,
                      decoration: AppStyles.inputDecoration(isDark).copyWith(
                        labelText: '${AppStrings.role} *',
                      ),
                      items:
                          _roles.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                      onChanged: (v) => setState(() => _role = v),
                      validator: (v) => v == null ? AppStrings.selectOption : null,
                    ),
                  ],
                ),
              ),
              AppSpacing.gap24,
              AppButton(
                label: AppStrings.registration,
                icon: Icons.person_add_alt_1,
                onPressed: _isLoading ? null : _submit,
                isLoading: _isLoading,
                isFullWidth: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BirthDateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    final trimmed = digits.length > 8 ? digits.substring(0, 8) : digits;
    final buffer = StringBuffer();

    for (var i = 0; i < trimmed.length; i++) {
      if (i == 2 || i == 4) {
        buffer.write('.');
      }
      buffer.write(trimmed[i]);
    }

    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
