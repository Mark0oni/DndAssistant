import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/api_service.dart';
import '../../styles/app_styles.dart';
import '../../providers/theme_provider.dart';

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
      final response = await ApiService.register(
        login: _loginCtrl.text.trim(),
        password: _passCtrl.text,
        realName: _nameCtrl.text.trim(),
        age: int.tryParse(_ageCtrl.text) ?? 0,
        experience: _experience!,
        preferredRole: _role!,
      );
      if (response['error'] != null) throw response;
      Navigator.pop(context);
    } catch (e) {
      final error = e is Map ? e['error'] : 'Ошибка подключения';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: AppStyles.error),
      );
    } finally {
      setState(() => _isLoading = false);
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
            maxHeight: MediaQuery.of(context).size.height * 0.95),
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
                  decoration: AppStyles.inputDecoration(isDark)
                      .copyWith(labelText: 'Логин'),
                  validator: (v) => v!.isEmpty ? 'Введите логин' : null,
                ),
                AppStyles.spacingMedium,
                TextFormField(
                  controller: _passCtrl,
                  obscureText: true,
                  decoration: AppStyles.inputDecoration(isDark)
                      .copyWith(labelText: 'Пароль'),
                  validator: (v) => v!.length < 6 ? 'Минимум 6 символов' : null,
                ),
                AppStyles.spacingMedium,
                TextFormField(
                  controller: _confirmPassCtrl,
                  obscureText: true,
                  decoration: AppStyles.inputDecoration(isDark)
                      .copyWith(labelText: 'Подтвердите пароль'),
                  validator: (v) =>
                      v != _passCtrl.text ? 'Пароли не совпадают' : null,
                ),
                AppStyles.spacingMedium,
                TextFormField(
                  controller: _nameCtrl,
                  decoration: AppStyles.inputDecoration(isDark)
                      .copyWith(labelText: 'Реальное имя (необязательно)'),
                ),
                AppStyles.spacingMedium,
                TextFormField(
                  controller: _ageCtrl,
                  keyboardType: TextInputType.number,
                  decoration: AppStyles.inputDecoration(isDark)
                      .copyWith(labelText: 'Возраст'),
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
                  decoration: AppStyles.inputDecoration(isDark)
                      .copyWith(labelText: 'Опыт игры'),
                  items: _experiences
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => setState(() => _experience = v),
                  validator: (v) => v == null ? 'Выберите' : null,
                ),
                AppStyles.spacingMedium,
                DropdownButtonFormField<String>(
                  value: _role,
                  decoration: AppStyles.inputDecoration(isDark)
                      .copyWith(labelText: 'Роль'),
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
                        ? const CircularProgressIndicator(color: Colors.white)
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
