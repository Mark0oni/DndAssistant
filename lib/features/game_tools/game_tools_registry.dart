import 'package:flutter/material.dart';

import 'models/game_tool_definition.dart';

// Экраны инструментов (реализованы в соответствующих фичах).
import '../sessions/screens/sessions_tool_screen.dart';
import '../dice/screens/dice_tool_screen.dart';
import '../reference/screens/spells_tool_screen.dart';
import '../reference/screens/conditions_tool_screen.dart';
import 'screens/quickref_tool_screen.dart';
import '../sessions/screens/combat_tracker_screen.dart';

class GameToolsRegistry {
  static List<GameToolDefinition> all() {
    return const [
      GameToolDefinition(
        id: 'sessions',
        title: 'Сессии',
        subtitle: 'Кампания, приключения, вход по коду',
        icon: Icons.auto_stories,
        audience: GameToolAudience.all,
        buildScreen: SessionsToolScreen.new,
      ),
      GameToolDefinition(
        id: 'dice',
        title: 'Кости',
        subtitle: 'Броски кубиков',
        icon: Icons.casino,
        audience: GameToolAudience.all,
        buildScreen: DiceToolScreen.new,
      ),
      GameToolDefinition(
        id: 'combat',
        title: 'Трекер боя',
        subtitle: 'Инициатива, ход, раунд, HP',
        icon: Icons.sports_mma,
        audience: GameToolAudience.all,
        buildScreen: CombatTrackerScreen.new,
      ),
      GameToolDefinition(
        id: 'spells',
        title: 'Заклинания',
        subtitle: 'Поиск и детали',
        icon: Icons.auto_fix_high,
        audience: GameToolAudience.all,
        buildScreen: SpellsToolScreen.new,
      ),
      GameToolDefinition(
        id: 'conditions',
        title: 'Условия',
        subtitle: 'Blinded, Grappled и т.д.',
        icon: Icons.warning_amber_rounded,
        audience: GameToolAudience.all,
        buildScreen: ConditionsToolScreen.new,
      ),
      GameToolDefinition(
        id: 'quickref',
        title: 'Быстрые правила',
        subtitle: 'Короткие ответы под рукой',
        icon: Icons.menu_book,
        audience: GameToolAudience.all,
        buildScreen: QuickRefToolScreen.new,
      ),
    ];
  }
}

