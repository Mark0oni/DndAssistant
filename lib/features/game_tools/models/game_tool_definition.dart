import 'package:flutter/material.dart';

enum GameToolAudience {
  all,
  masterOnly,
  playerOnly,
}

typedef GameToolScreenBuilder = Widget Function();

@immutable
class GameToolDefinition {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final GameToolAudience audience;
  final String? badgeText;
  final GameToolScreenBuilder buildScreen;

  const GameToolDefinition({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.audience,
    required this.buildScreen,
    this.badgeText,
  });
}

