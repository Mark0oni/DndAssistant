import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/theme_provider.dart';
import '../../services/api_service.dart';
import '../../styles/app_styles.dart';
import '../../utils/error_handler.dart';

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

  final _experiences = ['Новичок', 'Средний', 'Ветеран', 'Мастер'];
  final _roles = ['Игрок', 'Мастер'];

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
      await ApiService.register(
        login: _loginCtrl.text.trim(),
        password: _passCtrl.text,
        realName: _nameCtrl.text.trim(),
        age: int.tryParse(_ageCtrl.text) ?? 0,
        experience: _experience!,
        preferredRole: _role!,
      );

      if (mounted) Navigator.pop(context);
    } catch (e) {
      ErrorHandler.show(context, e);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDark;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.95,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.95,
        ),
        padding: AppStyles.paddingScreen,
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [AppStyles.cardShadow],
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Регистрация', style: AppStyles.titleMedium(isDark)),
                AppStyles.spacingLarge,
                TextFormField(
                  controller: _loginCtrl,
                  style: AppStyles.body(isDark),
                  decoration: AppStyles.inputDecoration(isDark).copyWith(
                    labelText: 'Логин',
                    labelStyle: AppStyles.bodySecondary(isDark),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Введите логин' : null,
                ),
                AppStyles.spacingMedium,
                TextFormField(
                  controller: _passCtrl,
                  obscureText: true,
                  style: AppStyles.body(isDark),
                  decoration: AppStyles.inputDecoration(isDark).copyWith(
                    labelText: 'Пароль',
                    labelStyle: AppStyles.bodySecondary(isDark),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Введите пароль';
                    if (v.length < 6) return 'Минимум 6 символов';
                    return null;
                  },
                ),
                AppStyles.spacingMedium,
                TextFormField(
                  controller: _confirmPassCtrl,
                  obscureText: true,
                  style: AppStyles.body(isDark),
                  decoration: AppStyles.inputDecoration(isDark).copyWith(
                    labelText: 'Подтвердите пароль',
                    labelStyle: AppStyles.bodySecondary(isDark),
                  ),
                  validator: (v) =>
                      (v != _passCtrl.text) ? 'Пароли не совпадают' : null,
                ),
                AppStyles.spacingMedium,
                TextFormField(
                  controller: _nameCtrl,
                  style: AppStyles.body(isDark),
                  decoration: AppStyles.inputDecoration(isDark).copyWith(
                    labelText: 'Реальное имя (необязательно)',
                    labelStyle: AppStyles.bodySecondary(isDark),
                  ),
                ),
                AppStyles.spacingMedium,
                TextFormField(
                  controller: _ageCtrl,
                  keyboardType: TextInputType.number,
                  style: AppStyles.body(isDark),
                  decoration: AppStyles.inputDecoration(isDark).copyWith(
                    labelText: 'Возраст',
                    labelStyle: AppStyles.bodySecondary(isDark),
                  ),
                  validator: (v) {
                    final age = int.tryParse(v ?? '');
                    return (age == null || age < 10 || age > 100)
                        ? 'Возраст 10–100'
                        : null;
                  },
                ),
                AppStyles.spacingMedium,
                DropdownButtonFormField<String>(
                  value: _experience,
                  decoration: AppStyles.inputDecoration(isDark).copyWith(
                    labelText: 'Опыт игры',
                    labelStyle: AppStyles.bodySecondary(isDark),
                  ),
                  items: _experiences
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => setState(() => _experience = v),
                  validator: (v) => v == null ? 'Выберите' : null,
                ),
                AppStyles.spacingMedium,
                DropdownButtonFormField<String>(
                  value: _role,
                  decoration: AppStyles.inputDecoration(isDark).copyWith(
                    labelText: 'Роль',
                    labelStyle: AppStyles.bodySecondary(isDark),
                  ),
                  items: _roles
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => setState(() => _role = v),
                  validator: (v) => v == null ? 'Выберите' : null,
                ),
                AppStyles.spacingLarge,
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _register,
                    style: AppStyles.buttonPrimary,
                    child: _isLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Зарегистрироваться'),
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
