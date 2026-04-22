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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final unread = context.watch<NotificationsProvider>().unreadCount;
    final label = unread > 99 ? '99+' : '$unread';

    return IconButton(
      onPressed: onPressed,
      tooltip: AppStrings.notificationsBellTooltip,
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          const Icon(Icons.notifications_none, color: Colors.white),
          if (unread > 0)
            Positioned(
              right: -6,
              top: -4,
              child: Container(
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: AppStyles.primaryAccent(isDark),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color:
                        isDark ? Colors.black.withOpacity(0.6) : Colors.white,
                    width: 2,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    height: 1,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
