import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_strings.dart';
import '../theme/app_styles.dart';
import '../../providers/notifications_provider.dart';

class NotificationsBellButton extends StatelessWidget {
  final VoidCallback onPressed;

  const NotificationsBellButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final unread = context.watch<NotificationsProvider>().unreadCount;
    final hasUnread = unread > 0;

    return SizedBox(
      width: 40,
      height: 40,
      child: IconButton(
        onPressed: onPressed,
        tooltip: AppStrings.notificationsBellTooltip,
        icon: Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(
              hasUnread
                  ? Icons.notifications_active_rounded
                  : Icons.notifications_none_rounded,
              color: AppStyles.white,
              size: 21,
            ),
            if (hasUnread)
              Positioned(
                right: -2,
                top: -1,
                child: Container(
                  width: 11,
                  height: 11,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppStyles.white,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 3,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(2.2),
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      color: Color(0xFFE24545),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
