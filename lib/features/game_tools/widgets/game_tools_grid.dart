import 'package:flutter/material.dart';

import '../models/game_tool_definition.dart';
import 'game_tool_card.dart';

class GameToolsGrid extends StatelessWidget {
  final List<GameToolDefinition> tools;
  final bool isDark;
  final void Function(GameToolDefinition tool) onToolTap;

  const GameToolsGrid({
    super.key,
    required this.tools,
    required this.isDark,
    required this.onToolTap,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final crossAxisCount = width >= 900
        ? 4
        : width >= 650
            ? 3
            : 2;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: tools.length,
      itemBuilder: (context, index) {
        final tool = tools[index];
        return GameToolCard(
          tool: tool,
          isDark: isDark,
          onTap: () => onToolTap(tool),
        );
      },
    );
  }
}

