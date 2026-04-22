import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/friend_provider.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/utils/error_handler.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_dialog.dart';

/// Кнопка удаления друга
class RemoveFriendButton extends StatefulWidget {
  final String friendId;
  final bool isDark;

  const RemoveFriendButton({
    super.key,
    required this.friendId,
    required this.isDark,
  });

  @override
  State<RemoveFriendButton> createState() => _RemoveFriendButtonState();
}

class _RemoveFriendButtonState extends State<RemoveFriendButton> {
  bool _isLoading = false;

  Future<void> _handleRemoveFriend() async {
    final confirm = await AppConfirmDialog.show(
      context,
      title: AppStrings.deleteFromFriendsQuestion,
      confirmText: AppStrings.delete,
      cancelText: AppStrings.cancel,
      isDark: widget.isDark,
    );

    if (confirm != true || !mounted) return;

    setState(() => _isLoading = true);

    try {
      int? friendIdInt = int.tryParse(widget.friendId);

      if (friendIdInt == null && widget.friendId.contains('_')) {
        final parts = widget.friendId.split('_');
        if (parts.length >= 2) {
          friendIdInt = int.tryParse(parts.last);
        }
      }

      if (friendIdInt == null) {
        if (mounted) {
          context.showAppToast(
            '${AppStrings.invalidFriendId}: ${widget.friendId}',
            kind: AppToastKind.error,
          );
        }
        return;
      }

      final friendProvider = context.read<FriendProvider>();
      final success = await friendProvider.removeFriend(friendIdInt);

      if (!mounted) return;

      if (success) {
        AppMessenger.popRouteAndShow(
          context,
          message: AppStrings.userRemovedFromFriends,
          kind: AppToastKind.success,
        );
      } else {
        final errorMessage =
            friendProvider.error ?? AppStrings.friendRemoveFailed;
        if (mounted) {
          context.showAppToast(
            errorMessage,
            kind: AppToastKind.error,
            duration: const Duration(seconds: 4),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        context.showAppToast(
          ErrorHandler.message(e),
          kind: AppToastKind.error,
          duration: const Duration(seconds: 4),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: AppButton(
        label: _isLoading ? AppStrings.deleting : AppStrings.delete,
        icon: Icons.delete_outline,
        onPressed: _handleRemoveFriend,
        isLoading: _isLoading,
        type: AppButtonType.destructiveOutlined,
        isFullWidth: true,
      ),
    );
  }
}
