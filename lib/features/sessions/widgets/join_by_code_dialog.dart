import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/session_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/utils/error_handler.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_inline_error.dart';

/// Диалог для входа в сессию по коду приглашения
class JoinByCodeDialog extends StatefulWidget {
  const JoinByCodeDialog({super.key});

  @override
  State<JoinByCodeDialog> createState() => _JoinByCodeDialogState();
}

class _JoinByCodeDialogState extends State<JoinByCodeDialog> {
  final _codeController = TextEditingController();
  bool _isJoining = false;
  String? _inlineError;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _joinSession() async {
    final code = _codeController.text.trim();
    if (code.isEmpty || _isJoining) return;

    setState(() {
      _isJoining = true;
      _inlineError = null;
    });

    try {
      final success = await context.read<SessionProvider>().joinSession(code);

      if (mounted) {
        if (success) {
          AppMessenger.popRouteAndShow(
            context,
            message: AppStrings.sessionJoinedSuccess,
            kind: AppToastKind.success,
            visibleDuration: const Duration(seconds: 2),
          );
        } else {
          setState(() {
            _isJoining = false;
          });
          final msg = context.read<SessionProvider>().error ??
              AppStrings.sessionJoinFailed;
          if (_looksLikeSelfJoinForbidden(msg)) {
            setState(() => _inlineError = msg);
          } else {
            context.showAppToast(msg, kind: AppToastKind.error);
          }
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isJoining = false;
        });
        final msg = ErrorHandler.message(e);
        if (_looksLikeSelfJoinForbidden(msg)) {
          setState(() => _inlineError = msg);
        } else {
          context.showAppToast(msg, kind: AppToastKind.error);
        }
      }
    }
  }

  bool _looksLikeSelfJoinForbidden(String msg) {
    final normalized = msg.trim().toLowerCase();
    if (normalized.isEmpty) return false;
    return normalized.contains('нельзя присоедин') &&
        (normalized.contains('своей') || normalized.contains('своему'));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;

    return AppDialog(
      title: AppStrings.joinByCodeTitle,
      subtitle: AppStrings.enterInviteCode,
      icon: Icons.vpn_key,
      isDark: isDark,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _codeController,
            textCapitalization: TextCapitalization.characters,
            enabled: !_isJoining,
            onChanged: (_) => setState(() {}),
            decoration: AppStyles.inputDecoration(isDark).copyWith(
              labelText: AppStrings.inviteCode,
              hintText: AppStrings.enterSessionCode,
              prefixIcon: const Icon(Icons.vpn_key),
            ),
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => _joinSession(),
          ),
          if (_inlineError != null) ...[
            AppSpacing.gap10,
            AppInlineError(isDark: isDark, message: _inlineError!),
          ],
          if (_isJoining)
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
                onPressed: _isJoining ? null : () => Navigator.pop(context),
                type: AppButtonType.secondaryOutlined,
                size: AppButtonSize.compact,
              ),
            ),
            AppSpacing.w12,
            Expanded(
              child: AppButton(
                label: AppStrings.enterCode,
                onPressed: (_isJoining || _codeController.text.trim().isEmpty)
                    ? null
                    : _joinSession,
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
