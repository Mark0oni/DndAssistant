import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/api_service.dart';
import '../../styles/app_styles.dart';
import '../../providers/theme_provider.dart';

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
      final response = await ApiService.login(
        login: _loginCtrl.text.trim(),
        password: _passCtrl.text,
      );
      if (response['error'] != null) throw response;
      final accessToken = response['accessToken'];
      final refreshToken = response['refreshToken'];
      if (accessToken == null || refreshToken == null) {
        throw Exception('Не получены токены');
      }
      await ApiService.saveTokens(access: accessToken, refresh: refreshToken);
      Navigator.pop(context, true);
    } catch (e) {
      final error = e is Map ? e['error'] : e.toString();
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
                Text('Вход', style: AppStyles.titleMedium(isDark)),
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
                  validator: (v) => v!.isEmpty ? 'Введите пароль' : null,
                ),
                AppStyles.spacingLarge,
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _login,
                    style: AppStyles.buttonPrimary,
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Войти'),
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
