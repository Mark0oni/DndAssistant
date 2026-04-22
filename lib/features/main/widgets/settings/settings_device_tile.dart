import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_styles.dart';

class SettingsDeviceTile extends StatelessWidget {
  final bool isDark;
  final dynamic item;
  final bool isCurrent;
  final void Function(String id) onLogout;

  const SettingsDeviceTile({
    super.key,
    required this.isDark,
    required this.item,
    required this.isCurrent,
    required this.onLogout,
  });

  static String _shortId(String id) {
    if (id.length <= 12) return id;
    return '${id.substring(0, 8)}…${id.substring(id.length - 4)}';
  }

  static DateTime? _parseDate(dynamic v) {
    if (v is String) {
      try {
        return DateTime.parse(v).toLocal();
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  static IconData _iconForUserAgent(String? ua) {
    final s = (ua ?? '').toLowerCase();
    if (s.contains('iphone') || s.contains('ios') || s.contains('ipad')) {
      return Icons.phone_iphone;
    }
    if (s.contains('android')) return Icons.android;
    if (s.contains('mac os') || s.contains('macos')) return Icons.laptop_mac;
    if (s.contains('windows')) return Icons.laptop_windows;
    return Icons.devices;
  }

  static String _titleForUserAgent(String? ua) {
    final s = (ua ?? '').trim();
    if (s.isEmpty) return AppStrings.deviceUnknown;
    if (s.length > 44) return '${s.substring(0, 44)}…';
    return s;
  }

  @override
  Widget build(BuildContext context) {
    final id = (item is Map ? item['id'] : null)?.toString() ?? '';
    final userAgent = (item is Map ? item['user_agent'] : null)?.toString();
    final ip = (item is Map ? item['ip'] : null)?.toString();
    final lastUsed = _parseDate(item is Map ? item['last_used_at'] : null) ??
        _parseDate(item is Map ? item['created_at'] : null);

    final subtitleParts = <String>[];
    if (lastUsed != null) {
      subtitleParts.add(DateFormat('dd.MM.yyyy HH:mm').format(lastUsed));
    }
    if (ip != null && ip.isNotEmpty) subtitleParts.add(ip);
    final subtitle =
        subtitleParts.isEmpty ? _shortId(id) : subtitleParts.join(' • ');

    return Container(
      padding: AppSpacing.symmetricH14V12,
      decoration: BoxDecoration(
        color: AppStyles.card(isDark).withOpacity(0.55),
        borderRadius: AppRadii.mediumRadius,
        border: Border.all(
          color: AppStyles.primaryAccent(isDark).withOpacity(isCurrent ? 0.35 : 0.18),
          width: isCurrent ? 1.6 : 1.0,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: AppSpacing.all10,
            decoration: BoxDecoration(
              color: AppStyles.sectionLeadIconBackground(isDark),
              borderRadius: AppRadii.smallRadius,
              border: Border.all(
                color: AppStyles.sectionLeadIconBorder(isDark),
              ),
            ),
            child: Icon(
              _iconForUserAgent(userAgent),
              size: 22,
              color: AppStyles.sectionLeadIconTint(isDark),
            ),
          ),
          AppSpacing.w12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _titleForUserAgent(userAgent),
                  style: AppStyles.body(isDark).copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (isCurrent) ...[
                  AppSpacing.gap6,
                  Container(
                    padding: AppSpacing.pillBadgeTight,
                    decoration: BoxDecoration(
                      color: AppStyles.sectionLeadIconBackground(isDark),
                      borderRadius: AppRadii.pillRadius,
                      border: Border.all(
                        color: AppStyles.sectionLeadIconBorder(isDark),
                      ),
                    ),
                    child: Text(
                      AppStrings.deviceCurrent,
                      style: AppStyles.bodySecondary(isDark).copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppStyles.text(isDark),
                      ),
                    ),
                  ),
                ],
                AppSpacing.gap4,
                Text(
                  subtitle,
                  style: AppStyles.bodySecondary(isDark).copyWith(fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          AppSpacing.w8,
          IconButton(
            onPressed: id.isEmpty ? null : () => onLogout(id),
            icon: Icon(Icons.logout, color: AppStyles.sectionLeadIconTint(isDark)),
            tooltip: AppStrings.deviceLogout,
          ),
        ],
      ),
    );
  }
}
