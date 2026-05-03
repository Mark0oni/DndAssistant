import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/app_button.dart';
import '../../../providers/theme_provider.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import '../../../providers/auth_provider.dart';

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
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final auth = context.read<AuthProvider>();
      if (auth.isAuthed) return;
      try {
        await auth.checkAuth();
      } catch (_) {}
    });
  }

  void _openLogin() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void _openRegister() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RegisterScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDark;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppStyles.background(isDark),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: [
                SingleChildScrollView(
                  padding: AppStyles.paddingScreen,
                  child: ConstrainedBox(
                    constraints:
                        BoxConstraints(minHeight: constraints.maxHeight),
                    child: IntrinsicHeight(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: AppSpacing.screen,
                            decoration: BoxDecoration(
                              color: AppStyles.primaryAccent(isDark)
                                  .withOpacity(isDark ? 0.20 : 0.14),
                              borderRadius: AppRadii.largeRadius,
                              border: Border.all(
                                color: AppStyles.primaryAccent(isDark)
                                    .withOpacity(isDark ? 0.45 : 0.35),
                                width: 2,
                              ),
                            ),
                            child: Icon(
                              Icons.casino,
                              size: 80,
                              color: AppStyles.primaryAccent(isDark),
                            ),
                          ),
                          AppSpacing.gap32,
                          SizedBox(
                            width: double.infinity,
                            child: Text(
                              AppStrings.appName,
                              textAlign: TextAlign.center,
                              style: textTheme.displayLarge?.copyWith(
                                fontWeight: FontWeight.w900,
                                color: AppStyles.primaryAccent(isDark),
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          AppSpacing.gap16,
                          Text(
                            AppStrings.appDescription,
                            textAlign: TextAlign.center,
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppStyles.textSecondary(isDark),
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                          AppSpacing.gap48,
                          AppButton(
                            label: AppStrings.login,
                            onPressed: _openLogin,
                            isFullWidth: true,
                            icon: Icons.login,
                          ),
                          AppSpacing.gap16,
                          AppButton(
                            label: AppStrings.register,
                            onPressed: _openRegister,
                            isFullWidth: true,
                            icon: Icons.person_add_alt_1,
                            type: AppButtonType.secondaryOutlined,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: IconButton(
                    icon: Icon(
                      isDark ? Icons.light_mode : Icons.dark_mode,
                      color: AppStyles.themeIconColor(isDark),
                    ),
                    onPressed: themeProvider.toggleTheme,
                    tooltip:
                        isDark ? AppStrings.lightTheme : AppStrings.darkTheme,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
