import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/game_tab_entry_notifier.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/utils/error_handler.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_dialog.dart';
import 'profile_sections/password_change_section.dart';
import 'profile_sections/roles_management_section.dart';

/// Диалог редактирования профиля
class EditProfileDialog extends StatefulWidget {
  final bool isDark;
  final String currentUsername;
  final String currentEmail;
  final List<String> currentRoles;
  final String? currentRealName;
  final int? currentAge;
  final String? currentExperience;

  const EditProfileDialog({
    super.key,
    required this.isDark,
    required this.currentUsername,
    required this.currentEmail,
    required this.currentRoles,
    this.currentRealName,
    this.currentAge,
    this.currentExperience,
  });

  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  late TextEditingController _usernameController;
  late TextEditingController _emailController;
  late TextEditingController _realNameController;
  late TextEditingController _ageController;
  late TextEditingController _oldPasswordController;
  late TextEditingController _newPasswordController;
  late TextEditingController _confirmPasswordController;
  late bool _isMaster;
  late bool _isPlayer;
  String? _selectedExperience;
  bool _isLoading = false;
  bool _obscureOldPassword = true;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;
  Timer? _usernameDebounce;
  bool _isCheckingUsername = false;
  bool? _isUsernameAvailable;

  final _experiences = [
    AppStrings.beginner,
    AppStrings.amateur,
    AppStrings.experienced,
  ];

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController(text: widget.currentUsername);
    _emailController = TextEditingController(text: widget.currentEmail);
    _realNameController =
        TextEditingController(text: widget.currentRealName ?? '');
    _ageController = TextEditingController(
      text: widget.currentAge != null ? widget.currentAge.toString() : '',
    );
    _oldPasswordController = TextEditingController();
    _newPasswordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
    _isMaster = widget.currentRoles.contains(AppStrings.master);
    _isPlayer = widget.currentRoles.contains(AppStrings.player);
    // Проверяем, что текущий опыт есть в списке доступных значений
    if (widget.currentExperience != null &&
        _experiences.contains(widget.currentExperience)) {
      _selectedExperience = widget.currentExperience;
    } else {
      // Если текущего значения нет в списке, оставляем null чтобы показать подсказку
      _selectedExperience = null;
    }
    _usernameController.addListener(_onUsernameChanged);
  }

  bool get _canRemoveMaster => _isMaster && _isPlayer;
  bool get _canRemovePlayer => _isPlayer && _isMaster;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _realNameController.dispose();
    _ageController.dispose();
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    _usernameDebounce?.cancel();
    super.dispose();
  }

  void _onUsernameChanged() {
    final username = _usernameController.text.trim();
    if (username.isEmpty || username == widget.currentUsername) {
      if (mounted) {
        setState(() {
          _isUsernameAvailable = null;
          _isCheckingUsername = false;
        });
      }
      return;
    }

    _usernameDebounce?.cancel();
    // Ограничиваем частоту запросов, чтобы не перегружать API
    _usernameDebounce = Timer(const Duration(milliseconds: 400), () async {
      if (!mounted) return;
      setState(() => _isCheckingUsername = true);
      final available = await context.read<AuthProvider>().checkUsernameAvailable(username);
      if (!mounted) return;
      setState(() {
        _isCheckingUsername = false;
        _isUsernameAvailable = available;
      });
    });
  }

  bool _validatePasswordChange() {
    final oldPassword = _oldPasswordController.text.trim();
    final newPassword = _newPasswordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    // Если все поля пустые, пароль не меняется
    if (oldPassword.isEmpty && newPassword.isEmpty && confirmPassword.isEmpty) {
      return true;
    }

    // Если хотя бы одно поле заполнено, все должны быть заполнены
    if (oldPassword.isEmpty) {
      context.showAppToast(
        AppStrings.enterOldPassword,
        kind: AppToastKind.error,
      );
      return false;
    }

    if (newPassword.isEmpty) {
      context.showAppToast(
        AppStrings.enterNewPassword,
        kind: AppToastKind.error,
      );
      return false;
    }

    if (newPassword.length < AppConstants.minPasswordLength) {
      context.showAppToast(
        AppStrings.newPasswordMinLength,
        kind: AppToastKind.error,
      );
      return false;
    }

    if (confirmPassword.isEmpty) {
      context.showAppToast(
        AppStrings.repeatNewPassword,
        kind: AppToastKind.error,
      );
      return false;
    }

    if (newPassword != confirmPassword) {
      context.showAppToast(
        AppStrings.passwordsDoNotMatchError,
        kind: AppToastKind.error,
      );
      return false;
    }

    if (newPassword == oldPassword) {
      context.showAppToast(
        AppStrings.newPasswordMustDifferFromOld,
        kind: AppToastKind.error,
      );
      return false;
    }

    return true;
  }

  Future<void> _saveProfile() async {
    if (_isLoading) return;

    final username = _usernameController.text.trim();
    if (username.isEmpty) {
      if (mounted) {
        context.showAppToast(
          AppStrings.usernameCannotBeEmpty,
          kind: AppToastKind.error,
        );
      }
      return;
    }
    if (_isUsernameAvailable == false) {
      if (mounted) {
        context.showAppToast(
          AppStrings.usernameTaken,
          kind: AppToastKind.error,
        );
      }
      return;
    }

    final email = _emailController.text.trim();
    if (email.isEmpty) {
      if (mounted) {
        context.showAppToast(
          AppStrings.emailRequired,
          kind: AppToastKind.error,
        );
      }
      return;
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      if (mounted) {
        context.showAppToast(
          AppStrings.emailInvalid,
          kind: AppToastKind.error,
        );
      }
      return;
    }

    // Проверяем, что осталась хотя бы одна роль
    final finalRoleCount = (_isMaster ? 1 : 0) + (_isPlayer ? 1 : 0);
    if (finalRoleCount < 1) {
      if (mounted) {
        context.showAppToast(
          AppStrings.cannotRemoveLastRole,
          kind: AppToastKind.error,
        );
      }
      return;
    }

    final oldPassword = _oldPasswordController.text.trim();
    final newPassword = _newPasswordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();
    final shouldChangePassword = oldPassword.isNotEmpty ||
        newPassword.isNotEmpty ||
        confirmPassword.isNotEmpty;

    if (shouldChangePassword && !_validatePasswordChange()) {
      return;
    }

    final ageStr = _ageController.text.trim();
    if (ageStr.isNotEmpty) {
      final parsed = int.tryParse(ageStr);
      if (parsed == null) {
        if (mounted) {
          context.showAppToast(
            AppStrings.ageMustBeInteger,
            kind: AppToastKind.error,
          );
        }
        return;
      }
      if (parsed < AppConstants.minUserAge || parsed > AppConstants.maxUserAge) {
        if (mounted) {
          context.showAppToast(
            AppStrings.ageRange,
            kind: AppToastKind.error,
          );
        }
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      final auth = context.read<AuthProvider>();

      // Получаем значения для обновления
      final realName = _realNameController.text.trim();
      final age = ageStr.isNotEmpty ? int.parse(ageStr) : null;

      // Обновляем профиль
      final success = await auth.updateProfile(
        username: username,
        email: email.toLowerCase(),
        realName: realName.isNotEmpty ? realName : null,
        age: age,
        experience: _selectedExperience,
      );

      if (!mounted) return;

      if (!success) {
        setState(() => _isLoading = false);
        final detail = auth.error?.trim();
        context.showAppToast(
          (detail != null && detail.isNotEmpty)
              ? detail
              : AppStrings.profileUpdateError,
          kind: AppToastKind.error,
        );
        return;
      }

      // Обновляем роли только после первичного входа на вкладку «Игровой стол»
      final rolesUnlocked =
          context.read<GameTabEntryNotifier>().entryCompletedForCurrentUser ==
              true;

      // Обновляем роли, если они изменились
      // ВАЖНО: сначала добавляем роли, затем удаляем, чтобы всегда была хотя бы одна роль
      final initialIsMaster = widget.currentRoles.contains(AppStrings.master);
      final initialIsPlayer = widget.currentRoles.contains(AppStrings.player);

      // Сначала добавляем роли (если нужно)
      if (rolesUnlocked &&
          initialIsMaster != _isMaster &&
          _isMaster) {
        final roleSuccess = await auth.updateRole(
          role: AppStrings.master,
          add: true,
        );
        if (!roleSuccess && mounted) {
          setState(() => _isLoading = false);
          final detail = auth.error?.trim();
          context.showAppToast(
            (detail != null && detail.isNotEmpty)
                ? detail
                : AppStrings.roleUpdateError,
            kind: AppToastKind.error,
          );
          return;
        }
      }

      if (rolesUnlocked &&
          initialIsPlayer != _isPlayer &&
          _isPlayer) {
        final roleSuccess = await auth.updateRole(
          role: AppStrings.player,
          add: true,
        );
        if (!roleSuccess && mounted) {
          setState(() => _isLoading = false);
          final detail = auth.error?.trim();
          context.showAppToast(
            (detail != null && detail.isNotEmpty)
                ? detail
                : AppStrings.roleUpdateError,
            kind: AppToastKind.error,
          );
          return;
        }
      }

      // Затем удаляем роли (если нужно)
      if (rolesUnlocked &&
          initialIsMaster != _isMaster &&
          !_isMaster) {
        final roleSuccess = await auth.updateRole(
          role: AppStrings.master,
          add: false,
        );
        if (!roleSuccess && mounted) {
          setState(() => _isLoading = false);
          final detail = auth.error?.trim();
          context.showAppToast(
            (detail != null && detail.isNotEmpty)
                ? detail
                : AppStrings.roleUpdateError,
            kind: AppToastKind.error,
          );
          return;
        }
      }

      if (rolesUnlocked &&
          initialIsPlayer != _isPlayer &&
          !_isPlayer) {
        final roleSuccess = await auth.updateRole(
          role: AppStrings.player,
          add: false,
        );
        if (!roleSuccess && mounted) {
          setState(() => _isLoading = false);
          final detail = auth.error?.trim();
          context.showAppToast(
            (detail != null && detail.isNotEmpty)
                ? detail
                : AppStrings.roleUpdateError,
            kind: AppToastKind.error,
          );
          return;
        }
      }

      // Если нужно изменить пароль
      if (shouldChangePassword) {
        final passwordSuccess = await auth.changePassword(
          oldPassword: oldPassword,
          newPassword: newPassword,
        );

        if (!mounted) return;

        if (!passwordSuccess) {
          setState(() => _isLoading = false);
          final detail = auth.error?.trim();
          context.showAppToast(
            (detail != null && detail.isNotEmpty)
                ? detail
                : AppStrings.passwordChangeError,
            kind: AppToastKind.error,
          );
          return;
        }
      }

      if (!mounted) return;

      AppMessenger.popRouteAndShow(
        context,
        message: shouldChangePassword
            ? AppStrings.profileAndPasswordUpdated
            : AppStrings.profileUpdated,
        kind: AppToastKind.success,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      context.showAppToast(
        '${AppStrings.errorPrefix} ${ErrorHandler.message(e)}',
        kind: AppToastKind.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      title: AppStrings.profileEditTitle,
      subtitle: AppStrings.profileEditSubtitle,
      icon: Icons.edit,
      isDark: widget.isDark,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
                    TextField(
                      controller: _usernameController,
                      enabled: !_isLoading,
                      decoration:
                          AppStyles.inputDecoration(widget.isDark).copyWith(
                        labelText: AppStrings.usernameLabel,
                        prefixIcon: const Icon(Icons.person_outline),
                        suffixIcon: _isCheckingUsername
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: Padding(
                                  padding: EdgeInsets.all(12),
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                              )
                            : (_isUsernameAvailable == null
                                ? null
                                : Icon(
                                    _isUsernameAvailable!
                                        ? Icons.check_circle
                                        : Icons.error,
                                    color: _isUsernameAvailable!
                                        ? Colors.green
                                        : Colors.red,
                                  )),
                      ),
                    ),
                    AppSpacing.gap24,
                    TextField(
                      controller: _emailController,
                      enabled: !_isLoading,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      decoration:
                          AppStyles.inputDecoration(widget.isDark).copyWith(
                        labelText: AppStrings.emailLabel,
                        prefixIcon: const Icon(Icons.email_outlined),
                      ),
                    ),
                    AppSpacing.gap24,
                    TextField(
                      controller: _realNameController,
                      enabled: !_isLoading,
                      decoration:
                          AppStyles.inputDecoration(widget.isDark).copyWith(
                        labelText: AppStrings.realName,
                        prefixIcon: const Icon(Icons.badge_outlined),
                      ),
                    ),
                    AppSpacing.gap24,
                    TextField(
                      controller: _ageController,
                      enabled: !_isLoading,
                      keyboardType: TextInputType.number,
                      decoration:
                          AppStyles.inputDecoration(widget.isDark).copyWith(
                        labelText: AppStrings.age,
                        prefixIcon: const Icon(Icons.cake_outlined),
                      ),
                    ),
                    AppSpacing.gap24,
                    DropdownButtonFormField<String>(
                      value: _selectedExperience,
                      isExpanded: true,
                      decoration:
                          AppStyles.inputDecoration(widget.isDark).copyWith(
                        labelText: AppStrings.experience,
                        prefixIcon: const Icon(Icons.star_outline),
                        hintText: AppStrings.selectOption,
                      ),
                      hint: Text(
                        AppStrings.selectOption,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppStyles.textSecondary(widget.isDark),
                            ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      items: _experiences
                          .map((e) => DropdownMenuItem<String>(
                                value: e,
                                child: Text(
                                  e,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ))
                          .toList(),
                      onChanged: _isLoading
                          ? null
                          : (v) => setState(() => _selectedExperience = v),
                    ),
                    AppSpacing.gap24,
                    PasswordChangeSection(
                      oldPasswordController: _oldPasswordController,
                      newPasswordController: _newPasswordController,
                      confirmPasswordController: _confirmPasswordController,
                      obscureOldPassword: _obscureOldPassword,
                      obscureNewPassword: _obscureNewPassword,
                      obscureConfirmPassword: _obscureConfirmPassword,
                      onToggleOldPassword: (value) =>
                          setState(() => _obscureOldPassword = value),
                      onToggleNewPassword: (value) =>
                          setState(() => _obscureNewPassword = value),
                      onToggleConfirmPassword: (value) =>
                          setState(() => _obscureConfirmPassword = value),
                      isLoading: _isLoading,
                      isDark: widget.isDark,
                    ),
                    AppSpacing.gap24,
                    Consumer<GameTabEntryNotifier>(
                      builder: (context, gameTabGate, _) {
                        if (gameTabGate.entryCompletedForCurrentUser != true) {
                          return RolesLockedUntilGameTabCard(
                            isDark: widget.isDark,
                          );
                        }
                        return RolesManagementSection(
                          isMaster: _isMaster,
                          isPlayer: _isPlayer,
                          canRemoveMaster: _canRemoveMaster,
                          canRemovePlayer: _canRemovePlayer,
                          onMasterChanged: (value) =>
                              setState(() => _isMaster = value),
                          onPlayerChanged: (value) =>
                              setState(() => _isPlayer = value),
                          isLoading: _isLoading,
                          isDark: widget.isDark,
                        );
                      },
                    ),
          if (_isLoading)
            Padding(
              padding: AppSpacing.padTop16,
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
      actions: [
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: AppStrings.cancel,
                onPressed: _isLoading ? null : () => Navigator.pop(context),
                type: AppButtonType.secondaryOutlined,
                size: AppButtonSize.compact,
              ),
            ),
            AppSpacing.w12,
            Expanded(
              child: AppButton(
                label: AppStrings.save,
                onPressed: _saveProfile,
                isLoading: _isLoading,
                size: AppButtonSize.compact,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
