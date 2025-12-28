import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/friend_provider.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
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
      message:
          'Вы уверены, что хотите удалить этого пользователя из списка друзей?',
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
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Неверный ID друга: ${widget.friendId}'),
              backgroundColor: AppStyles.error,
            ),
          );
        }
        return;
      }

      final friendProvider = context.read<FriendProvider>();
      final success = await friendProvider.removeFriend(friendIdInt);

      if (!mounted) return;

      if (success) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(AppStrings.userRemovedFromFriends),
            backgroundColor: AppStyles.success,
          ),
        );
      } else {
        final errorMessage =
            friendProvider.error ?? 'Ошибка при удалении друга';
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: AppStyles.error,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка: ${e.toString()}'),
            backgroundColor: AppStyles.error,
            duration: const Duration(seconds: 4),
          ),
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
      child: OutlinedButton.icon(
        onPressed: _isLoading ? null : _handleRemoveFriend,
        icon: _isLoading
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.delete_outline, size: 20),
        label: Text(_isLoading ? AppStrings.deleting : AppStrings.delete),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppStyles.error,
          side: BorderSide(
            color: AppStyles.error.withOpacity(0.5),
            width: 2,
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: AppStyles.borderRadiusRoundValue,
          ),
        ),
      ),
    );
  }
}
