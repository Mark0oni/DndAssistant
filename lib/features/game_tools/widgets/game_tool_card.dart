import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/auto_fit_text.dart';
import '../../../core/widgets/app_surface.dart';
import '../models/game_tool_definition.dart';

class GameToolCard extends StatelessWidget {
  final GameToolDefinition tool;
  final bool isDark;
  final VoidCallback onTap;

  const GameToolCard({
    super.key,
    required this.tool,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final secondary = AppStyles.textSecondary(isDark);
    final textTheme = Theme.of(context).textTheme;

    return AspectRatio(
      aspectRatio: 1,
      child: AppSurface(
        isDark: isDark,
        variant: AppSurfaceVariant.card,
        padding: AppStyles.paddingMedium,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: AppSpacing.all14,
              decoration: BoxDecoration(
                color: AppStyles.primaryAccent(isDark)
                    .withOpacity(isDark ? 0.20 : 0.14),
                borderRadius: AppStyles.borderRadiusMediumValue,
                border: Border.all(
                  color: AppStyles.primaryAccent(isDark)
                      .withOpacity(isDark ? 0.45 : 0.35),
                  width: 1.5,
                ),
                // Свечение/тень — только на плашке с иконкой (как в справочнике).
                
              ),
              child: Icon(
                tool.icon,
                size: 30,
                color: AppStyles.primaryAccent(isDark),
              ),
            ),
            AppSpacing.gap12,
            AutoFitText(
              tool.title,
              maxLines: 2,
              minFontSize: 12,
              overflow: TextOverflow.clip,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w900,
                height: 1.1,
                color: AppStyles.text(isDark),
              ),
            ),
            AppSpacing.gap6,
            Expanded(
              child: AutoFitText(
                tool.subtitle,
                maxLines: 3,
                minFontSize: 10,
                overflow: TextOverflow.clip,
                style: textTheme.bodySmall?.copyWith(
                  color: secondary,
                  height: 1.25,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
