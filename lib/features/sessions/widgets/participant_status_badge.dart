import 'package:flutter/material.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/app_meta_pill.dart';

class ParticipantStatusBadge extends StatelessWidget {
  final bool isReady;
  final bool isOnline;
  final bool isDark;

  const ParticipantStatusBadge({
    super.key,
    required this.isReady,
    required this.isOnline,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final presenceColor =
        isOnline ? AppStyles.success(isDark) : AppStyles.textSecondary(isDark);
    final readyColor =
        isReady ? AppStyles.success(isDark) : AppStyles.warning(isDark);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        AppMetaPill(
          isDark: isDark,
          color: presenceColor,
          text: isOnline ? AppStrings.online : AppStrings.offline,
          style: AppMetaPillStyle.capsule,
          leadingIcon: Icons.circle,
          leadingIconSize: 8,
        ),
        AppMetaPill(
          isDark: isDark,
          color: readyColor,
          text: isReady ? AppStrings.ready : AppStrings.notReady,
          style: AppMetaPillStyle.capsule,
        ),
      ],
    );
  }
}
