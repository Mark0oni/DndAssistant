import 'dart:convert';
import 'package:flutter/material.dart';
import '../../../core/theme/app_styles.dart';

/// Виджет аватара пользователя
class AvatarWidget extends StatelessWidget {
  final String? avatarUrl;
  final String username;
  final double radius;
  final bool isMaster;
  final bool isDark;

  const AvatarWidget({
    super.key,
    this.avatarUrl,
    required this.username,
    this.radius = 20,
    this.isMaster = false,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    if (avatarUrl != null && avatarUrl!.isNotEmpty) {
      try {
        final base64Data = avatarUrl!.split(',').length > 1
            ? avatarUrl!.split(',')[1]
            : avatarUrl!;
        return CircleAvatar(
          radius: radius,
          backgroundColor: AppStyles.primary.withOpacity(isDark ? 0.25 : 0.15),
          backgroundImage: MemoryImage(base64Decode(base64Data)),
        );
      } catch (_) {
        // Если ошибка декодирования, показываем fallback
      }
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: AppStyles.primary.withOpacity(isDark ? 0.25 : 0.15),
      child: Text(
        username.isNotEmpty ? username[0].toUpperCase() : '?',
        style: TextStyle(
          color: AppStyles.primary,
          fontWeight: FontWeight.w700,
          fontSize: radius * 0.6,
        ),
      ),
    );
  }
}
