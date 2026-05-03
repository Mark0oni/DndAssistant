import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_accent_scope.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../providers/theme_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/game_tab_entry_notifier.dart';
import '../../auth/screens/welcome_screen.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../core/widgets/section_toolbar.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/utils/error_handler.dart';
import '../widgets/settings/change_password_dialog.dart';
import '../widgets/settings/edit_profile_info_dialog.dart';
import '../widgets/settings/manage_roles_dialog.dart';
import '../../../core/widgets/marquee_text.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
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
      final ok = await authProvider.logout();
      if (!context.mounted) return;

      Navigator.of(context).pop(); // Закрываем индикатор загрузки
      if (!context.mounted) return;

      if (!ok) {
        final detail = authProvider.error?.trim();
        context.showAppToast(
          (detail != null && detail.isNotEmpty)
              ? detail
              : AppStrings.logoutError,
          kind: AppToastKind.error,
        );
        return;
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      );
    } catch (e) {
      if (!context.mounted) return;

      Navigator.of(context).pop(); // Закрываем индикатор загрузки
      if (!context.mounted) return;

      context.showAppToast(
        '${AppStrings.logoutError}: ${ErrorHandler.message(e)}',
        kind: AppToastKind.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    final showManageRolesRow =
        context.watch<GameTabEntryNotifier>().entryCompletedForCurrentUser ==
            true;
    const settingsAccent = Color(0xFF5AB8FF);
    final appBarIconColor =
        AppStyles.appBarIconForeground(isDark, settingsAccent);

    return AppAccentScope(
      accentColor: settingsAccent,
      child: Scaffold(
        appBar: AppBar(
          title: MarqueeText(text: AppStrings.settings),
          iconTheme: IconThemeData(color: appBarIconColor, size: 24),
          actionsIconTheme: IconThemeData(color: appBarIconColor),
          leading: IconButton(
            icon: const Icon(AppStyles.navigationBackIcon),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: AppStyles.paddingScreen,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionToolbar(
                  title: AppStrings.profileSettingsTitle,
                  subtitle: AppStrings.profileSettingsSubtitle,
                  icon: Icons.person_outline,
                  isDark: isDark,
                ),
                AppSpacing.gap12,
                AppSurface(
                  isDark: isDark,
                  variant: AppSurfaceVariant.card,
                  onTap: () => showDialog(
                    context: context,
                    builder: (_) => EditProfileInfoDialog(isDark: isDark),
                  ),
                  padding: AppSpacing.symmetricH20V12,
                  child: Row(
                    children: [
                      Icon(
                        Icons.badge_outlined,
                        color: AppStyles.primaryAccent(isDark),
                      ),
                      AppSpacing.w12,
                      Expanded(
                        child: Text(
                          AppStrings.settingsRowEditProfile,
                          style: AppStyles.body(isDark).copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: AppStyles.textSecondary(isDark),
                      ),
                    ],
                  ),
                ),
                AppSpacing.gap12,
                AppSurface(
                  isDark: isDark,
                  variant: AppSurfaceVariant.card,
                  onTap: () => showDialog(
                    context: context,
                    builder: (_) => ChangePasswordDialog(isDark: isDark),
                  ),
                  padding: AppSpacing.symmetricH20V12,
                  child: Row(
                    children: [
                      Icon(
                        Icons.lock_outline,
                        color: AppStyles.primaryAccent(isDark),
                      ),
                      AppSpacing.w12,
                      Expanded(
                        child: Text(
                          AppStrings.settingsRowChangePassword,
                          style: AppStyles.body(isDark).copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: AppStyles.textSecondary(isDark),
                      ),
                    ],
                  ),
                ),
                if (showManageRolesRow) ...[
                  AppSpacing.gap12,
                  AppSurface(
                    isDark: isDark,
                    variant: AppSurfaceVariant.card,
                    onTap: () => showDialog(
                      context: context,
                      builder: (_) => ManageRolesDialog(isDark: isDark),
                    ),
                    padding: AppSpacing.symmetricH20V12,
                    child: Row(
                      children: [
                        Icon(
                          Icons.swap_horiz,
                          color: AppStyles.primaryAccent(isDark),
                        ),
                        AppSpacing.w12,
                        Expanded(
                          child: Text(
                            AppStrings.settingsRowManageRoles,
                            style: AppStyles.body(isDark).copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: AppStyles.textSecondary(isDark),
                        ),
                      ],
                    ),
                  ),
                ],

                AppSpacing.gap20,
                SectionToolbar(
                  title: AppStrings.settingsAppearanceTitle,
                  subtitle: AppStrings.settingsAppearanceSubtitle,
                  icon: Icons.palette_outlined,
                  isDark: isDark,
                ),
                // Тема приложения
                AppSurface(
                  isDark: isDark,
                  variant: AppSurfaceVariant.card,
                  onTap: () => context.read<ThemeProvider>().toggleTheme(),
                  padding: AppSpacing.symmetricH20V12,
                  child: Row(
                    children: [
                      Icon(
                        isDark ? Icons.dark_mode : Icons.light_mode,
                        color: AppStyles.primaryAccent(isDark),
                      ),
                      AppSpacing.w12,
                      Expanded(
                        child: Text(
                          AppStrings.darkTheme,
                          style: AppStyles.body(isDark).copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Switch(
                        value: isDark,
                        activeColor: AppStyles.primaryAccent(isDark),
                        onChanged: (_) {
                          context.read<ThemeProvider>().toggleTheme();
                        },
                      ),
                    ],
                  ),
                ),

                AppStyles.spacingLarge,

                SectionToolbar(
                  title: AppStrings.settingsAccountTitle,
                  subtitle: AppStrings.settingsAccountSubtitle,
                  icon: Icons.person_outline,
                  isDark: isDark,
                ),
                // Выход из аккаунта
                AppSurface(
                  isDark: isDark,
                  variant: AppSurfaceVariant.card,
                  onTap: () => _handleLogout(context),
                  padding: AppSpacing.symmetricH20V12,
                  child: Row(
                    children: [
                      Icon(
                        Icons.logout,
                        color: AppStyles.primaryAccent(isDark),
                      ),
                      AppSpacing.w12,
                      Expanded(
                        child: Text(
                          AppStrings.logoutFromAccount,
                          style: AppStyles.body(isDark).copyWith(
                            color: AppStyles.primaryAccent(isDark),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: AppStyles.textSecondary(isDark),
                      ),
                    ],
                  ),
                ),

                AppSpacing.gap32,

                // Информация о версии
                Center(
                  child: Column(
                    children: [
                      Text(
                        AppStrings.appVersion,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppStyles.textSecondary(isDark),
                            ),
                      ),
                      AppSpacing.gap4,
                      Text(
                        AppStrings.appCopyrightNotice,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppStyles.textSecondary(isDark),
                            ),
                      ),
                    ],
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
