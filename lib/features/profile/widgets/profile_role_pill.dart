import 'package:flutter/material.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';

/// Овал с иконкой и подписью (роль / опыт) — как в шапке профиля.
class ProfileRolePill extends StatelessWidget {
  final bool isDark;
  final String text;
  final IconData icon;
  final Color color;
  /// Меньше отступы и шрифт (карточка персонажа в профиле).
  final bool compact;

  const ProfileRolePill({
    super.key,
    required this.isDark,
    required this.text,
    required this.icon,
    required this.color,
    this.compact = false,
  });

  Widget _iconRow({
    required TextStyle? textStyle,
    required double iconSize,
    required Widget hGap,
    required double innerMaxWidth,
  }) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: innerMaxWidth),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: iconSize, color: color),
          hGap,
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textStyle,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final textStyle = compact
        ? textTheme.labelSmall?.copyWith(
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            color: color,
          )
        : textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w800,
            color: color,
          );
    final iconSize = compact ? 12.0 : 16.0;
    final hGap = compact ? const SizedBox(width: 4) : AppSpacing.w8;
    final padding = compact
        ? const EdgeInsets.symmetric(horizontal: 6, vertical: 3)
        : AppSpacing.horizontalBadge;
    final borderW = compact ? 1.0 : 1.5;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final bounded = maxW.isFinite && maxW > 0;
        final padH = padding.horizontal;
        final inner = bounded ? (maxW - padH).clamp(1.0, maxW) : maxW;

        late final Widget row;
        if (bounded) {
          final core = _iconRow(
            textStyle: textStyle,
            iconSize: iconSize,
            hGap: hGap,
            innerMaxWidth: inner,
          );
          row = ClipRect(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: core,
            ),
          );
        } else {
          row = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: iconSize, color: color),
              hGap,
              Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textStyle,
              ),
            ],
          );
        }

        return Container(
          padding: padding,
          decoration: BoxDecoration(
            color: color.withOpacity(isDark ? 0.22 : 0.14),
            borderRadius: AppRadii.pillRadius,
            border: Border.all(color: color.withOpacity(0.45), width: borderW),
          ),
          child: row,
        );
      },
    );
  }
}
