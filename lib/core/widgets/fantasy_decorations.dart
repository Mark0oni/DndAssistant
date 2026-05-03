import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_styles.dart';
import 'app_dialog_hero_header.dart';
import 'app_icon_button.dart';
import 'auto_fit_text.dart';

/// Синоним для обратной совместимости с [AppDialogHeroHeader]
typedef DialogHeader = AppDialogHeroHeader;

/// Клиппер для эффекта «свисающей ткани» с волнистым нижним краем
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

/// Отрисовщик декоративного орнамента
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

  /// Узкая раскладка для карточек в списке (меньше отступы и хвост ткани)
  final bool compactTile;

  const FantasyHeader({
    super.key,
    required this.title,
    this.trailing,
    required this.isDark,
    this.padding,
    this.compactTile = false,
  });

  @override
  Widget build(BuildContext context) {
    final bottomMargin = compactTile ? 10.0 : 20.0;
    final titlePadding = padding ??
        EdgeInsets.symmetric(
          horizontal: compactTile ? 14 : 20,
          vertical: compactTile ? 12 : 20,
        );
    final titleMaxLines = compactTile ? 6 : 2;
    final titleMinFontSize = compactTile ? 12.0 : 14.0;
    final ornamentSize =
        compactTile ? const Size(16, 36) : const Size(20, 40);

    return ClipPath(
      clipper: FabricClipper(),
      child: Container(
        margin: EdgeInsets.only(bottom: bottomMargin),
        decoration: BoxDecoration(
          color: AppStyles.primaryAccent(isDark).withOpacity(isDark ? 0.22 : 0.14),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
          
        ),
        child: Container(
          padding: titlePadding,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: AppStyles.primaryAccent(isDark).withOpacity(0.25),
                width: 1.5,
              ),
            ),
          ),
          child: Row(
            children: [
              // Декоративный орнамент слева
              CustomPaint(
                size: ornamentSize,
                painter: OrnamentPainter(
                  color: AppStyles.primaryAccent(isDark).withOpacity(0.4),
                ),
              ),
              SizedBox(width: compactTile ? 10 : 12),
              // Заголовок
              Expanded(
                child: AutoFitText(
                  title,
                  maxLines: titleMaxLines,
                  minFontSize: titleMinFontSize,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppStyles.titleMedium(isDark).copyWith(
                    fontSize: compactTile ? 22 : 20,
                    fontWeight: FontWeight.w900,
                    height: 1.2,
                    color: AppStyles.primaryAccent(isDark),
                  ),
                ),
              ),
              SizedBox(width: compactTile ? 10 : 12),
              // Виджет справа (например, кнопка)
              if (trailing != null) trailing!,
              if (trailing == null)
                CustomPaint(
                  size: ornamentSize,
                  painter: OrnamentPainter(
                    color: AppStyles.primaryAccent(isDark).withOpacity(0.4),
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
    final blockColor = color ?? AppStyles.primaryAccent(isDark);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: blockColor.withOpacity(isDark ? 0.16 : 0.10),
        borderRadius: AppStyles.borderRadiusSmallValue,
        border: Border.all(
          color: blockColor.withOpacity(0.25),
          width: 1,
        ),
        
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (label != null && label!.isNotEmpty) ...[
            Flexible(
              child: Text(
                label!,
                style: AppStyles.caption(isDark).copyWith(
                  fontSize: 10,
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
              style: AppStyles.bodySmall(isDark).copyWith(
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
          color: AppStyles.card(isDark),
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

  /// Соответствие старого параметра [color] семантике [AppIconButton]
  static AppIconButtonVariant _variantForLegacyColor(Color? color) {
    if (color == null) return AppIconButtonVariant.primary;
    if (color == AppStyles.error) return AppIconButtonVariant.destructive;
    if (AppColors.isSuccessColor(color)) return AppIconButtonVariant.positive;
    if (AppColors.matchesWarningTone(color)) {
      return AppIconButtonVariant.warning;
    }
    if (AppColors.matchesGoldTone(color)) return AppIconButtonVariant.accent;
    if (color == AppStyles.bronze) return AppIconButtonVariant.bronze;
    return AppIconButtonVariant.primary;
  }

  @override
  Widget build(BuildContext context) {
    final buttonWidth = width ?? 40;
    final buttonHeight = height ?? 40;
    final isSquare = buttonWidth == buttonHeight;
    final sizeToken = isSquare && buttonWidth >= 48
        ? AppIconButtonSize.s48
        : AppIconButtonSize.s40;

    final btn = AppIconButton(
      icon: icon,
      isDark: isDark,
      onPressed: onPressed,
      tooltip: tooltip,
      variant: _variantForLegacyColor(color),
      size: sizeToken,
    );

    if (padding == null && isSquare) return btn;

    return SizedBox(
      width: buttonWidth,
      height: buttonHeight,
      child: padding == null ? btn : Padding(padding: padding!, child: btn),
    );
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
        color: color.withOpacity(isDark ? 0.18 : 0.12),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Text(
        text,
        style: AppStyles.bodySmall(isDark).copyWith(
          fontSize: fontSize ?? 12,
          fontWeight: fontWeight ?? FontWeight.w700,
          color: color,
          letterSpacing: letterSpacing,
        ),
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
        color: AppStyles.transparent,
        borderRadius: AppStyles.borderRadiusMediumValue,
        border: Border.all(
          color: color.withOpacity(0.55),
          width: 2,
        ),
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
        color: color.withOpacity(isDark ? 0.14 : 0.10),
        borderRadius: AppStyles.borderRadiusLargeValue,
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 2,
        ),
        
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
