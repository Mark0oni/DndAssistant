import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';

class UserProfileDetails extends StatelessWidget {
  final bool isDark;
  final String? realName;
  final int? age;
  final DateTime? createdAt;

  const UserProfileDetails({
    super.key,
    required this.isDark,
    required this.realName,
    required this.age,
    required this.createdAt,
  });

  bool get hasAny =>
      (realName != null && realName!.isNotEmpty) ||
      age != null ||
      createdAt != null;

  String _formatDate(DateTime date) => DateFormat('dd.MM.yyyy').format(date);

  @override
  Widget build(BuildContext context) {
    if (!hasAny) return const SizedBox.shrink();

    return Container(
      padding: AppSpacing.medium,
      decoration: BoxDecoration(
        color: AppStyles.textSecondary(isDark).withOpacity(isDark ? 0.08 : 0.06),
        borderRadius: AppRadii.mediumRadius,
        border: Border.all(
          color: AppStyles.textSecondary(isDark).withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (realName != null && realName!.isNotEmpty) ...[
            _InfoRow(
              icon: Icons.badge_outlined,
              label: AppStrings.realName,
              value: realName!,
              isDark: isDark,
            ),
            if (age != null || createdAt != null) AppSpacing.gap12,
          ],
          if (age != null) ...[
            _InfoRow(
              icon: Icons.cake_outlined,
              label: AppStrings.age,
              value: '$age',
              isDark: isDark,
            ),
            if (createdAt != null) AppSpacing.gap12,
          ],
          if (createdAt != null)
            _InfoRow(
              icon: Icons.calendar_today_outlined,
              label: AppStrings.registrationDate,
              value: _formatDate(createdAt!),
              isDark: isDark,
            ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isDark;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final iconColor = AppStyles.textSecondary(isDark);
    final iconBgColor = isDark
        ? Colors.grey.shade800.withOpacity(0.5)
        : Colors.grey.shade200.withOpacity(0.5);
    final borderColor = isDark
        ? Colors.grey.shade700.withOpacity(0.5)
        : Colors.grey.shade300.withOpacity(0.5);

    return Row(
      children: [
        Container(
          padding: AppSpacing.tiny,
          decoration: BoxDecoration(
            color: iconBgColor,
            borderRadius: AppRadii.smallRadius,
            border: Border.all(color: borderColor, width: 1),
          ),
          child: Icon(icon, size: 18, color: iconColor),
        ),
        AppSpacing.w12,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: textTheme.bodySmall?.copyWith(
                  color: AppStyles.textSecondary(isDark),
                  fontWeight: FontWeight.w600,
                ),
              ),
              AppSpacing.gap2,
              Text(
                value,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppStyles.text(isDark),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

