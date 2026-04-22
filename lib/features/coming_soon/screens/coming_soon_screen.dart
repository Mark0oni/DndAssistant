import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../providers/theme_provider.dart';

/// Заглушка для вкладки без реализованного функционала.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDark;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Center(
        child: Padding(
          padding: AppSpacing.screen,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.construction,
                size: 80,
                color: AppStyles.primaryAccent(isDark).withOpacity(0.6),
              ),
              AppSpacing.gap24,
              Text(
                'В разработке',
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: AppStyles.text(isDark),
                ),
                textAlign: TextAlign.center,
              ),
              AppSpacing.gap16,
              Container(
                padding: AppSpacing.symmetricH24V20,
                decoration: BoxDecoration(
                  color: AppStyles.card(isDark),
                  borderRadius: AppRadii.largeRadius,
                ),
                child: Text(
                  'Этот раздел пока недоступен.',
                  style: textTheme.bodyLarge?.copyWith(
                    color: AppStyles.text(isDark),
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
