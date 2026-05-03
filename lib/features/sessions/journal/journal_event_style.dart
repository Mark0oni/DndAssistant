import 'package:flutter/material.dart';

import '../../../core/theme/app_styles.dart';

/// Иконка и акцент для категории системного события журнала
({IconData icon, Color accent}) journalEventVisuals(
  String? eventType,
  bool isDark,
) {
  final accent = AppStyles.primaryAccent(isDark);
  switch (eventType) {
    case 'session_started':
      return (icon: Icons.play_circle_outline_rounded, accent: accent);
    case 'session_finished':
      return (icon: Icons.flag_outlined, accent: AppStyles.textSecondary(isDark));
    case 'session_mode_changed':
      return (icon: Icons.swap_horiz_rounded, accent: accent);
    case 'participant_ready_changed':
      return (icon: Icons.how_to_reg_outlined, accent: AppStyles.success(isDark));
    case 'participant_hp_changed':
      return (
          icon: Icons.favorite_border_rounded,
          accent: AppStyles.warning(isDark));
    case 'participant_character_selected':
      return (icon: Icons.person_add_alt_1_outlined, accent: accent);
    case 'participant_character_cleared':
      return (icon: Icons.person_off_outlined, accent: AppStyles.textSecondary(isDark));
    case 'dice_roll':
      return (icon: Icons.casino_outlined, accent: AppStyles.gold(isDark));
    case 'quick_action':
      return (icon: Icons.flash_on_rounded, accent: accent);
    case 'session_action':
      return (icon: Icons.touch_app_outlined, accent: accent);
    case 'player_note':
      return (icon: Icons.edit_note_outlined, accent: AppStyles.info);
    case 'master_note':
      return (icon: Icons.menu_book_outlined, accent: AppStyles.gold(isDark));
    case 'scene_event_note':
      return (icon: Icons.movie_filter_outlined, accent: accent);
    case 'journal_entry_created':
      return (icon: Icons.post_add_outlined, accent: AppStyles.success(isDark));
    default:
      return (icon: Icons.event_note_outlined, accent: accent);
  }
}
