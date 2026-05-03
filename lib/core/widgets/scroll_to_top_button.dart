import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../theme/app_accent_scope.dart';
import 'app_icon_button.dart';

class ScrollToTopButton extends StatefulWidget {
  final ScrollController controller;
  final bool isDark;
  final double showAfterOffset;
  final Duration duration;
  final Curve curve;
  final bool useAccentInLight;

  const ScrollToTopButton({
    super.key,
    required this.controller,
    required this.isDark,
    this.showAfterOffset = 280,
    this.duration = const Duration(milliseconds: 340),
    this.curve = Curves.easeOutCubic,
    this.useAccentInLight = false,
  });

  @override
  State<ScrollToTopButton> createState() => _ScrollToTopButtonState();
}

class _ScrollToTopButtonState extends State<ScrollToTopButton> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onScrollChanged);
  }

  @override
  void didUpdateWidget(covariant ScrollToTopButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    oldWidget.controller.removeListener(_onScrollChanged);
    widget.controller.addListener(_onScrollChanged);
    _syncVisibility();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onScrollChanged);
    super.dispose();
  }

  void _onScrollChanged() {
    _syncVisibility();
  }

  void _syncVisibility() {
    if (!widget.controller.hasClients) return;
    final shouldShow = widget.controller.offset > widget.showAfterOffset;
    if (shouldShow == _visible) return;
    setState(() => _visible = shouldShow);
  }

  Future<void> _scrollToTop() async {
    if (!widget.controller.hasClients) return;
    await widget.controller.animateTo(
      0,
      duration: widget.duration,
      curve: widget.curve,
    );
  }

  @override
  Widget build(BuildContext context) {
    final upButton = AppIconButton(
      icon: Icons.keyboard_arrow_up_rounded,
      isDark: widget.isDark,
      size: AppIconButtonSize.s48,
      variant: AppIconButtonVariant.primary,
      tooltip: AppStrings.scrollToTop,
      onPressed: _scrollToTop,
    );

    return IgnorePointer(
      ignoring: !_visible,
      child: AnimatedSlide(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        offset: _visible ? Offset.zero : const Offset(0, 0.3),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 180),
          opacity: _visible ? 1 : 0,
          child: widget.isDark || widget.useAccentInLight
              ? upButton
              : AppAccentScope(
                  enabled: false,
                  child: upButton,
                ),
        ),
      ),
    );
  }
}
