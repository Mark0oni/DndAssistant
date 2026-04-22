import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../providers/theme_provider.dart';
import '../data/quickref_entries.dart';
import '../widgets/game_tool_scaffold.dart';

class QuickRefToolScreen extends StatefulWidget {
  const QuickRefToolScreen({super.key});

  @override
  State<QuickRefToolScreen> createState() => _QuickRefToolScreenState();
}

class _QuickRefToolScreenState extends State<QuickRefToolScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    final textTheme = Theme.of(context).textTheme;
    final query = _controller.text.trim().toLowerCase();

    final items = QuickRefEntries.all.where((e) {
      if (query.isEmpty) return true;
      final hay = '${e.title}\n${e.body}\n${e.tags.join(' ')}'.toLowerCase();
      return hay.contains(query);
    }).toList(growable: false);

    return GameToolScaffold(
      title: 'Быстрые правила',
      body: SingleChildScrollView(
        padding: AppStyles.paddingScreen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSurface(
              isDark: isDark,
              variant: AppSurfaceVariant.card,
              padding: AppSpacing.all14,
              child: TextField(
                controller: _controller,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Поиск (например: укрытие, концентрация)…',
                  prefixIcon: const Icon(Icons.search),
                  border: InputBorder.none,
                ),
              ),
            ),
            AppSpacing.gap12,
            if (items.isEmpty)
              AppSurface(
                isDark: isDark,
                variant: AppSurfaceVariant.card,
                padding: AppSpacing.all18,
                child: Text(
                  'Ничего не найдено. Попробуй другой запрос.',
                  style: textTheme.bodyLarge?.copyWith(
                    color: AppStyles.text(isDark),
                  ),
                  textAlign: TextAlign.center,
                ),
              )
            else
              ...items.map(
                (e) => Padding(
                  padding: AppSpacing.padBottom12,
                  child: AppSurface(
                    isDark: isDark,
                    variant: AppSurfaceVariant.card,
                    padding: AppSpacing.all6,
                    child: Theme(
                      data: Theme.of(context).copyWith(
                        dividerColor: Colors.transparent,
                      ),
                      child: ExpansionTile(
                        title: Text(
                          e.title,
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: AppStyles.text(isDark),
                          ),
                        ),
                        childrenPadding: AppSpacing.expansionTileChildrenPadding,
                        children: [
                          Text(
                            e.body,
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppStyles.text(isDark),
                              height: 1.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

