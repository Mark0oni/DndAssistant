import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/utils/error_handler.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../../../providers/auth_provider.dart';

class EditProfileInfoDialog extends StatefulWidget {
  final bool isDark;

  const EditProfileInfoDialog({super.key, required this.isDark});

  @override
  State<EditProfileInfoDialog> createState() => EditProfileInfoDialogState();
}

class EditProfileInfoDialogState extends State<EditProfileInfoDialog> {
  late final TextEditingController _usernameController;
  late final TextEditingController _emailController;
  late final TextEditingController _realNameController;
  late final TextEditingController _ageController;
  String? _selectedExperience;
  bool _isLoading = false;

  final _experiences = const [
    AppStrings.beginner,
    AppStrings.amateur,
    AppStrings.experienced,
  ];

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _usernameController = TextEditingController(text: user?.username ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _realNameController = TextEditingController(text: user?.realName ?? '');
    _ageController = TextEditingController(
      text: user?.age != null ? user!.age.toString() : '',
    );
    final exp = user?.experience;
    _selectedExperience =
        (exp != null && _experiences.contains(exp)) ? exp : null;
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _realNameController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isLoading) return;
    final username = _usernameController.text.trim();
    if (username.isEmpty) {
      context.showAppToast(
        AppStrings.usernameCannotBeEmpty,
        kind: AppToastKind.error,
      );
      return;
    }

    final email = _emailController.text.trim();
    if (email.isEmpty) {
      context.showAppToast(
        AppStrings.emailRequired,
        kind: AppToastKind.error,
      );
      return;
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      context.showAppToast(
        AppStrings.emailInvalid,
        kind: AppToastKind.error,
      );
      return;
    }

    final ageStr = _ageController.text.trim();
    if (ageStr.isNotEmpty) {
      final parsed = int.tryParse(ageStr);
      if (parsed == null) {
        context.showAppToast(
          AppStrings.ageMustBeInteger,
          kind: AppToastKind.error,
        );
        return;
      }
      if (parsed < AppConstants.minUserAge ||
          parsed > AppConstants.maxUserAge) {
        context.showAppToast(
          AppStrings.ageRange,
          kind: AppToastKind.error,
        );
        return;
      }
    }

    setState(() => _isLoading = true);
    try {
      final realName = _realNameController.text.trim();
      final age = ageStr.isNotEmpty ? int.parse(ageStr) : null;

      final auth = context.read<AuthProvider>();
      final ok = await auth.updateProfile(
        username: username,
        email: email.toLowerCase(),
        realName: realName.isNotEmpty ? realName : null,
        age: age,
        experience: _selectedExperience,
      );

      if (!mounted) return;

      if (!ok) {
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

      AppMessenger.popRouteAndShow(
        context,
        message: AppStrings.profileUpdated,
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
      title: AppStrings.profileSettingsInfoTitle,
      subtitle: AppStrings.profileSettingsInfoSubtitle,
      icon: Icons.badge_outlined,
      isDark: widget.isDark,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _usernameController,
            enabled: !_isLoading,
            decoration: AppStyles.inputDecoration(widget.isDark).copyWith(
              labelText: AppStrings.usernameLabel,
              prefixIcon: const Icon(Icons.person_outline),
            ),
          ),
          AppSpacing.gap24,
          TextField(
            controller: _emailController,
            enabled: !_isLoading,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            decoration: AppStyles.inputDecoration(widget.isDark).copyWith(
              labelText: AppStrings.emailLabel,
              prefixIcon: const Icon(Icons.email_outlined),
            ),
          ),
          AppSpacing.gap24,
          TextField(
            controller: _realNameController,
            enabled: !_isLoading,
            decoration: AppStyles.inputDecoration(widget.isDark).copyWith(
              labelText: AppStrings.realName,
              prefixIcon: const Icon(Icons.badge_outlined),
            ),
          ),
          AppSpacing.gap24,
          TextField(
            controller: _ageController,
            enabled: !_isLoading,
            keyboardType: TextInputType.number,
            decoration: AppStyles.inputDecoration(widget.isDark).copyWith(
              labelText: AppStrings.age,
              prefixIcon: const Icon(Icons.cake_outlined),
            ),
          ),
          AppSpacing.gap24,
          DropdownButtonFormField<String>(
            value: _selectedExperience,
            isExpanded: true,
            decoration: AppStyles.inputDecoration(widget.isDark).copyWith(
              labelText: AppStrings.experience,
              prefixIcon: const Icon(Icons.star_outline),
              hintText: AppStrings.selectOption,
            ),
            hint: Text(
              AppStrings.selectOption,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppStyles.textSecondary(widget.isDark),
                  ),
              overflow: TextOverflow.ellipsis,
            ),
            items: _experiences
                .map((e) => DropdownMenuItem<String>(
                      value: e,
                      child: Text(e, overflow: TextOverflow.ellipsis),
                    ))
                .toList(),
            onChanged: _isLoading
                ? null
                : (v) => setState(() => _selectedExperience = v),
          ),
          if (_isLoading)
            Padding(
              padding: AppSpacing.padTop16,
              child: const Center(child: CircularProgressIndicator()),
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
                onPressed: _save,
                isLoading: _isLoading,
                type: AppButtonType.positive,
                size: AppButtonSize.compact,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
