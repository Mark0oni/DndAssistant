import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/friend_provider.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/utils/error_handler.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_dialog.dart';
/// Диалог добавления друга
class AddFriendDialog extends StatefulWidget {
  final bool isDark;

  const AddFriendDialog({
    super.key,
    required this.isDark,
  });

  @override
  State<AddFriendDialog> createState() => _AddFriendDialogState();
}

class _AddFriendDialogState extends State<AddFriendDialog> {
  final _usernameController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _sendRequest() async {
    if (_isLoading) return;

    final username = _usernameController.text.trim();
    if (username.isEmpty) {
      if (mounted) {
        context.showAppToast(
          AppStrings.enterFriendLogin,
          kind: AppToastKind.error,
        );
      }
      return;
    }

    setState(() => _isLoading = true);

    try {
      final friendProvider = context.read<FriendProvider>();
      final success = await friendProvider.sendRequest(username);

      if (!mounted) return;

      if (success) {
        AppMessenger.popRouteAndShow(
          context,
          message: AppStrings.requestSent,
          kind: AppToastKind.success,
        );
      } else {
        setState(() => _isLoading = false);
        context.showAppToast(
          friendProvider.error ?? AppStrings.friendRequestSendFailed,
          kind: AppToastKind.error,
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      context.showAppToast(
        ErrorHandler.message(e),
        kind: AppToastKind.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      title: AppStrings.addFriendTitle,
      subtitle: AppStrings.addFriendSubtitle,
      icon: Icons.person_add,
      isDark: widget.isDark,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _usernameController,
            enabled: !_isLoading,
            decoration: AppStyles.inputDecoration(widget.isDark).copyWith(
              labelText: AppStrings.friendLogin,
              hintText: AppStrings.friendLoginPlaceholder,
              prefixIcon: const Icon(Icons.person_outline),
            ),
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => _sendRequest(),
          ),
          if (_isLoading)
            Padding(
              padding: AppSpacing.padTop16,
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
      actions: [
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: AppStrings.cancel,
                onPressed: _isLoading ? null : () => Navigator.pop(context),
                type: AppButtonType.secondaryOutlined,
                size: AppButtonSize.compact,
              ),
            ),
            AppSpacing.w12,
            Expanded(
              child: AppButton(
                label: AppStrings.send,
                onPressed: _sendRequest,
                isLoading: _isLoading,
                type: AppButtonType.positive,
                size: AppButtonSize.compact,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
