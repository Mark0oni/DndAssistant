import 'package:flutter/material.dart';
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
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppStyles.primary.withOpacity(isDark ? 0.1 : 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppStyles.primary.withOpacity(0.2),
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
                color: AppStyles.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'Управление ролями',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppStyles.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildRoleCheckbox(
            value: isMaster,
            title: AppStrings.master,
            isEnabled: !isLoading && (isMaster ? canRemoveMaster : true),
            onChanged: onMasterChanged,
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          _buildRoleCheckbox(
            value: isPlayer,
            title: AppStrings.player,
            isEnabled: !isLoading && (isPlayer ? canRemovePlayer : true),
            onChanged: onPlayerChanged,
            isDark: isDark,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(
                Icons.info_outline,
                size: 16,
                color: AppStyles.textSecondary(isDark),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Должна быть выбрана хотя бы одна роль',
                  style: TextStyle(
                    fontSize: 12,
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
    required bool value,
    required String title,
    required bool isEnabled,
    required Function(bool) onChanged,
    required bool isDark,
  }) {
    return InkWell(
      onTap: isEnabled ? () => onChanged(!value) : null,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: value
                      ? AppStyles.primary
                      : AppStyles.overlayColor(isDark, 0.3),
                  width: 2,
                ),
                color: value ? AppStyles.primary : AppStyles.transparent,
              ),
              child: value
                  ? const Icon(
                      Icons.check,
                      color: AppStyles.white,
                      size: 16,
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 16,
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

