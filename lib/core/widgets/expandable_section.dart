import 'package:flutter/material.dart';

class ExpandableSection extends StatelessWidget {
  final bool isExpanded;
  final VoidCallback? onToggle;
  final Widget title;
  final Widget? subtitle;
  final Widget child;
  final EdgeInsetsGeometry headerPadding;
  final EdgeInsetsGeometry contentPadding;
  final Duration duration;
  final Curve curve;
  final bool enabled;

  const ExpandableSection({
    super.key,
    required this.isExpanded,
    required this.onToggle,
    required this.title,
    this.subtitle,
    required this.child,
    this.headerPadding = const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
    this.contentPadding = const EdgeInsets.only(top: 12),
    this.duration = const Duration(milliseconds: 220),
    this.curve = Curves.easeOutCubic,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final canToggle = enabled && onToggle != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: canToggle ? onToggle : null,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: headerPadding,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DefaultTextStyle.merge(
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                        child: title,
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        subtitle!,
                      ],
                    ],
                  ),
                ),
                AnimatedSwitcher(
                  duration: duration,
                  switchInCurve: curve,
                  switchOutCurve: curve,
                  transitionBuilder: (child, anim) =>
                      FadeTransition(opacity: anim, child: child),
                  child: Icon(
                    key: ValueKey<bool>(isExpanded),
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    size: 26,
                  ),
                ),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: duration,
          curve: curve,
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: isExpanded
                ? const BoxConstraints()
                : const BoxConstraints(maxHeight: 0),
            child: Padding(
              padding: contentPadding,
              child: child,
            ),
          ),
        ),
      ],
    );
  }
}

