import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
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
  /// Кампания: user id мастера — жёлтый бейдж «Мастер», иначе синий «Игрок»
  final int? campaignMasterUserId;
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
    this.campaignMasterUserId,
    this.receipt,
    this.onOpenCharacter,
    this.onRetry,
  });

  static String _withoutTrailingSentenceDot(String raw) {
    var s = raw.trimRight();
    while (s.isNotEmpty && (s.endsWith('.') || s.endsWith('．'))) {
      s = s.substring(0, s.length - 1).trimRight();
    }
    return s;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isSystem = message.kind == ChatMessageKind.system;
    if (isSystem) {
      final sysText =
          _withoutTrailingSentenceDot(message.text ?? '');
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
              sysText,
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

    final bubbleCard = Container(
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
                    AppStrings.chatRetryTap,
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
                senderUserId: message.senderUserId,
                campaignMasterUserId: campaignMasterUserId,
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
    );

    final sizedBubble = message.kind == ChatMessageKind.dice
        ? IntrinsicWidth(child: bubbleCard)
        : bubbleCard;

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
            child: sizedBubble,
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
        final label = (dice['label'] ?? AppStrings.chatRollFallbackLabel).toString();
        final total = dice['total'];
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.casino, size: 18, color: AppStyles.sectionLeadIconTint(isDark)),
            AppSpacing.w8,
            Text(
              '$label: ${total ?? ''}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppStyles.text(isDark),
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
  final int? senderUserId;
  final int? campaignMasterUserId;
  final String? roleLabel;
  final int? level;

  const _BadgeRow({
    required this.isDark,
    required this.senderUserId,
    required this.campaignMasterUserId,
    required this.roleLabel,
    required this.level,
  });

  @override
  Widget build(BuildContext context) {
    final chips = <_RoleChipSpan>[];

    final masterId = campaignMasterUserId;
    final uid = senderUserId;
    if (masterId != null && uid != null) {
      final isMaster = uid == masterId;
      chips.add(_RoleChipSpan(
        label: isMaster ? AppStrings.masterBadge : AppStrings.rolePlayerShort,
        fg: isMaster ? AppStyles.gold(isDark) : AppColors.info,
        border: isMaster
            ? AppStyles.gold(isDark).withOpacity(0.42)
            : AppColors.info.withOpacity(0.38),
        bg: isMaster
            ? AppStyles.gold(isDark).withOpacity(isDark ? 0.18 : 0.12)
            : AppColors.info.withOpacity(isDark ? 0.16 : 0.1),
      ));
    } else if (roleLabel != null && roleLabel!.trim().isNotEmpty) {
      chips.add(_RoleChipSpan(
        label: roleLabel!.trim(),
        fg: AppStyles.primaryAccent(isDark),
        border:
            AppStyles.primaryAccent(isDark).withOpacity(0.25),
        bg:
            AppStyles.primaryAccent(isDark).withOpacity(isDark ? 0.18 : 0.12),
      ));
    }
    if (level != null) {
      final g = AppStyles.gold(isDark);
      chips.add(_RoleChipSpan(
        label: '${AppStrings.chatLevelShortLabel} $level',
        fg: g,
        border: g.withOpacity(0.5),
        bg: g.withOpacity(isDark ? 0.22 : 0.14),
      ));
    }
    if (chips.isEmpty) return const SizedBox.shrink();

    final widgets = <Widget>[];
    for (var i = 0; i < chips.length; i++) {
      if (i > 0) widgets.add(const SizedBox(width: 6));
      final c = chips[i];
      widgets.add(
        Container(
          padding: AppSpacing.pillBadgeTight,
          decoration: BoxDecoration(
            color: c.bg,
            borderRadius: AppRadii.pillRadius,
            border: Border.all(color: c.border),
          ),
          child: Text(
            c.label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: c.fg,
                ),
          ),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: widgets,
    );
  }
}

class _RoleChipSpan {
  final String label;
  final Color fg;
  final Color border;
  final Color bg;

  _RoleChipSpan({
    required this.label,
    required this.fg,
    required this.border,
    required this.bg,
  });
}

