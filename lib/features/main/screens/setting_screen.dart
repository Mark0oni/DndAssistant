import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_styles.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../providers/theme_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../auth/screens/welcome_screen.dart';
import '../../../core/widgets/fantasy_decorations.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _handleLogout(BuildContext context) async {
    if (!context.mounted) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Показываем индикатор загрузки
    if (!context.mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      await authProvider.logout();
      if (!context.mounted) return;

      Navigator.of(context).pop(); // Закрываем индикатор загрузки
      if (!context.mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      );
    } catch (e) {
      if (!context.mounted) return;

      Navigator.of(context).pop(); // Закрываем индикатор загрузки
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppStrings.logoutError}: ${e.toString()}'),
          backgroundColor: AppStyles.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppStyles.paddingScreen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Тема приложения
              FantasyCard(
                isDark: isDark,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppStyles.primary.withOpacity(isDark ? 0.3 : 0.2),
                            AppStyles.primary.withOpacity(isDark ? 0.2 : 0.12),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppStyles.primary.withOpacity(0.3),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppStyles.primary.withOpacity(0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        isDark ? Icons.dark_mode : Icons.light_mode,
                        color: AppStyles.primary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        AppStrings.darkTheme,
                        style: AppStyles.body(isDark).copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Switch(
                      value: isDark,
                      activeColor: AppStyles.primary,
                      onChanged: (_) {
                        context.read<ThemeProvider>().toggleTheme();
                      },
                    ),
                  ],
                ),
              ),

              AppStyles.spacingLarge,

              // Выход из аккаунта
              FantasyCard(
                isDark: isDark,
                onTap: () => _handleLogout(context),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppStyles.error.withOpacity(isDark ? 0.3 : 0.2),
                            AppStyles.error.withOpacity(isDark ? 0.2 : 0.12),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppStyles.error.withOpacity(0.3),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppStyles.error.withOpacity(0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.logout,
                        color: AppStyles.error,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.logoutFromAccount,
                            style: AppStyles.body(isDark).copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppStyles.error,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppStrings.logoutFromAccountDescription,
                            style: AppStyles.bodySecondary(isDark).copyWith(
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: AppStyles.error.withOpacity(0.7),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Информация о версии
              Center(
                child: Column(
                  children: [
                    Text(
                      AppStrings.appVersion,
                      style: TextStyle(
                        color: AppStyles.textSecondary(isDark),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '© 2025 Сергеев В.А.',
                      style: TextStyle(
                        color: AppStyles.textSecondary(isDark),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
