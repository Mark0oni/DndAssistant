import 'package:flutter/material.dart';

// Текст, который автоматически уменьшает свой размер шрифта, чтобы уместиться в [maxLines] в пределах доступной ширины.
class AutoFitText extends StatelessWidget {
  final String data;
  final TextStyle? style;
  final int maxLines;
  final double minFontSize;
  final double stepGranularity;
  final TextAlign? textAlign;
  final TextOverflow overflow;
  final bool softWrap;

  const AutoFitText(
    this.data, {
    super.key,
    this.style,
    this.maxLines = 2,
    this.minFontSize = 12,
    this.stepGranularity = 0.5,
    this.textAlign,
    this.overflow = TextOverflow.ellipsis,
    this.softWrap = true,
  });

  @override
  Widget build(BuildContext context) {
    final defaultStyle = DefaultTextStyle.of(context).style;
    final baseStyle = defaultStyle.merge(style);

    final initialFontSize =
        (baseStyle.fontSize ?? defaultStyle.fontSize ?? 14).toDouble();

    final textDirection = Directionality.of(context);
    final textScaler = MediaQuery.textScalerOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (!constraints.hasBoundedWidth || constraints.maxWidth.isInfinite) {
          return Text(
            data,
            style: baseStyle,
            maxLines: maxLines,
            overflow: overflow,
            softWrap: softWrap,
            textAlign: textAlign,
          );
        }

        final maxWidth = constraints.maxWidth;
        double fontSize = initialFontSize;

        final step = stepGranularity <= 0 ? 0.5 : stepGranularity;
        final minSize = minFontSize <= 0 ? 1.0 : minFontSize;

        bool fits(double testSize) {
          final painter = TextPainter(
            text: TextSpan(
              text: data,
              style: baseStyle.copyWith(fontSize: testSize),
            ),
            maxLines: maxLines,
            textAlign: textAlign ?? TextAlign.start,
            textDirection: textDirection,
            textScaler: textScaler,
          )..layout(maxWidth: maxWidth);

          return !painter.didExceedMaxLines;
        }

        if (!fits(fontSize)) {
          final maxIterations =
              ((fontSize - minSize) / step).ceil().clamp(1, 200);
          for (var i = 0; i < maxIterations; i++) {
            fontSize -= step;
            if (fontSize <= minSize) {
              fontSize = minSize;
              break;
            }
            if (fits(fontSize)) break;
          }
        }

        return Text(
          data,
          style: baseStyle.copyWith(fontSize: fontSize),
          maxLines: maxLines,
          overflow: overflow,
          softWrap: softWrap,
          textAlign: textAlign,
        );
      },
    );
  }
}
