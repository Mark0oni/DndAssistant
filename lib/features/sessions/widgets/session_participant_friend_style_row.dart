import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../profile/widgets/avatar_widget.dart';

/// Общая строка «аватар + текст + бейдж + иконка справа» в стиле FriendTile для лобби и диалогов
class SessionParticipantFriendStyleRow extends StatelessWidget {
  final bool isDark;
  final String? avatarUrl;
  final String username;
  final String titleText;
  final List<Widget> belowTitle;
  final String badgeLabel;
  final Color badgeColor;
  final IconData endIcon;
  final Color endIconColor;
  final double endIconSize;

  /// Плейсхолдер аватара (например иконка класса), если нет [avatarUrl]
  final IconData? avatarPlaceholderIcon;

  const SessionParticipantFriendStyleRow({
    super.key,
    required this.isDark,
    this.avatarUrl,
    required this.username,
    required this.titleText,
    this.belowTitle = const [],
    required this.badgeLabel,
    required this.badgeColor,
    this.endIcon = Icons.chevron_right,
    required this.endIconColor,
    this.endIconSize = 20,
    this.avatarPlaceholderIcon,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        AvatarWidget(
          avatarUrl: avatarUrl,
          username: username,
          radius: 20,
          isMaster: false,
          isDark: isDark,
          placeholderIcon: avatarPlaceholderIcon,
        ),
        AppSpacing.w12,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                titleText,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppStyles.text(isDark),
                ),
              ),
              ...belowTitle,
            ],
          ),
        ),
        Container(
          padding: AppSpacing.pillBadgeTight,
          decoration: BoxDecoration(
            color: badgeColor.withOpacity(isDark ? 0.18 : 0.12),
            borderRadius: AppStyles.borderRadiusPillValue,
            border: Border.all(
              color: badgeColor.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Text(
            badgeLabel,
            style: textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: badgeColor,
            ),
          ),
        ),
        AppSpacing.w8,
        Icon(
          endIcon,
          color: endIconColor,
          size: endIconSize,
        ),
      ],
    );
  }
}
