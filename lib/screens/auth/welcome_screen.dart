import 'package:flutter/material.dart';
import 'login_dialog.dart';
import 'register_dialog.dart';
import '../../styles/app_styles.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _showLogin(BuildContext context) {
    showDialog(context: context, builder: (_) => const LoginDialog());
  }

  void _showRegister(BuildContext context) {
    showDialog(context: context, builder: (_) => const RegisterDialog());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyles.background,
      body: SafeArea(
        child: Padding(
          padding: AppStyles.padding,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('DnD Assistant', style: AppStyles.titleLarge),
              AppStyles.spacing,
              Text(
                'Твой личный помощник для игры в Dungeons & Dragons',
                textAlign: TextAlign.center,
                style: AppStyles.bodySecondary,
              ),
              AppStyles.spacingXL,

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _showLogin(context),
                  style: AppStyles.buttonPrimary,
                  child: const Text('Войти'),
                ),
              ),
              AppStyles.spacing,

              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => _showRegister(context),
                  style: AppStyles.buttonOutlined,
                  child: const Text('Зарегистрироваться'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
