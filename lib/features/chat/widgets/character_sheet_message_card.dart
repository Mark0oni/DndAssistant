import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../domain/models/character/character_model.dart';
import '../../profile/widgets/character_detail_tile.dart';

/// Карточка сообщения с листом персонажа в стиле приложения
class CharacterSheetMessageCard extends StatelessWidget {
  final bool isDark;
  final Map<String, dynamic> character;
  final VoidCallback? onTap;

  const CharacterSheetMessageCard({
    super.key,
    required this.isDark,
    required this.character,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final model = _toCharacter(character);

    return CharacterDetailTile(
      character: model,
      isDark: isDark,
      showMenu: false,
      // Поведение карточки в чате полностью управляется родителем
      onTap: onTap,
    );
  }
}

Character _toCharacter(Map<String, dynamic> map) {
  int _toInt(dynamic v, int fallback) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v.trim()) ?? fallback;
    return fallback;
  }

  return Character(
    id: map['id'] is num ? (map['id'] as num).toInt() : null,
    name: (map['name'] ?? AppStrings.character).toString(),
    level: _toInt(map['level'], 1).clamp(1, 20),
    race: (map['race'] ?? AppStrings.humanRaceDefault).toString(),
    characterClass:
        (map['class'] ?? map['characterClass'] ?? AppStrings.fighterClassDefault)
            .toString(),
    background: (map['background'] ?? AppStrings.dash).toString(),
    alignment: (map['alignment'] ?? AppStrings.dash).toString(),
    abilityScores: const {
      'str': 10,
      'dex': 10,
      'con': 10,
      'int': 10,
      'wis': 10,
      'cha': 10,
    },
    maxHp: _toInt(map['maxHp'], 10),
    currentHp: _toInt(map['currentHp'], _toInt(map['maxHp'], 10)),
    armorClass: _toInt(map['armorClass'], 10),
    speed: _toInt(map['speed'], 30),
  );
}

