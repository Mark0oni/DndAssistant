import 'package:flutter/material.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/constants/app_strings.dart';

/// Секция управления ролями
class RolesManagementSection extends StatelessWidget {
  final bool isMaster;
  final bool isPlayer;
  final bool canRemoveMaster;
  final bool canRemovePlayer;
  final ValueChanged<bool> onMasterChanged;
  final ValueChanged<bool> onPlayerChanged;
  final bool isLoading;
  final bool isDark;

  const RolesManagementSection({
    super.key,
    required this.isMaster,
    required this.isPlayer,
    required this.canRemoveMaster,
    required this.canRemovePlayer,
    required this.onMasterChanged,
    required this.onPlayerChanged,
    required this.isLoading,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: AppSpacing.medium,
      decoration: BoxDecoration(
        color: AppStyles.primaryAccent(isDark).withOpacity(isDark ? 0.1 : 0.05),
        borderRadius: AppRadii.largeRadius,
        border: Border.all(
          color: AppStyles.primaryAccent(isDark).withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.swap_horiz,
                size: 18,
                color: AppStyles.primaryAccent(isDark),
              ),
              AppSpacing.w8,
              Text(
                AppStrings.profileSettingsRolesTitle,
                style: textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppStyles.primaryAccent(isDark),
                ),
              ),
            ],
          ),
          AppSpacing.gap16,
          _buildRoleCheckbox(
            context: context,
            value: isMaster,
            title: AppStrings.master,
            isEnabled: !isLoading && (isMaster ? canRemoveMaster : true),
            onChanged: onMasterChanged,
            isDark: isDark,
          ),
          AppSpacing.gap12,
          _buildRoleCheckbox(
            context: context,
            value: isPlayer,
            title: AppStrings.player,
            isEnabled: !isLoading && (isPlayer ? canRemovePlayer : true),
            onChanged: onPlayerChanged,
            isDark: isDark,
          ),
          AppSpacing.gap16,
          Row(
            children: [
              Icon(
                Icons.info_outline,
                size: 16,
                color: AppStyles.textSecondary(isDark),
              ),
              AppSpacing.w8,
              Expanded(
                child: Text(
                  AppStrings.rolesSelectAtLeastOne,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppStyles.textSecondary(isDark),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRoleCheckbox({
    required BuildContext context,
    required bool value,
    required String title,
    required bool isEnabled,
    required Function(bool) onChanged,
    required bool isDark,
  }) {
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: isEnabled ? () => onChanged(!value) : null,
      borderRadius: AppRadii.smallRadius,
      child: Padding(
        padding: AppSpacing.roleRowTapPadding,
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                borderRadius: AppRadii.smallRadius,
                border: Border.all(
                  color: value
                      ? AppStyles.primaryAccent(isDark)
                      : AppStyles.overlayColor(isDark, 0.3),
                  width: 2,
                ),
                color: value ? AppStyles.primaryAccent(isDark) : AppStyles.transparent,
              ),
              child: value
                  ? const Icon(
                      Icons.check,
                      color: AppStyles.white,
                      size: 16,
                    )
                  : null,
            ),
            AppSpacing.w12,
            Expanded(
              child: Text(
                title,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isEnabled
                      ? AppStyles.text(isDark)
                      : AppStyles.textSecondary(isDark),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Замена секции ролей до первого выбора на вкладке «Игровой стол»
class RolesLockedUntilGameTabCard extends StatelessWidget {
  final bool isDark;

  const RolesLockedUntilGameTabCard({
    super.key,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: AppSpacing.medium,
      decoration: BoxDecoration(
        color: AppStyles.textSecondary(isDark).withOpacity(
          isDark ? 0.12 : 0.08,
        ),
        borderRadius: AppRadii.largeRadius,
        border: Border.all(
          color: AppStyles.textSecondary(isDark).withOpacity(0.32),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.lock_outline,
            size: 18,
            color: AppStyles.textSecondary(isDark),
          ),
          AppSpacing.w8,
          Expanded(
            child: Text(
              AppStrings.rolesLockedUntilGameTableDetail,
              style: textTheme.bodySmall?.copyWith(
                color: AppStyles.textSecondary(isDark),
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

