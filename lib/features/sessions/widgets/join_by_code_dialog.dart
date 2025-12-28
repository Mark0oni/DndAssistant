import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/session_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/fantasy_decorations.dart';

/// Диалог для входа в сессию по коду приглашения
class JoinByCodeDialog extends StatefulWidget {
  const JoinByCodeDialog({super.key});

  @override
  State<JoinByCodeDialog> createState() => _JoinByCodeDialogState();
}

class _JoinByCodeDialogState extends State<JoinByCodeDialog> {
  final _codeController = TextEditingController();
  bool _isJoining = false;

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
    });

    try {
      final success = await context.read<SessionProvider>().joinSession(code);

      if (mounted) {
        if (success) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(AppStrings.sessionJoinedSuccess),
              backgroundColor: AppStyles.success,
              duration: const Duration(seconds: 2),
            ),
          );
        } else {
          setState(() {
            _isJoining = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(AppStrings.sessionJoinFailed),
              backgroundColor: AppStyles.error,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isJoining = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppStrings.error}: $e'),
            backgroundColor: AppStyles.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppStyles.card(isDark),
              AppStyles.card(isDark).withOpacity(0.98),
            ],
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.5 : 0.2),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DialogHeader(
              icon: Icons.vpn_key,
              title: AppStrings.joinByCodeTitle,
              subtitle: AppStrings.enterInviteCode,
              isDark: isDark,
            ),
            Padding(
              padding: AppStyles.paddingDialog,
              child: Column(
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
                  if (_isJoining)
                    const Padding(
                      padding: EdgeInsets.only(top: 16),
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: AppStyles.paddingDialogBottom,
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed:
                          _isJoining ? null : () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppStyles.text(isDark),
                        side: BorderSide(
                          color: AppStyles.primary.withOpacity(0.5),
                          width: 2,
                        ),
                        padding: AppStyles.paddingVerticalMedium,
                        shape: RoundedRectangleBorder(
                          borderRadius: AppStyles.borderRadiusRoundValue,
                        ),
                      ),
                      child: Text(
                        AppStrings.cancel,
                        style: AppStyles.bodyMediumBold(isDark),
                      ),
                    ),
                  ),
                  AppStyles.spacingWidthLarge,
                  Expanded(
                    child: ElevatedButton(
                      onPressed:
                          (_isJoining || _codeController.text.trim().isEmpty)
                              ? null
                              : _joinSession,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppStyles.primary,
                        foregroundColor: Colors.white,
                        padding: AppStyles.paddingVerticalMedium,
                        shape: RoundedRectangleBorder(
                          borderRadius: AppStyles.borderRadiusRoundValue,
                        ),
                        elevation: 4,
                        shadowColor: AppStyles.primary.withOpacity(0.4),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          AppStrings.enterCode,
                          style: AppStyles.bodyMediumBold(isDark),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
