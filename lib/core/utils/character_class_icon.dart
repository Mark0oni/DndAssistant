import 'package:flutter/material.dart';

import '../constants/app_strings.dart';

/// Иконка для класса D&D по строке из листа (русские подписи из [AppStrings] или англ. PHB)
IconData characterClassIcon(String? characterClass) {
  final raw = characterClass?.trim();
  if (raw == null || raw.isEmpty) {
    return Icons.person_outline;
  }
  final normalized = raw.replaceAll(RegExp(r'\s+'), ' ');
  final lower = normalized.toLowerCase();

  bool isRu(String value) => normalized == value;
  bool isEn(String value) => lower == value;

  if (isRu(AppStrings.classBarbarian) || isEn('barbarian')) {
    return Icons.sports_martial_arts;
  }
  if (isRu(AppStrings.classBard) || isEn('bard')) {
    return Icons.music_note;
  }
  if (isRu(AppStrings.classCleric) || isEn('cleric')) {
    return Icons.auto_awesome;
  }
  if (isRu(AppStrings.classDruid) || isEn('druid')) {
    return Icons.park;
  }
  if (isRu(AppStrings.fighterClassDefault) || isEn('fighter')) {
    return Icons.shield_outlined;
  }
  if (isRu(AppStrings.classMonk) || isEn('monk')) {
    return Icons.self_improvement;
  }
  if (isRu(AppStrings.classPaladin) || isEn('paladin')) {
    return Icons.verified_user_outlined;
  }
  if (isRu(AppStrings.classRanger) || isEn('ranger')) {
    return Icons.landscape_outlined;
  }
  if (isRu(AppStrings.classRogue) || isEn('rogue')) {
    return Icons.visibility_off_outlined;
  }
  if (isRu(AppStrings.classSorcerer) || isEn('sorcerer')) {
    return Icons.auto_fix_high;
  }
  if (isRu(AppStrings.classWarlock) || isEn('warlock')) {
    return Icons.whatshot_outlined;
  }
  if (isRu(AppStrings.classWizard) || isEn('wizard')) {
    return Icons.menu_book_outlined;
  }
  if (isRu('Изобретатель') || isEn('artificer')) {
    return Icons.build_circle_outlined;
  }

  return Icons.person_outline;
}
