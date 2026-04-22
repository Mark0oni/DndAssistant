import 'package:flutter/material.dart';

import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../domain/models/chat/chat_message.dart';
import '../../../domain/models/chat/chat_read_receipt.dart';
import 'character_sheet_message_card.dart';

class ChatMessageBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isDark;
  final bool showBadge;
  final bool isMine;
  final bool showSenderName;
  final ChatReadReceipt? receipt;
  final VoidCallback? onOpenCharacter;
  final VoidCallback? onRetry;

  const ChatMessageBubble({
    super.key,
    required this.message,
    required this.isDark,
    required this.showBadge,
    required this.isMine,
    required this.showSenderName,
    this.receipt,
    this.onOpenCharacter,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isSystem = message.kind == ChatMessageKind.system;
    if (isSystem) {
      return Padding(
        padding: AppSpacing.padV8,
        child: Center(
          child: Container(
            padding: AppSpacing.horizontalSmall,
            decoration: BoxDecoration(
              color: AppStyles.textSecondary(isDark).withOpacity(0.1),
              borderRadius: AppRadii.smallRadius,
            ),
            child: Text(
              message.text ?? '',
              style: textTheme.bodySmall?.copyWith(
                color: AppStyles.text(isDark),
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final bubbleMaxWidth = MediaQuery.of(context).size.width * 0.78;
    final bg = isMine
        ? AppStyles.primaryAccent(isDark).withOpacity(isDark ? 0.22 : 0.14)
        : AppStyles.card(isDark);
    final border = isMine
        ? AppStyles.primaryAccent(isDark).withOpacity(0.28)
        : AppStyles.textSecondary(isDark).withOpacity(0.2);

    return Padding(
      padding: AppSpacing.padV6,
      child: Align(
        alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: bubbleMaxWidth),
          child: InkWell(
            onTap:
                (message.localStatus == ChatLocalStatus.failed) ? onRetry : null,
            borderRadius: AppRadii.mediumRadius,
            child: Container(
              padding: AppStyles.paddingSmall,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(AppRadii.medium),
                  topRight: Radius.circular(AppRadii.medium),
                  bottomLeft:
                      Radius.circular(isMine ? AppRadii.medium : AppRadii.small),
                  bottomRight:
                      Radius.circular(isMine ? AppRadii.small : AppRadii.medium),
                ),
                border: Border.all(color: border, width: 1),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment:
                    isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  if (showSenderName && message.senderName != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          message.senderName!,
                          style: textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppStyles.text(isDark),
                          ),
                        ),
                        AppSpacing.w8,
                        if (message.localStatus == ChatLocalStatus.sending)
                          Text(
                            '…',
                            style: textTheme.labelMedium?.copyWith(
                              color: AppStyles.textSecondary(isDark),
                            ),
                          ),
                        if (message.localStatus == ChatLocalStatus.failed)
                          Text(
                            'Нажми, чтобы повторить',
                            style: textTheme.labelSmall?.copyWith(
                              color: Colors.redAccent,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                      ],
                    ),
                  if (showSenderName && message.senderName != null && showBadge)
                    Padding(
                      padding: AppSpacing.padTop6.copyWith(top: 4),
                      child: _BadgeRow(
                        isDark: isDark,
                        roleLabel: message.senderBadge.roleLabel,
                        level: message.senderBadge.level,
                      ),
                    ),
                  if (showSenderName && message.senderName != null)
                    AppSpacing.gap8,
                  _buildBody(context),
                  if (isMine && receipt != null) ...[
                    AppSpacing.gap6,
                    _ReadReceiptText(
                      isDark: isDark,
                      receipt: receipt!,
                    ),
                  ]
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    switch (message.kind) {
      case ChatMessageKind.text:
        return ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 0),
          child: Text(
            message.text ?? '',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppStyles.text(isDark),
                ),
          ),
        );
      case ChatMessageKind.characterSheet:
        final raw = message.payload['character'];
        final character =
            raw is Map ? raw.cast<String, dynamic>() : <String, dynamic>{};
        return CharacterSheetMessageCard(
          isDark: isDark,
          character: character,
          onTap: onOpenCharacter,
        );
      case ChatMessageKind.dice:
        final raw = message.payload['dice'];
        final dice = raw is Map ? raw.cast<String, dynamic>() : <String, dynamic>{};
        final label = (dice['label'] ?? 'Бросок').toString();
        final total = dice['total'];
        return Row(
          children: [
            Icon(Icons.casino, size: 18, color: AppStyles.sectionLeadIconTint(isDark)),
            AppSpacing.w8,
            Expanded(
              child: Text(
                '$label: ${total ?? ''}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppStyles.text(isDark),
                    ),
              ),
            ),
          ],
        );
      case ChatMessageKind.system:
        return const SizedBox.shrink();
    }
  }
}

class _ReadReceiptText extends StatelessWidget {
  final bool isDark;
  final ChatReadReceipt receipt;

  const _ReadReceiptText({
    required this.isDark,
    required this.receipt,
  });

  @override
  Widget build(BuildContext context) {
    final icon = receipt.status == ChatReadReceiptStatus.read
        ? Icons.done_all
        : Icons.done;

    return Icon(
      icon,
      size: 14,
      color: receipt.status == ChatReadReceiptStatus.read
          ? AppStyles.primaryAccent(isDark)
          : AppStyles.textSecondary(isDark),
    );
  }
}

class _BadgeRow extends StatelessWidget {
  final bool isDark;
  final String? roleLabel;
  final int? level;

  const _BadgeRow({
    required this.isDark,
    required this.roleLabel,
    required this.level,
  });

  @override
  Widget build(BuildContext context) {
    final parts = <String>[];
    if (roleLabel != null && roleLabel!.trim().isNotEmpty) {
      parts.add(roleLabel!.trim());
    }
    if (level != null) parts.add('ур. $level');
    if (parts.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: parts
          .map(
            (t) => Container(
              padding: AppSpacing.pillBadgeTight,
              decoration: BoxDecoration(
                color: AppStyles.primaryAccent(isDark).withOpacity(isDark ? 0.18 : 0.12),
                borderRadius: AppRadii.pillRadius,
                border: Border.all(color: AppStyles.primaryAccent(isDark).withOpacity(0.25)),
              ),
              child: Text(
                t,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppStyles.primaryAccent(isDark),
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

