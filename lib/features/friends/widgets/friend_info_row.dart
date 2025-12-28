import 'package:flutter/material.dart';
import '../../../core/theme/app_styles.dart';

/// Строка информации о друге в фэнтезийном стиле
class FriendInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isDark;
  final Color? valueColor;

  const FriendInfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.isDark,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = isDark ? Colors.grey.shade700 : Colors.grey.shade300;
    final iconBgColor = isDark ? Colors.grey.shade800 : Colors.grey.shade100;
    final iconColor = isDark ? Colors.grey.shade300 : Colors.grey.shade700;
    final bgGradient = isDark
        ? [
            Colors.grey.shade800.withOpacity(0.4),
            Colors.grey.shade800.withOpacity(0.6),
          ]
        : [
            Colors.grey.shade100.withOpacity(0.6),
            Colors.grey.shade50.withOpacity(0.8),
          ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: bgGradient,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: borderColor,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.1 : 0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Иконка в декоративном контейнере
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: borderColor,
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              icon,
              size: 24,
              color: iconColor,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: AppStyles.textSecondary(isDark),
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: AppStyles.body(isDark).copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: valueColor ?? AppStyles.text(isDark),
                ),
              ),
            ],
            ),
          ),
        ],
      ),
    );
  }
}
