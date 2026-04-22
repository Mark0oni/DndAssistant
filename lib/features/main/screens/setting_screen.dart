import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:jwt_decode/jwt_decode.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../providers/theme_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../auth/screens/welcome_screen.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../data/api/secure_storage.dart';
import '../../../core/widgets/section_toolbar.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/utils/error_handler.dart';
import '../widgets/settings/change_password_dialog.dart';
import '../widgets/settings/edit_profile_info_dialog.dart';
import '../widgets/settings/manage_roles_dialog.dart';
import '../widgets/settings/settings_chevron_action_row.dart';
import '../widgets/settings/settings_device_tile.dart';
import '../widgets/settings/settings_row.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<({List<dynamic> sessions, String? currentSid})>? _devicesFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _devicesFuture ??= _loadDevices();
  }

  void _refreshDevices() {
    if (!mounted) return;
    setState(() {
      _devicesFuture = _loadDevices();
    });
  }

  Future<({List<dynamic> sessions, String? currentSid})> _loadDevices() async {
    final auth = context.read<AuthProvider>();
    final currentSid = await _currentSid();
    if (!mounted) {
      throw Exception(AppStrings.authSessionsLoadError);
    }
    final sessions = await auth.getAuthSessions();
    return (sessions: sessions, currentSid: currentSid);
  }

  Future<String?> _currentSid() async {
    String? sidFrom(String? token) {
      if (token == null || token.isEmpty) return null;
      try {
        final payload = Jwt.parseJwt(token);
        final sid = payload['sid'];
        return sid?.toString();
      } catch (_) {
        return null;
      }
    }

    final fromRefresh = sidFrom(await SecureStorage.getRefreshToken());
    if (fromRefresh != null && fromRefresh.isNotEmpty) return fromRefresh;
    return sidFrom(await SecureStorage.getAccessToken());
  }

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

  Future<void> _handleLogoutAllDevices(BuildContext context) async {
    if (!context.mounted) return;

    final isDark = context.read<ThemeProvider>().isDark;
    final confirmed = await AppConfirmDialog.show(
      context,
      title: AppStrings.logoutFromAllDevices,
      confirmText: AppStrings.logoutAllDevicesDialogConfirm,
      cancelText: AppStrings.cancel,
      isDark: isDark,
    );

    if (confirmed != true || !context.mounted) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (!context.mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      final ok = await authProvider.logoutAllDevices();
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

  Future<void> _handleLogoutDevice(
    BuildContext context, {
    required String sessionId,
  }) async {
    if (!context.mounted) return;

    final currentSid = await _currentSid();
    if (!context.mounted) return;
    final isCurrent = currentSid != null && currentSid == sessionId;

    final isDark = context.read<ThemeProvider>().isDark;
    final confirmed = await AppConfirmDialog.show(
      context,
      title: isCurrent
          ? AppStrings.deviceLogoutThisDeviceTitle
          : AppStrings.deviceLogoutOtherDeviceTitle,
      confirmText: AppStrings.deviceLogout,
      cancelText: AppStrings.cancel,
      isDark: isDark,
    );

    if (confirmed != true || !context.mounted) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (!context.mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      final ok = await authProvider.revokeAuthSession(sessionId);
      if (!context.mounted) return;

      Navigator.of(context).pop(); // закрыть индикатор загрузки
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

      if (isCurrent) {
        // Отзыв текущей сессии — локальный выход как при logout
        final loggedOut = await authProvider.logout();
        if (!context.mounted) return;
        if (!loggedOut) {
          final detail = authProvider.error?.trim();
          context.showAppToast(
            (detail != null && detail.isNotEmpty)
                ? detail
                : AppStrings.logoutError,
            kind: AppToastKind.error,
          );
          await authProvider.discardLocalSession();
        }
        if (!context.mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const WelcomeScreen()),
        );
      } else {
        context.showAppToast(
          AppStrings.authSessionEnded,
          kind: AppToastKind.success,
        );
        _refreshDevices();
      }
    } catch (e) {
      if (!context.mounted) return;
      Navigator.of(context).pop(); // закрыть индикатор загрузки
      context.showAppToast(
        '${AppStrings.logoutError}: ${ErrorHandler.message(e)}',
        kind: AppToastKind.error,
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
                child: SettingsRow(
                  isDark: isDark,
                  icon: Icons.badge_outlined,
                  iconColor: AppStyles.primaryAccent(isDark),
                  title: AppStrings.settingsRowEditProfile,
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
                child: SettingsRow(
                  isDark: isDark,
                  icon: Icons.lock_outline,
                  iconColor: AppStyles.primaryAccent(isDark),
                  title: AppStrings.settingsRowChangePassword,
                ),
              ),
              AppSpacing.gap12,
              AppSurface(
                isDark: isDark,
                variant: AppSurfaceVariant.card,
                onTap: () => showDialog(
                  context: context,
                  builder: (_) => ManageRolesDialog(isDark: isDark),
                ),
                padding: AppSpacing.symmetricH20V12,
                child: SettingsRow(
                  isDark: isDark,
                  icon: Icons.swap_horiz,
                  iconColor: AppStyles.primaryAccent(isDark),
                  title: AppStrings.settingsRowManageRoles,
                ),
              ),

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
                padding: AppSpacing.symmetricH20V12,
                child: Row(
                  children: [
                    Container(
                      padding: AppStyles.paddingSmall,
                      decoration: BoxDecoration(
                        color: AppStyles.primaryAccent(isDark)
                            .withOpacity(isDark ? 0.18 : 0.12),
                        borderRadius: AppRadii.mediumRadius,
                        border: Border.all(
                          color: AppStyles.primaryAccent(isDark).withOpacity(0.3),
                          width: 1.5,
                        ),
                        
                      ),
                      child: Icon(
                        isDark ? Icons.dark_mode : Icons.light_mode,
                        color: AppStyles.primaryAccent(isDark),
                        size: 24,
                      ),
                    ),
                    AppSpacing.w16,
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
                      onChanged: (_) {
                        context.read<ThemeProvider>().toggleTheme();
                      },
                    ),
                  ],
                ),
              ),

              AppStyles.spacingLarge,

              SectionToolbar(
                title: AppStrings.settingsSecurityTitle,
                subtitle: AppStrings.settingsSecuritySubtitle,
                icon: Icons.security_outlined,
                isDark: isDark,
              ),
              // Активные устройства
              FutureBuilder<({List<dynamic> sessions, String? currentSid})>(
                future: _devicesFuture,
                builder: (context, snapshot) {
                  final items = snapshot.data?.sessions ?? const [];
                  final currentSid = snapshot.data?.currentSid;

                  return AppSurface(
                    isDark: isDark,
                    variant: AppSurfaceVariant.card,
                    padding: AppSpacing.symmetricH20V16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.activeDevices,
                          style: AppStyles.body(isDark).copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        AppSpacing.gap6,
                        Text(
                          AppStrings.activeDevicesDescription,
                          style: AppStyles.bodySecondary(isDark).copyWith(
                            fontSize: 13,
                          ),
                        ),
                        AppSpacing.gap12,
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) ...[
                          const Center(child: CircularProgressIndicator()),
                        ] else if (snapshot.hasError) ...[
                          Text(
                            ErrorHandler.message(snapshot.error!),
                            style: AppStyles.body(isDark)
                                .copyWith(color: AppStyles.error),
                          ),
                          AppSpacing.gap10,
                          TextButton(
                            onPressed: _refreshDevices,
                            child: Text(AppStrings.retry),
                          ),
                        ] else if (items.isEmpty) ...[
                          Text(
                            AppStrings.noActiveAuthDevices,
                            style: AppStyles.bodySecondary(isDark),
                          ),
                        ] else ...[
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: items.length,
                            separatorBuilder: (_, __) => AppSpacing.gap10,
                            itemBuilder: (context, index) {
                              final item = items[index];
                              final id =
                                  (item is Map ? item['id'] : null)?.toString() ??
                                      '';
                              return SettingsDeviceTile(
                                isDark: isDark,
                                item: item,
                                isCurrent: currentSid != null && currentSid == id,
                                onLogout: (sid) => _handleLogoutDevice(
                                  context,
                                  sessionId: sid,
                                ),
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),

              AppSpacing.gap12,

              // Выход со всех устройств
              AppSurface(
                isDark: isDark,
                variant: AppSurfaceVariant.card,
                onTap: () => _handleLogoutAllDevices(context),
                padding: AppSpacing.symmetricH20V12,
                child: SettingsChevronActionRow(
                  isDark: isDark,
                  icon: Icons.devices_other,
                  leadingColor: AppStyles.primaryAccent(isDark),
                  title: AppStrings.logoutFromAllDevices,
                  titleColor: AppStyles.text(isDark),
                ),
              ),

              AppSpacing.gap32,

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
                child: SettingsChevronActionRow(
                  isDark: isDark,
                  icon: Icons.logout,
                  leadingColor: AppStyles.primaryAccent(isDark),
                  title: AppStrings.logoutFromAccount,
                  titleColor: AppStyles.primaryAccent(isDark),
                  chevronColor: AppStyles.primaryAccent(isDark).withOpacity(0.75),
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
                            fontSize: 12,
                          ),
                    ),
                    AppSpacing.gap4,
                    Text(
                      AppStrings.appCopyrightNotice,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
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
