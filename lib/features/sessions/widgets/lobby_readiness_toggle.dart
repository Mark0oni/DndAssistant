import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';

/// Двухпозиционный переключатель «Готов / Не готов» (сегменты в стиле списка друзей)
class LobbyReadinessToggle extends StatelessWidget {
  final bool isDark;
  final bool isReady;
  final VoidCallback? onSelectReady;
  final VoidCallback? onSelectNotReady;

  const LobbyReadinessToggle({
    super.key,
    required this.isDark,
    required this.isReady,
    required this.onSelectReady,
    required this.onSelectNotReady,
  });

  ButtonStyle _style({required bool selected}) {
    final accent = AppStyles.primaryAccent(isDark);
    return ElevatedButton.styleFrom(
      elevation: 0,
      shadowColor: Colors.transparent,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.smallRadius,
        side: BorderSide(
          color: selected ? accent : AppStyles.textSecondary(isDark).withOpacity(0.35),
          width: selected ? 1.5 : 1,
        ),
      ),
      backgroundColor: selected
          ? accent
          : AppStyles.overlayColor(isDark, isDark ? 0.12 : 0.08),
      foregroundColor: selected ? AppStyles.white : AppStyles.text(isDark),
      disabledBackgroundColor: AppStyles.overlayColor(isDark, isDark ? 0.08 : 0.06),
      disabledForegroundColor: AppStyles.textTertiary(isDark),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = AppStyles.primaryAccent(isDark);
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: onSelectReady,
            icon: Icon(
              Icons.check_circle_outline,
              size: 20,
              color: isReady ? AppStyles.white : accent,
            ),
            label: Text(AppStrings.lobbyReadyButton),
            style: _style(selected: isReady),
          ),
        ),
        AppSpacing.w10,
        Expanded(
          child: ElevatedButton.icon(
            onPressed: onSelectNotReady,
            icon: Icon(
              Icons.remove_circle_outline,
              size: 20,
              color: !isReady ? AppStyles.white : accent,
            ),
            label: Text(AppStrings.lobbyNotReadyButton),
            style: _style(selected: !isReady),
          ),
        ),
      ],
    );
  }
}
