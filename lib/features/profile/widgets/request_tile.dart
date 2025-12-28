import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/friend_provider.dart';
import '../../../domain/models/friend/friend_model.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/fantasy_decorations.dart';
import 'avatar_widget.dart';

/// Виджет элемента заявки в друзья
class RequestTile extends StatelessWidget {
  final Friend request;
  final bool isDark;
  final bool isIncoming;

  const RequestTile({
    super.key,
    required this.request,
    required this.isDark,
    required this.isIncoming,
  });

  String _getStatusText(String? status) {
    switch (status) {
      case FriendRequestStatus.pending:
        return AppStrings.pending;
      case FriendRequestStatus.accepted:
        return AppStrings.accepted;
      case FriendRequestStatus.declined:
        return AppStrings.declined;
      default:
        return AppStrings.unknown;
    }
  }

  Color _getStatusColor(String? status) {
    switch (status) {
      case FriendRequestStatus.pending:
        return AppStyles.warning;
      case FriendRequestStatus.accepted:
        return AppStyles.success;
      case FriendRequestStatus.declined:
        return AppStyles.error;
      default:
        return AppStyles.steel;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusText = _getStatusText(request.status);
    final statusColor = _getStatusColor(request.status);
    final canInteractIncoming =
        request.status == FriendRequestStatus.pending && isIncoming;
    final canCancelOutgoing =
        request.status == FriendRequestStatus.pending && !isIncoming;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              (isDark ? Colors.white : Colors.black).withOpacity(0.12),
              (isDark ? Colors.white : Colors.black).withOpacity(0.06),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: (isDark ? Colors.white : Colors.black).withOpacity(0.18),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: (isDark ? Colors.black : Colors.white).withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          children: [
            AvatarWidget(
              avatarUrl: request.avatarUrl,
              username: request.username,
              radius: 20,
              isMaster: request.role == AppStrings.master,
              isDark: isDark,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    request.username,
                    style: AppStyles.body(isDark).copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          statusColor.withOpacity(isDark ? 0.3 : 0.2),
                          statusColor.withOpacity(isDark ? 0.2 : 0.12),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: statusColor.withOpacity(0.4),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: statusColor.withOpacity(0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      statusText,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: statusColor,
                        shadows: [
                          Shadow(
                            color: statusColor.withOpacity(0.3),
                            blurRadius: 2,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (canInteractIncoming) ...[
              const SizedBox(width: 8),
              FantasyIconButton(
                icon: Icons.check,
                onPressed: () async {
                  final provider = context.read<FriendProvider>();
                  await provider.acceptRequest(request.id);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text(AppStrings.friendRequestAccepted)),
                    );
                  }
                },
                tooltip: AppStrings.accept,
                isDark: isDark,
                color: AppStyles.success,
              ),
              const SizedBox(width: 8),
              FantasyIconButton(
                icon: Icons.close,
                onPressed: () async {
                  final provider = context.read<FriendProvider>();
                  await provider.declineRequest(request.id);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text(AppStrings.friendRequestRejected)),
                    );
                  }
                },
                tooltip: AppStrings.decline,
                isDark: isDark,
                color: AppStyles.error,
              ),
            ],
            if (canCancelOutgoing) ...[
              const SizedBox(width: 8),
              FantasyIconButton(
                icon: Icons.cancel_outlined,
                onPressed: () async {
                  final provider = context.read<FriendProvider>();
                  await provider.cancelRequest(request.id);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text(AppStrings.friendRequestCancelled)),
                    );
                  }
                },
                tooltip: AppStrings.cancel,
                isDark: isDark,
                color: AppStyles.warning,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
