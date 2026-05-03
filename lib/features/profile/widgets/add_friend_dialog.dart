import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/friend_provider.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/utils/error_handler.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_inline_error.dart';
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

    final myName = context.read<AuthProvider>().user?.username;
    final requestState =
        _resolveRequestState(context.read<FriendProvider>(), username, myName);
    if (requestState == _RequestState.self ||
        requestState == _RequestState.alreadyFriend ||
        requestState == _RequestState.alreadySent) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final friendProvider = context.read<FriendProvider>();
      await friendProvider.ensureFresh();
      final freshState =
          _resolveRequestState(friendProvider, username, myName);
      if (!mounted) return;
      if (freshState == _RequestState.alreadyFriend) {
        setState(() => _isLoading = false);
        context.showAppToast(
          AppStrings.addFriendAlreadyFriend,
          kind: AppToastKind.info,
        );
        return;
      }
      if (freshState == _RequestState.alreadySent) {
        setState(() => _isLoading = false);
        context.showAppToast(
          AppStrings.addFriendAlreadyPending,
          kind: AppToastKind.info,
        );
        return;
      }
      if (freshState == _RequestState.self) {
        setState(() => _isLoading = false);
        return;
      }
      final result = await friendProvider.sendRequest(username);

      if (!mounted) return;

      if (result == FriendRequestSendResult.sent) {
        AppMessenger.popRouteAndShow(
          context,
          message: AppStrings.requestSent,
          kind: AppToastKind.success,
        );
      } else if (result == FriendRequestSendResult.alreadySent) {
        setState(() => _isLoading = false);
        context.showAppToast(
          AppStrings.addFriendAlreadyPending,
          kind: AppToastKind.info,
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
    final friendProvider = context.watch<FriendProvider>();
    final myLogin = context.watch<AuthProvider>().user?.username;
    final username = _usernameController.text.trim();
    final requestState =
        _resolveRequestState(friendProvider, username, myLogin);
    final sendBlocked = requestState == _RequestState.self ||
        requestState == _RequestState.alreadyFriend ||
        requestState == _RequestState.alreadySent ||
        username.isEmpty;
    final errorMessage = switch (requestState) {
      _RequestState.self => AppStrings.addFriendCannotAddSelf,
      _RequestState.alreadyFriend => AppStrings.addFriendAlreadyFriend,
      _RequestState.alreadySent => AppStrings.addFriendAlreadyPending,
      _RequestState.none => null,
    };
    return AppDialog(
      title: AppStrings.addFriendTitle,
      subtitle: AppStrings.addFriendSubtitle,
      icon: Icons.person_add,
      isDark: widget.isDark,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) {
              if (!sendBlocked) _sendRequest();
            },
          ),
          if (errorMessage != null) ...[
            AppSpacing.gap10,
            AppInlineError(isDark: widget.isDark, message: errorMessage),
          ],
          if (_isLoading)
            const Padding(
              padding: AppSpacing.padTop16,
              child: Center(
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
                type: AppButtonType.destructiveOutlined,
                size: AppButtonSize.compact,
              ),
            ),
            AppSpacing.w12,
            Expanded(
              child: AppButton(
                label: AppStrings.send,
                onPressed: sendBlocked || _isLoading ? null : _sendRequest,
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

  _RequestState _resolveRequestState(
    FriendProvider provider,
    String username,
    String? myUsername,
  ) {
    final normalized = username.trim().toLowerCase();
    if (normalized.isEmpty) return _RequestState.none;
    final me = myUsername?.trim().toLowerCase();
    if (me != null && me.isNotEmpty && normalized == me) {
      return _RequestState.self;
    }
    final isFriend = provider.friends.any(
      (f) => f.username.trim().toLowerCase() == normalized,
    );
    if (isFriend) return _RequestState.alreadyFriend;
    final outgoingExists = provider.outgoingRequests.any(
      (r) => r.username.trim().toLowerCase() == normalized,
    );
    if (outgoingExists) return _RequestState.alreadySent;
    return _RequestState.none;
  }
}

enum _RequestState {
  none,
  self,
  alreadyFriend,
  alreadySent,
}
