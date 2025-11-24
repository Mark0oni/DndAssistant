import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../styles/app_styles.dart';
import '../../providers/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        final isDark = themeProvider.isDark;

        return Scaffold(
          body: Padding(
            padding: AppStyles.paddingScreen,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Настройки', style: AppStyles.titleMedium(isDark)),
                AppStyles.spacingLarge,
                Card(
                  child: ListTile(
                    leading: Icon(
                      isDark ? Icons.dark_mode : Icons.light_mode,
                      color: AppStyles.primary,
                    ),
                    title: Text('Тёмная тема', style: AppStyles.body(isDark)),
                    trailing: Switch(
                      value: isDark,
                      activeColor: AppStyles.primary,
                      onChanged: (_) => themeProvider.toggleTheme(),
                    ),
                  ),
                ),
                AppStyles.spacingLarge,
                Text(
                  'Версия приложения: 1.0.0\n© 2025 Сергеев В.А.',
                  style: TextStyle(
                    color: AppStyles.textSecondary(isDark),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
