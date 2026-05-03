import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/error_handler.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../../../providers/auth_provider.dart';
import '../../../../providers/game_tab_entry_notifier.dart';
import '../../../profile/widgets/profile_sections/roles_management_section.dart';

class ManageRolesDialog extends StatefulWidget {
  final bool isDark;

  const ManageRolesDialog({super.key, required this.isDark});

  @override
  State<ManageRolesDialog> createState() => ManageRolesDialogState();
}

class ManageRolesDialogState extends State<ManageRolesDialog> {
  bool _isLoading = false;
  late bool _isMaster;
  late bool _isPlayer;

  bool get _canRemoveMaster => _isMaster && _isPlayer;
  bool get _canRemovePlayer => _isPlayer && _isMaster;

  @override
  void initState() {
    super.initState();
    final roles = context.read<AuthProvider>().user?.roles ?? const <String>[];
    _isMaster = roles.contains(AppStrings.master);
    _isPlayer = roles.contains(AppStrings.player);
    if (!_isMaster && !_isPlayer) {
      _isPlayer = true;
    }
  }

  Future<void> _save() async {
    if (_isLoading) return;
    final finalRoleCount = (_isMaster ? 1 : 0) + (_isPlayer ? 1 : 0);
    if (finalRoleCount < 1) {
      context.showAppToast(
        AppStrings.cannotRemoveLastRole,
        kind: AppToastKind.error,
      );
      return;
    }

    setState(() => _isLoading = true);
    final auth = context.read<AuthProvider>();
    final currentRoles = auth.user?.roles ?? const <String>[];
    final initialIsMaster = currentRoles.contains(AppStrings.master);
    final initialIsPlayer = currentRoles.contains(AppStrings.player);

    Future<bool> applyRoleUpdate(
      Future<bool> Function() update,
    ) async {
      final ok = await update();
      if (ok || !mounted) return ok;
      setState(() => _isLoading = false);
      final detail = auth.error?.trim();
      context.showAppToast(
        (detail != null && detail.isNotEmpty)
            ? detail
            : AppStrings.roleUpdateError,
        kind: AppToastKind.error,
      );
      return false;
    }

    if (initialIsMaster != _isMaster && _isMaster) {
      if (!await applyRoleUpdate(
            () => auth.updateRole(role: AppStrings.master, add: true),
          )) {
        return;
      }
    }
    if (initialIsPlayer != _isPlayer && _isPlayer) {
      if (!await applyRoleUpdate(
            () => auth.updateRole(role: AppStrings.player, add: true),
          )) {
        return;
      }
    }
    if (initialIsMaster != _isMaster && !_isMaster) {
      if (!await applyRoleUpdate(
            () => auth.updateRole(role: AppStrings.master, add: false),
          )) {
        return;
      }
    }
    if (initialIsPlayer != _isPlayer && !_isPlayer) {
      if (!await applyRoleUpdate(
            () => auth.updateRole(role: AppStrings.player, add: false),
          )) {
        return;
      }
    }

    if (!mounted) return;
    try {
      AppMessenger.popRouteAndShow(
        context,
        message: AppStrings.profileUpdated,
        kind: AppToastKind.success,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      context.showAppToast(
        ErrorHandler.message(e),
        kind: AppToastKind.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final gate = context.watch<GameTabEntryNotifier>();
    if (gate.entryCompletedForCurrentUser != true) {
      return AppDialog(
        title: AppStrings.profileSettingsRolesTitle,
        subtitle: AppStrings.profileSettingsRolesSubtitle,
        icon: Icons.lock_outline,
        isDark: widget.isDark,
        content: RolesLockedUntilGameTabCard(isDark: widget.isDark),
        actions: [
          AppButton(
            label: AppStrings.ok,
            onPressed: () => Navigator.pop(context),
            type: AppButtonType.secondaryOutlined,
            size: AppButtonSize.compact,
            isFullWidth: true,
          ),
        ],
      );
    }

    return AppDialog(
      title: AppStrings.profileSettingsRolesTitle,
      subtitle: AppStrings.profileSettingsRolesSubtitle,
      icon: Icons.swap_horiz,
      isDark: widget.isDark,
      content: RolesManagementSection(
        isMaster: _isMaster,
        isPlayer: _isPlayer,
        canRemoveMaster: _canRemoveMaster,
        canRemovePlayer: _canRemovePlayer,
        onMasterChanged: (v) => setState(() => _isMaster = v),
        onPlayerChanged: (v) => setState(() => _isPlayer = v),
        isLoading: _isLoading,
        isDark: widget.isDark,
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
