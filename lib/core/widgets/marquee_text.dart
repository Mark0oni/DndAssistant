import 'package:flutter/material.dart';

/// Однострочный текст: если не помещается по ширине — медленно прокручивается
/// туда‑сюда. Используйте **только** в заголовке [AppBar] ([Scaffold.appBar])
class MarqueeText extends StatefulWidget {
  const MarqueeText({
    super.key,
    required this.text,
    this.style,
    this.textAlign = TextAlign.start,
    this.velocityPixelsPerSecond = 18,
  });

  final String text;
  final TextStyle? style;
  final TextAlign textAlign;

  /// Скорость прокрутки (чем меньше, тем медленнее)
  final double velocityPixelsPerSecond;

  @override
  State<MarqueeText> createState() => _MarqueeTextState();
}

class _MarqueeTextState extends State<MarqueeText>
    with SingleTickerProviderStateMixin {
  AnimationController? _marquee;
  double _extentApplied = 0;
  bool _postFramePending = false;

  @override
  void dispose() {
    _marquee?.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant MarqueeText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _marquee?.dispose();
      _marquee = null;
      _extentApplied = 0;
      _postFramePending = false;
    }
  }

  TextStyle _resolveStyle(BuildContext context) {
    final theme = Theme.of(context);
    final base = widget.style ??
        theme.appBarTheme.titleTextStyle ??
        theme.textTheme.titleLarge ??
        const TextStyle(fontSize: 20);
    // В AppBar style может нести overflow=ellipsis. Для marquee это ломает
    // визуал (получается прокрутка уже обрезанного текста с "...")
    return base.copyWith(overflow: TextOverflow.visible);
  }

  void _scheduleMarqueeSync(double extent) {
    void tick() {
      if (!mounted) return;
      if (extent <= 0) {
        if (_marquee != null) {
          _marquee!.dispose();
          _marquee = null;
          _extentApplied = 0;
          setState(() {});
        }
        return;
      }

      final ms = ((extent / widget.velocityPixelsPerSecond) * 1000)
          .round()
          .clamp(4500, 32000);
      final needsNew =
          _marquee == null || (_extentApplied - extent).abs() > 3;
      if (!needsNew) return;

      _extentApplied = extent;
      _marquee?.dispose();
      _marquee = AnimationController(
        vsync: this,
        duration: Duration(milliseconds: ms),
      )..repeat(reverse: true);
      setState(() {});
    }

    final needsPostFrame = (extent <= 0 && _marquee != null) ||
        (extent > 0 &&
            (_marquee == null ||
                (_extentApplied - extent).abs() > 3));
    if (needsPostFrame && !_postFramePending) {
      _postFramePending = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _postFramePending = false;
        tick();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = _resolveStyle(context);
    final textDirection = Directionality.of(context);
    final textScaler = MediaQuery.textScalerOf(context);

    return Semantics(
      label: widget.text,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxW = constraints.maxWidth;
          if (!maxW.isFinite || maxW <= 0) {
            // В некоторых AppBar Flutter отдаёт неограниченную ширину заголовка
            // В этом режиме нельзя корректно посчитать бегущую строку, поэтому
            // показываем горизонтально прокручиваемый текст без троеточия
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Text(
                widget.text,
                style: style,
                maxLines: 1,
                overflow: TextOverflow.visible,
                softWrap: false,
              ),
            );
          }

          final painter = TextPainter(
            text: TextSpan(text: widget.text, style: style),
            maxLines: 1,
            textDirection: textDirection,
            textScaler: textScaler,
          )..layout(maxWidth: double.infinity);

          final textWidth = painter.width;
          final lineHeight = painter.height;
          const endGap = 20.0;
          final scrollExtent = textWidth - maxW + endGap;

          if (scrollExtent <= 0) {
            _scheduleMarqueeSync(0);
            return Text(
              widget.text,
              style: style,
              maxLines: 1,
              overflow: TextOverflow.clip,
              textAlign: widget.textAlign,
            );
          }

          _scheduleMarqueeSync(scrollExtent);

          final m = _marquee;
          final marqueeChild = Text(
            widget.text,
            style: style,
            maxLines: 1,
            softWrap: false,
          );

          if (m == null) {
            return SizedBox(
              height: lineHeight,
              width: maxW,
              child: ClipRect(
                child: Align(
                  alignment: Alignment.centerLeft,
                  widthFactor: 1,
                  child: marqueeChild,
                ),
              ),
            );
          }

          return SizedBox(
            height: lineHeight,
            width: maxW,
            child: ClipRect(
              child: AnimatedBuilder(
                animation: m,
                child: marqueeChild,
                builder: (context, child) {
                  final offset = scrollExtent * m.value;
                  return Transform.translate(
                    offset: Offset(-offset, 0),
                    child: child,
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
