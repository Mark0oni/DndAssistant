import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/error_handler.dart';
import '../../../core/widgets/fantasy_decorations.dart';
import 'profile_sections/password_change_section.dart';
import 'profile_sections/roles_management_section.dart';

/// Диалог редактирования профиля
class EditProfileDialog extends StatefulWidget {
  final bool isDark;
  final String currentUsername;
  final List<String> currentRoles;
  final String? currentRealName;
  final int? currentAge;
  final String? currentExperience;

  const EditProfileDialog({
    super.key,
    required this.isDark,
    required this.currentUsername,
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

  final _experiences = [
    AppStrings.beginner,
    AppStrings.intermediate,
    AppStrings.veteran,
    AppStrings.masterExperience,
  ];

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController(text: widget.currentUsername);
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
      // Если значения нет в списке, устанавливаем null (будет показано "Выберите опцию")
      _selectedExperience = null;
    }
  }

  bool get _canRemoveMaster => _isMaster && _isPlayer;
  bool get _canRemovePlayer => _isPlayer && _isMaster;

  @override
  void dispose() {
    _usernameController.dispose();
    _realNameController.dispose();
    _ageController.dispose();
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppStrings.enterOldPassword),
          backgroundColor: AppStyles.error,
        ),
      );
      return false;
    }

    if (newPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppStrings.enterNewPassword),
          backgroundColor: AppStyles.error,
        ),
      );
      return false;
    }

    if (newPassword.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppStrings.newPasswordMinLength),
          backgroundColor: AppStyles.error,
        ),
      );
      return false;
    }

    if (confirmPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppStrings.repeatNewPassword),
          backgroundColor: AppStyles.error,
        ),
      );
      return false;
    }

    if (newPassword != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppStrings.passwordsDoNotMatchError),
          backgroundColor: AppStyles.error,
        ),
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(AppStrings.usernameCannotBeEmpty),
            backgroundColor: AppStyles.error,
          ),
        );
      }
      return;
    }

    // Проверяем, что осталась хотя бы одна роль
    final finalRoleCount = (_isMaster ? 1 : 0) + (_isPlayer ? 1 : 0);
    if (finalRoleCount < 1) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Нельзя убрать последнюю роль. У вас должна быть хотя бы одна роль.'),
            backgroundColor: AppStyles.error,
            duration: Duration(seconds: 3),
          ),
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

    setState(() => _isLoading = true);

    try {
      final auth = context.read<AuthProvider>();

      // Получаем значения для обновления
      final realName = _realNameController.text.trim();
      final ageStr = _ageController.text.trim();
      final age = ageStr.isNotEmpty ? int.tryParse(ageStr) : null;

      // Обновляем профиль
      final success = await auth.updateProfile(
        username: username,
        realName: realName.isNotEmpty ? realName : null,
        age: age,
        experience: _selectedExperience,
      );

      if (!mounted) return;

      if (!success) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppStrings.profileUpdateError),
            backgroundColor: AppStyles.error,
          ),
        );
        return;
      }

      // Обновляем роли, если они изменились
      // ВАЖНО: сначала добавляем роли, затем удаляем, чтобы всегда была хотя бы одна роль
      final initialIsMaster = widget.currentRoles.contains(AppStrings.master);
      final initialIsPlayer = widget.currentRoles.contains(AppStrings.player);

      // Сначала добавляем роли (если нужно)
      if (initialIsMaster != _isMaster && _isMaster) {
        final roleSuccess = await auth.updateRole(
          role: AppStrings.master,
          add: true,
        );
        if (!roleSuccess && mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Ошибка при обновлении роли'),
              backgroundColor: AppStyles.error,
            ),
          );
          return;
        }
      }

      if (initialIsPlayer != _isPlayer && _isPlayer) {
        final roleSuccess = await auth.updateRole(
          role: AppStrings.player,
          add: true,
        );
        if (!roleSuccess && mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Ошибка при обновлении роли'),
              backgroundColor: AppStyles.error,
            ),
          );
          return;
        }
      }

      // Затем удаляем роли (если нужно)
      if (initialIsMaster != _isMaster && !_isMaster) {
        final roleSuccess = await auth.updateRole(
          role: AppStrings.master,
          add: false,
        );
        if (!roleSuccess && mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Ошибка при обновлении роли'),
              backgroundColor: AppStyles.error,
            ),
          );
          return;
        }
      }

      if (initialIsPlayer != _isPlayer && !_isPlayer) {
        final roleSuccess = await auth.updateRole(
          role: AppStrings.player,
          add: false,
        );
        if (!roleSuccess && mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Ошибка при обновлении роли'),
              backgroundColor: AppStyles.error,
            ),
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
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(AppStrings.passwordChangeError),
              backgroundColor: AppStyles.error,
            ),
          );
          return;
        }
      }

      if (!mounted) return;

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(shouldChangePassword
              ? AppStrings.profileAndPasswordUpdated
              : AppStrings.profileUpdated),
          backgroundColor: AppStyles.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppStrings.errorPrefix} ${ErrorHandler.message(e)}'),
          backgroundColor: AppStyles.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
          maxWidth: 400,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppStyles.card(widget.isDark),
              AppStyles.card(widget.isDark).withOpacity(0.98),
            ],
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(widget.isDark ? 0.5 : 0.2),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DialogHeader(
              icon: Icons.edit,
              title: AppStrings.profileEditTitle,
              subtitle: AppStrings.profileEditSubtitle,
              isDark: widget.isDark,
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _usernameController,
                      enabled: !_isLoading,
                      decoration:
                          AppStyles.inputDecoration(widget.isDark).copyWith(
                        labelText: AppStrings.usernameLabel,
                        prefixIcon: const Icon(Icons.person_outline),
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _realNameController,
                      enabled: !_isLoading,
                      decoration:
                          AppStyles.inputDecoration(widget.isDark).copyWith(
                        labelText: AppStrings.realName,
                        prefixIcon: const Icon(Icons.badge_outlined),
                      ),
                    ),
                    const SizedBox(height: 24),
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
                    const SizedBox(height: 24),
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
                        style: TextStyle(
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
                    const SizedBox(height: 24),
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
                    const SizedBox(height: 24),
                    RolesManagementSection(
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
                    ),
                    if (_isLoading)
                      const Padding(
                        padding: EdgeInsets.only(top: 16),
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed:
                          _isLoading ? null : () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppStyles.text(widget.isDark),
                        side: BorderSide(
                          color: AppStyles.primary.withOpacity(0.5),
                          width: 2,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: AppStyles.borderRadiusRoundValue,
                        ),
                      ),
                      child: Text(
                        AppStrings.cancel,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppStyles.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: AppStyles.borderRadiusRoundValue,
                        ),
                        elevation: 4,
                        shadowColor: AppStyles.primary.withOpacity(0.4),
                      ),
                      child: const Text(
                        AppStrings.save,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
