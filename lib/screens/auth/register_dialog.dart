import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../styles/app_styles.dart';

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

    if (!mounted) return;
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

      if (!mounted) return;

      if (response['error'] != null) throw response;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response['message'] ?? 'Успешно!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      final error = e is Map ? e['error'] : 'Ошибка подключения';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: AppStyles.error),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.95,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.95,
        ),
        padding: AppStyles.padding,
        decoration: BoxDecoration(
          color: AppStyles.card,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [AppStyles.cardShadow],
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Регистрация', style: AppStyles.titleMedium),
                AppStyles.spacingLarge,

                TextFormField(
                  controller: _loginCtrl,
                  decoration: AppStyles.inputDecoration.copyWith(
                    labelText: 'Логин',
                  ),
                  validator: (v) => v!.isEmpty ? 'Введите логин' : null,
                ),
                AppStyles.spacing,

                TextFormField(
                  controller: _passCtrl,
                  obscureText: true,
                  decoration: AppStyles.inputDecoration.copyWith(
                    labelText: 'Пароль',
                  ),
                  validator: (v) => v!.length < 6 ? 'Минимум 6 символов' : null,
                ),
                AppStyles.spacing,

                TextFormField(
                  controller: _confirmPassCtrl,
                  obscureText: true,
                  decoration: AppStyles.inputDecoration.copyWith(
                    labelText: 'Подтвердите пароль',
                  ),
                  validator: (v) =>
                      v != _passCtrl.text ? 'Пароли не совпадают' : null,
                ),
                AppStyles.spacing,

                TextFormField(
                  controller: _nameCtrl,
                  decoration: AppStyles.inputDecoration.copyWith(
                    labelText: 'Реальное имя (необязательно)',
                  ),
                ),
                AppStyles.spacing,

                TextFormField(
                  controller: _ageCtrl,
                  keyboardType: TextInputType.number,
                  decoration: AppStyles.inputDecoration.copyWith(
                    labelText: 'Возраст',
                  ),
                  validator: (v) {
                    final age = int.tryParse(v ?? '');
                    if (age == null || age < 10 || age > 100)
                      return 'Возраст 10–100';
                    return null;
                  },
                ),
                AppStyles.spacing,

                DropdownButtonFormField<String>(
                  value: _experience,
                  decoration: AppStyles.inputDecoration.copyWith(
                    labelText: 'Опыт игры',
                  ),
                  items: _experiences
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => setState(() => _experience = v),
                  validator: (v) => v == null ? 'Выберите' : null,
                ),
                AppStyles.spacing,

                DropdownButtonFormField<String>(
                  value: _role,
                  decoration: AppStyles.inputDecoration.copyWith(
                    labelText: 'Роль',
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
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Зарегистрироваться'),
                  ),
                ),

                AppStyles.spacing,
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Назад'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
