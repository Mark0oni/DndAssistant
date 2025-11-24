import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../styles/app_styles.dart';
import '../../providers/theme_provider.dart';
import 'login_dialog.dart';
import 'register_dialog.dart';
import '../home_screen.dart';
import '../../services/api_service.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  @override
  void initState() {
    super.initState();
    _checkToken();
  }

  Future<void> _checkToken() async {
    try {
      await ApiService.getUser();
      if (mounted) {
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => const HomeScreen()));
      }
    } catch (e) {
      await ApiService.logout();
    }
  }

  void _showLogin() async {
    final success = await showDialog<bool>(
        context: context, builder: (_) => const LoginDialog());
    if (success == true && mounted) {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const HomeScreen()));
    }
  }

  void _showRegister() {
    showDialog(context: context, builder: (_) => const RegisterDialog());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDark;
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode : Icons.dark_mode,
              color: isDark ? Colors.yellow : Colors.grey[800],
            ),
            onPressed: () {
              themeProvider.toggleTheme();
            },
            tooltip: isDark ? 'Светлая тема' : 'Тёмная тема',
          ),
        ],
      ),
      backgroundColor: AppStyles.background(isDark),
      body: SafeArea(
        child: Padding(
          padding: AppStyles.paddingScreen,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('DnD Assistant', style: AppStyles.titleLarge(isDark)),
              AppStyles.spacingMedium,
              Text(
                'Твой личный помощник для игры в Dungeons & Dragons',
                textAlign: TextAlign.center,
                style: AppStyles.bodySecondary(isDark),
              ),
              AppStyles.spacingLarge,
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _showLogin,
                  style: AppStyles.buttonPrimary,
                  child: const Text('Войти'),
                ),
              ),
              AppStyles.spacingSmall,
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _showRegister,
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
