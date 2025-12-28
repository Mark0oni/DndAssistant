import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../providers/theme_provider.dart';
import '../dialogs/login_dialog.dart';
import '../dialogs/register_dialog.dart';
import '../../main/screens/home_screen.dart';
import '../../../data/api/api_service.dart';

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
      await ApiService.getUser().timeout(
        const Duration(seconds: 5),
      );
      if (mounted) {
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => const HomeScreen()));
      }
    } on TimeoutException {
    } catch (e) {
      try {
        await ApiService.logout();
      } catch (_) {
      }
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
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDark;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppStyles.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode : Icons.dark_mode,
              color: AppStyles.themeIconColor(isDark),
            ),
            onPressed: () {
              themeProvider.toggleTheme();
            },
            tooltip: isDark ? AppStrings.lightTheme : AppStrings.darkTheme,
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
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppStyles.primary.withOpacity(isDark ? 0.2 : 0.15),
                      AppStyles.primary.withOpacity(isDark ? 0.15 : 0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: AppStyles.primary.withOpacity(0.3),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppStyles.primary.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.casino,
                  size: 80,
                  color: AppStyles.primary,
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: Text(
                  AppStrings.appName,
                  textAlign: TextAlign.center,
                  style: AppStyles.titleLarge(isDark).copyWith(
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    shadows: [
                      Shadow(
                        color: AppStyles.primary.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                AppStrings.appDescription,
                textAlign: TextAlign.center,
                style: AppStyles.bodySecondary(isDark).copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _showLogin,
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
                  child: const Text(
                    AppStrings.login,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _showRegister,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppStyles.primary,
                    side: BorderSide(
                      color: AppStyles.primary,
                      width: 2,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppStyles.borderRadiusRoundValue,
                    ),
                  ),
                  child: Text(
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
    );
  }
}
