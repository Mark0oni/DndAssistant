import 'package:flutter/material.dart';
import '../theme/app_styles.dart';
import 'auto_fit_text.dart';

/// CustomClipper для создания эффекта свисающей ткани с волнистым нижним краем
class FabricClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    // Верхний левый угол
    path.moveTo(0, 0);
    // Верхняя прямая линия
    path.lineTo(size.width, 0);
    // Правый верхний угол
    path.lineTo(size.width, size.height - 10);

    // Волнистый нижний край (эффект свисающей ткани)
    final waveCount = 14;
    final waveWidth = size.width / waveCount;
    final waveHeight = 12.0;

    // Начинаем справа
    path.lineTo(size.width, size.height - 12);

    // Создаем волнистый нижний край
    for (int i = 0; i <= waveCount; i++) {
      final x = size.width - (i * waveWidth);
      final y = size.height - 12 + (i % 2 == 0 ? 0 : waveHeight);

      if (i == 0) {
        path.lineTo(x, y);
      } else {
        final prevX = size.width - ((i - 1) * waveWidth);
        final controlX = (prevX + x) / 2;
        final controlY = size.height - 12 + waveHeight / 2;

        path.quadraticBezierTo(controlX, controlY, x, y);
      }
    }

    // Левая сторона
    path.lineTo(0, size.height - 12);
    path.lineTo(0, 0);

    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

/// CustomPainter для декоративного орнамента
class OrnamentPainter extends CustomPainter {
  final Color color;

  OrnamentPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final path = Path();

    // Вертикальная линия с декоративными завитками
    final centerX = size.width / 2;

    // Основная вертикальная линия
    path.moveTo(centerX, 0);
    path.lineTo(centerX, size.height);

    // Декоративные завитки
    for (double i = 0; i < size.height; i += 12) {
      final y = i;
      // Левая завитушка
      path.moveTo(centerX, y);
      path.quadraticBezierTo(
        centerX - 4,
        y + 2,
        centerX - 3,
        y + 4,
      );
      path.quadraticBezierTo(
        centerX - 2,
        y + 6,
        centerX,
        y + 6,
      );

      // Правая завитушка
      path.moveTo(centerX, y);
      path.quadraticBezierTo(
        centerX + 4,
        y + 2,
        centerX + 3,
        y + 4,
      );
      path.quadraticBezierTo(
        centerX + 2,
        y + 6,
        centerX,
        y + 6,
      );
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

/// Декоративный заголовок в фэнтезийном стиле с эффектом ткани
class FantasyHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final bool isDark;
  final EdgeInsets? padding;

  const FantasyHeader({
    super.key,
    required this.title,
    this.trailing,
    required this.isDark,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: FabricClipper(),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    AppStyles.primary.withOpacity(0.2),
                    AppStyles.primary.withOpacity(0.3),
                    AppStyles.primary.withOpacity(0.2),
                  ]
                : [
                    AppStyles.primary.withOpacity(0.12),
                    AppStyles.primary.withOpacity(0.18),
                    AppStyles.primary.withOpacity(0.12),
                  ],
            stops: const [0.0, 0.5, 1.0],
          ),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
          boxShadow: [
            BoxShadow(
              color: AppStyles.primary.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Container(
          padding: padding ??
              const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 20,
              ),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: AppStyles.primary.withOpacity(0.25),
                width: 1.5,
              ),
            ),
          ),
          child: Row(
            children: [
              // Декоративный орнамент слева
              CustomPaint(
                size: const Size(20, 40),
                painter: OrnamentPainter(
                  color: AppStyles.primary.withOpacity(0.4),
                ),
              ),
              const SizedBox(width: 12),
              // Заголовок
              Expanded(
                child: AutoFitText(
                  title,
                  maxLines: 2,
                  minFontSize: 14,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppStyles.titleMedium(isDark).copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    height: 1.2,
                    color: AppStyles.primary,
                    shadows: [
                      Shadow(
                        color: AppStyles.primary.withOpacity(0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Trailing виджет (например, кнопка)
              if (trailing != null) trailing!,
              if (trailing == null)
                CustomPaint(
                  size: const Size(20, 40),
                  painter: OrnamentPainter(
                    color: AppStyles.primary.withOpacity(0.4),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Информационный блок в фэнтезийном стиле
class FantasyInfoBlock extends StatelessWidget {
  final String? label;
  final String value;
  final Color? color;
  final bool isDark;

  const FantasyInfoBlock({
    super.key,
    this.label,
    required this.value,
    this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final blockColor = color ?? AppStyles.primary;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            blockColor.withOpacity(isDark ? 0.22 : 0.16),
            blockColor.withOpacity(isDark ? 0.12 : 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: blockColor.withOpacity(0.25),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: blockColor.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (label != null && label!.isNotEmpty) ...[
            Flexible(
              child: Text(
                label!,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: color != null
                      ? blockColor
                      : AppStyles.textSecondary(isDark),
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 2),
          ],
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: blockColor,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Карточка в фэнтезийном стиле с градиентом
class FantasyCard extends StatelessWidget {
  final Widget child;
  final bool isDark;
  final EdgeInsets? padding;
  final VoidCallback? onTap;

  const FantasyCard({
    super.key,
    required this.child,
    required this.isDark,
    this.padding,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content =
        padding != null ? Padding(padding: padding!, child: child) : child;

    final cardWidget = Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: AppStyles.borderRadiusLargeValue,
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: AppStyles.borderRadiusLargeValue,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppStyles.card(isDark),
              AppStyles.card(isDark).withOpacity(0.95),
            ],
          ),
        ),
        child: content,
      ),
    );

    if (onTap != null) {
      return InkWell(
        borderRadius: AppStyles.borderRadiusLargeValue,
        onTap: onTap,
        child: cardWidget,
      );
    }

    return cardWidget;
  }
}

/// Фэнтезийная иконка-кнопка для использования в SectionHeader и других местах
class FantasyIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final bool isDark;
  final double? iconSize;
  final Color? color;
  final double? width;
  final double? height;
  final EdgeInsets? padding;

  const FantasyIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    required this.isDark,
    this.iconSize,
    this.color,
    this.width,
    this.height,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final buttonColor = color ?? AppStyles.primary;
    final buttonWidth = width ?? 40;
    final buttonHeight = height ?? 40;

    final button = Container(
      width: buttonWidth,
      height: buttonHeight,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            buttonColor.withOpacity(isDark ? 0.9 : 0.85),
            buttonColor.withOpacity(isDark ? 0.75 : 0.7),
          ],
        ),
        borderRadius: AppStyles.borderRadiusMediumValue,
        border: Border.all(
          color: buttonColor.withOpacity(0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: buttonColor.withOpacity(0.3),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: AppStyles.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: AppStyles.borderRadiusMediumValue,
          child: padding != null
              ? Padding(
                  padding: padding!,
                  child: Icon(
                    icon,
                    color: AppStyles.white,
                    size: iconSize ?? 22,
                  ),
                )
              : Center(
                  child: Icon(
                    icon,
                    color: AppStyles.white,
                    size: iconSize ?? 22,
                  ),
                ),
        ),
      ),
    );

    if (tooltip != null && tooltip!.isNotEmpty) {
      return Tooltip(
        message: tooltip!,
        child: button,
      );
    }

    return button;
  }
}

/// Бейдж в фэнтезийном стиле с градиентом
class FantasyBadge extends StatelessWidget {
  final String text;
  final Color color;
  final bool isDark;
  final double? fontSize;
  final FontWeight? fontWeight;
  final double? letterSpacing;
  final EdgeInsets? padding;
  final double borderRadius;

  const FantasyBadge({
    super.key,
    required this.text,
    required this.color,
    required this.isDark,
    this.fontSize,
    this.fontWeight,
    this.letterSpacing,
    this.padding,
    this.borderRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withOpacity(isDark ? 0.25 : 0.18),
            color.withOpacity(isDark ? 0.15 : 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: fontSize ?? 12,
          fontWeight: fontWeight ?? FontWeight.w700,
          color: color,
          letterSpacing: letterSpacing,
        ),
      ),
    );
  }
}

/// Заголовок диалога в фэнтезийном стиле
class DialogHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool isDark;
  final Color? color;

  const DialogHeader({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.isDark,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final headerColor = color ?? AppStyles.primary;
    return Container(
      padding: AppStyles.paddingDialog,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            headerColor,
            headerColor.withOpacity(0.85),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: headerColor.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: AppStyles.paddingSmall,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppStyles.white.withOpacity(0.25),
                  AppStyles.white.withOpacity(0.15),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppStyles.white.withOpacity(0.3),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: AppStyles.white,
              size: 24,
            ),
          ),
          AppStyles.spacingWidthXLarge,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AutoFitText(
                  title,
                  maxLines: 3,
                  minFontSize: 14,
                  overflow: TextOverflow.ellipsis,
                  style: AppStyles.dialogTitle(isDark).copyWith(
                    shadows: const [
                      Shadow(
                        color: Colors.black26,
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                ),
                if (subtitle != null) ...[
                  AppStyles.spacingHeightTiny,
                  AutoFitText(
                    subtitle!,
                    maxLines: 2,
                    minFontSize: 10,
                    overflow: TextOverflow.ellipsis,
                    style: AppStyles.dialogSubtitleStyle(isDark),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Кнопка с градиентом и иконкой
class GradientIconButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final bool isDark;
  final VoidCallback? onPressed;
  final double iconSize;
  final EdgeInsets? padding;

  const GradientIconButton({
    super.key,
    required this.icon,
    required this.color,
    required this.isDark,
    this.onPressed,
    this.iconSize = 32,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withOpacity(isDark ? 0.3 : 0.2),
            color.withOpacity(isDark ? 0.2 : 0.12),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.4),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(
          icon,
          size: iconSize,
          color: onPressed != null ? color : AppStyles.textSecondary(isDark),
        ),
        padding: padding ?? const EdgeInsets.all(16),
      ),
    );
  }
}

/// Контейнер для отображения большого значения
class ValueDisplay extends StatelessWidget {
  final String value;
  final Color color;
  final bool isDark;
  final EdgeInsets? padding;

  const ValueDisplay({
    super.key,
    required this.value,
    required this.color,
    required this.isDark,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withOpacity(isDark ? 0.25 : 0.2),
            color.withOpacity(isDark ? 0.15 : 0.12),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Text(
        value,
        style: AppStyles.valueLarge(isDark).copyWith(
          color: color,
          height: 1.0,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
