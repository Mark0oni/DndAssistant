import 'package:flutter/material.dart';

import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_styles.dart';

class SettingsRow extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;

  const SettingsRow({
    super.key,
    required this.isDark,
    required this.icon,
    required this.iconColor,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final hasSubtitle = subtitle != null && subtitle!.trim().isNotEmpty;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: AppStyles.paddingSmall,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(isDark ? 0.18 : 0.12),
            borderRadius: AppRadii.mediumRadius,
            border: Border.all(
              color: iconColor.withOpacity(0.3),
              width: 1.5,
            ),
          ),
          child: Icon(
            icon,
            color: iconColor,
            size: 24,
          ),
        ),
        AppSpacing.w16,
        Expanded(
          child: hasSubtitle
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: AppStyles.body(isDark).copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    AppSpacing.gap4,
                    Text(
                      subtitle!,
                      style: AppStyles.bodySecondary(isDark)
                          .copyWith(fontSize: 13),
                    ),
                  ],
                )
              : Text(
                  title,
                  style: AppStyles.body(isDark).copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
        Icon(
          Icons.chevron_right,
          color: AppStyles.textSecondary(isDark).withOpacity(0.7),
        ),
      ],
    );
  }
}
