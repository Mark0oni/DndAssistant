import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_icon_button.dart';

class ChatComposer extends StatefulWidget {
  final bool isDark;
  final ValueChanged<String> onSend;
  final VoidCallback? onSendCharacterSheet;
  final bool enabled;

  const ChatComposer({
    super.key,
    required this.isDark,
    required this.onSend,
    this.onSendCharacterSheet,
    this.enabled = true,
  });

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _send() {
    if (!widget.enabled) return;
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.onSend(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: AppStyles.paddingSmall,
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: AppStyles.textSecondary(widget.isDark).withOpacity(0.2),
          ),
        ),
      ),
      child: Row(
        children: [
          if (widget.onSendCharacterSheet != null)
            AppIconButton(
              icon: Icons.badge,
              onPressed: widget.enabled ? widget.onSendCharacterSheet : null,
              tooltip: AppStrings.sendCharacterSheetTooltip,
              isDark: widget.isDark,
              size: AppIconButtonSize.s40,
            ),
          if (widget.onSendCharacterSheet != null) AppSpacing.w8,
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              enabled: widget.enabled,
              decoration: AppStyles.inputDecoration(widget.isDark).copyWith(
                hintText: AppStrings.enterMessage,
                contentPadding: AppSpacing.symmetricH16V12,
              ),
              style: textTheme.bodyMedium?.copyWith(
                color: AppStyles.text(widget.isDark),
              ),
              maxLines: null,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(),
            ),
          ),
          AppSpacing.w8,
          AppIconButton(
            icon: Icons.send,
            onPressed: widget.enabled ? _send : null,
            tooltip: AppStrings.sendMessage,
            isDark: widget.isDark,
            size: AppIconButtonSize.s48,
          ),
        ],
      ),
    );
  }
}

