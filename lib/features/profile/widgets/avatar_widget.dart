import 'dart:convert';
import 'package:flutter/material.dart';
import '../../../core/theme/app_styles.dart';

/// Виджет аватара пользователя или персонажа (base64 / data URL или сеть)
class AvatarWidget extends StatelessWidget {
  final String? avatarUrl;
  final String username;
  final double radius;
  final bool isMaster;
  final bool isDark;

  /// Если нет изображения или оно не загрузилось — показать эту иконку вместо буквы из [username]
  final IconData? placeholderIcon;

  const AvatarWidget({
    super.key,
    this.avatarUrl,
    required this.username,
    this.radius = 20,
    this.isMaster = false,
    required this.isDark,
    this.placeholderIcon,
  });

  Color get _mutedPrimary =>
      AppStyles.primaryAccent(isDark).withValues(alpha: isDark ? 0.25 : 0.15);

  Widget _fallbackContent(BuildContext context) {
    final icon = placeholderIcon;
    if (icon != null) {
      return Icon(
        icon,
        size: radius * 1.05,
        color: AppStyles.primaryAccent(isDark),
      );
    }
    return Text(
      username.isNotEmpty ? username[0].toUpperCase() : '?',
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppStyles.primaryAccent(isDark),
            fontWeight: FontWeight.w700,
            fontSize: radius * 0.6,
          ),
    );
  }

  Widget _circleShell({Widget? child, ImageProvider? image}) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: _mutedPrimary,
      backgroundImage: image,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final raw = avatarUrl?.trim();
    if (raw == null || raw.isEmpty) {
      return _circleShell(child: _fallbackContent(context));
    }

    final lower = raw.toLowerCase();
    if (lower.startsWith('http://') || lower.startsWith('https://')) {
      final side = radius * 2;
      return _circleShell(
        child: ClipOval(
          child: SizedBox(
            width: side,
            height: side,
            child: Image.network(
              raw,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, __, ___) =>
                  Center(child: _fallbackContent(context)),
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Center(
                  child: SizedBox(
                    width: radius,
                    height: radius,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppStyles.primaryAccent(isDark).withValues(alpha: 0.6),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );
    }

    try {
      final base64Data =
          raw.split(',').length > 1 ? raw.split(',')[1] : raw;
      return _circleShell(
        image: MemoryImage(base64Decode(base64Data)),
      );
    } catch (_) {
      return _circleShell(child: _fallbackContent(context));
    }
  }
}
