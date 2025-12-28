import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_styles.dart';
import '../../../providers/theme_provider.dart';

class AiScreen extends StatelessWidget {
  const AiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDark;

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.smart_toy,
                size: 80,
                color: AppStyles.primary.withOpacity(0.6),
              ),
              const SizedBox(height: 24),
              Text(
                'Раздел ИИ',
                style: AppStyles.titleMedium(isDark).copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                decoration: BoxDecoration(
                  color: AppStyles.card(isDark),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: AppStyles.standardShadow(isDark),
                ),
                child: Text(
                  'Данный контент будет реализован\nв рамках диплома',
                  style: AppStyles.body(isDark).copyWith(
                    fontSize: 18,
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
