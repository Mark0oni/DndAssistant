import 'package:flutter/material.dart';
import '../theme/app_styles.dart';
import 'fantasy_decorations.dart';

/// Виджет для отображения пустого состояния в фэнтезийном стиле
class EmptyState extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String title;
  final String? subtitle;
  final Widget? action;
  final bool isDark;
  final EdgeInsets? padding;

  const EmptyState({
    super.key,
    required this.icon,
    this.iconColor,
    required this.title,
    this.subtitle,
    this.action,
    required this.isDark,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: padding ?? const EdgeInsets.all(24),
        child: FantasyCard(
          isDark: isDark,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Декоративный контейнер для иконки с эффектом ткани
              ClipPath(
                clipper: FabricClipper(),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppStyles.primary.withOpacity(isDark ? 0.25 : 0.2),
                        AppStyles.primary.withOpacity(isDark ? 0.18 : 0.15),
                        AppStyles.primary.withOpacity(isDark ? 0.25 : 0.2),
                      ],
                      stops: const [0.0, 0.5, 1.0],
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppStyles.primary.withOpacity(0.25),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: AppStyles.primary.withOpacity(0.3),
                          width: 1.5,
                        ),
                      ),
                    ),
                    child: Icon(
                      icon,
                      size: 72,
                      color: iconColor ?? AppStyles.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              // Заголовок с декоративными элементами
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomPaint(
                    size: const Size(20, 30),
                    painter: OrnamentPainter(
                      color: AppStyles.primary.withOpacity(0.4),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: AppStyles.titleMedium(isDark).copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: AppStyles.primary,
                        shadows: [
                          Shadow(
                            color: AppStyles.primary.withOpacity(0.4),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                      softWrap: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  CustomPaint(
                    size: const Size(20, 30),
                    painter: OrnamentPainter(
                      color: AppStyles.primary.withOpacity(0.4),
                    ),
                  ),
                ],
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    subtitle!,
                    style: AppStyles.bodySmall(isDark).copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppStyles.textSecondary(isDark),
                    ),
                    textAlign: TextAlign.center,
                    softWrap: true,
                  ),
                ),
              ],
              if (action != null) ...[
                const SizedBox(height: 32),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
