import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/reference_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../domain/models/reference/reference_item_model.dart';
import '../../../core/theme/app_accent_scope.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/error_widget.dart';
import '../../../core/widgets/section_toolbar.dart';
import '../../../core/widgets/favorite_star_button.dart';
import '../../../core/widgets/marquee_text.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/reference_constants.dart';
import '../widgets/reference_detail_sections.dart';
import '../widgets/detail/reference_detail_shared.dart';
import '../presentation/reference_detail_overview_block.dart';
import '../presentation/reference_item_list_summary.dart';
import '../../../core/widgets/scroll_to_top_button.dart';

/// Экран деталей элемента справочника
class ReferenceItemDetailScreen extends StatefulWidget {
  final String categoryId;
  final String itemId;

  const ReferenceItemDetailScreen({
    super.key,
    required this.categoryId,
    required this.itemId,
  });

  @override
  State<ReferenceItemDetailScreen> createState() =>
      _ReferenceItemDetailScreenState();
}

class _ReferenceItemDetailScreenState extends State<ReferenceItemDetailScreen> {
  ReferenceItem? _cachedItem;
  bool _isLoading = true;
  bool _isLoadingItem = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadItemIfNeeded();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  ReferenceItem? _findItemInProviderList(ReferenceProvider provider) {
    if (provider.currentItems.isEmpty) return null;

    if (provider.currentCategoryId == widget.categoryId) {
      return provider.currentItems
          .where((i) => i.id == widget.itemId)
          .firstOrNull;
    }

    final fromFavorites = provider.currentItems.where((i) {
      if (i.id != widget.itemId) return false;
      final itemCategory = i.data['__categoryId']?.toString();
      return itemCategory == widget.categoryId;
    }).firstOrNull;

    return fromFavorites;
  }

  Future<void> _loadItemIfNeeded() async {
    if (_isLoadingItem) {
      return;
    }

    _isLoadingItem = true;

    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }

    final provider = context.read<ReferenceProvider>();
    final itemInList = _findItemInProviderList(provider);
    if (mounted && itemInList != null) {
      setState(() {
        _cachedItem = itemInList;
        _isLoading = false;
      });
    }

    final translatedItem = await provider
        .getItemById(widget.categoryId, widget.itemId, seedItem: itemInList);

    if (mounted) {
      final nextItem = translatedItem ?? _cachedItem;
      setState(() {
        _cachedItem = nextItem;
        _isLoading = false;
      });
    }

    _isLoadingItem = false;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    final provider = context.watch<ReferenceProvider>();
    final categoryAccent =
        ReferenceDetailShared.categoryStyle(widget.categoryId, isDark).accent;
    final appBarIconColor = AppStyles.appBarIconForeground(
      isDark,
      categoryAccent,
      useTintedIconsInDark: true,
    );
    final item = _cachedItem;

    if (_isLoading && item == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(AppStrings.referenceLoading),
          iconTheme: IconThemeData(color: appBarIconColor, size: 24),
        ),
        body: const LoadingWidget(),
      );
    }

    if (item == null) {
      final isOffline = provider.hasError &&
          (provider.error?.contains(AppStrings.internetKeyword) == true ||
              provider.error?.contains('network') == true ||
              provider.error?.contains('SocketException') == true);

      return Scaffold(
        appBar: AppBar(
          title: const Text(AppStrings.referenceError),
          iconTheme: IconThemeData(color: appBarIconColor, size: 24),
        ),
        body: ErrorDisplayWidget(
          message: isOffline
              ? AppStrings.referenceItemNotFoundOffline
              : AppStrings.referenceItemNotFound,
          onRetry: () => _loadItemIfNeeded(),
          isDark: isDark,
        ),
      );
    }

    final isTranslating = provider.isTranslating(widget.itemId);
    final isFavorite = provider.isFavorite(widget.categoryId, widget.itemId);

    return Scaffold(
      appBar: AppBar(
        title: MarqueeText(
          text: item.name,
          velocityPixelsPerSecond: 12,
        ),
        iconTheme: IconThemeData(color: appBarIconColor, size: 24),
        actionsIconTheme: IconThemeData(color: appBarIconColor),
        actions: [
          Padding(
            padding: AppSpacing.padTrailing12,
            child: Center(
              child: FavoriteStarButton(
                isFavorite: isFavorite,
                onTap: () async {
                  await context.read<ReferenceProvider>().toggleFavoriteForItem(
                        categoryId: widget.categoryId,
                        item: item,
                      );
                },
              ),
            ),
          ),
        ],
        bottom: isTranslating
            ? PreferredSize(
                preferredSize: const Size.fromHeight(2),
                child: LinearProgressIndicator(
                  minHeight: 2,
                  color: AppStyles.appBarProgressColor(isDark),
                  backgroundColor: AppStyles.appBarProgressTrackColor(isDark),
                ),
              )
            : null,
      ),
      body: SafeArea(
        child: Scrollbar(
          controller: _scrollController,
          child: SingleChildScrollView(
            controller: _scrollController,
            padding: AppStyles.paddingScreen,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              ReferenceDetailOverviewBlock(
                item: item,
                categoryId: widget.categoryId,
                isDark: isDark,
              ),
              if (item.description.isNotEmpty &&
                  !_isRedundantDescription(item) &&
                  !(widget.categoryId == ReferenceConstants.categoryConditions &&
                      item.data['effects'] is List &&
                      (item.data['effects'] as List).isNotEmpty)) ...[
                SectionToolbar(
                  title: AppStrings.referenceSectionDescriptionTitle,
                  subtitle: AppStrings.referenceSectionDescriptionSubtitle,
                  icon: Icons.description,
                  isDark: isDark,
                  accentColor: categoryAccent,
                ),
                AppStyles.spacingSmall,
                ReferenceDetailShared.buildTextCard(
                  context,
                  item.description,
                  isDark,
                  accentColor: ReferenceDetailShared.categoryStyle(
                    widget.categoryId,
                    isDark,
                  ).accent,
                ),
                AppStyles.spacingMedium,
              ],
              ...ReferenceDetailSections.buildDataSections(
                context,
                item,
                isDark,
                widget.categoryId,
              ),
            ],
            ),
          ),
        ),
      ),
      floatingActionButton: AppAccentScope(
        enabled: true,
        accentColor: categoryAccent,
        child: ScrollToTopButton(
          controller: _scrollController,
          isDark: isDark,
        ),
      ),
    );
  }

  bool _isRedundantDescription(ReferenceItem item) {
    final summary =
        ReferenceItemListSummary.subtitleLine(item, widget.categoryId)?.trim();
    final description = item.description.trim();
    if (description.isEmpty) return true;

    if (summary != null &&
        summary.isNotEmpty &&
        _normalizeCompare(description) == _normalizeCompare(summary)) {
      return true;
    }

    if (widget.categoryId == ReferenceConstants.categoryMonsters) {
      final hasMonsterRuleSections =
          _hasNonEmptyList(item.data['specialAbilities']) ||
          _hasNonEmptyList(item.data['actions']) ||
          _hasNonEmptyList(item.data['bonusActions']) ||
          _hasNonEmptyList(item.data['reactions']) ||
          _hasNonEmptyList(item.data['legendaryActions']);
      if (hasMonsterRuleSections) {
        // Для монстров основной контент показывается в профильных секциях
        // ("Черты", "Действия" и т.д.). Description чаще всего дублирует
        // один из этих блоков (особенно после перевода), поэтому скрываем его
        return true;
      }

      // Для монстров описание часто дублирует первый пункт "Черты и особенности"
      if (_matchesAnyListEntry(description, item.data['specialAbilities'])) {
        return true;
      }
      if (_matchesAnyListEntry(description, item.data['actions'])) {
        return true;
      }
      if (_matchesAnyListEntry(description, item.data['bonusActions'])) {
        return true;
      }
      if (_matchesAnyListEntry(description, item.data['reactions'])) {
        return true;
      }
      if (_matchesAnyListEntry(description, item.data['legendaryActions'])) {
        return true;
      }
    }

    if (widget.categoryId == ReferenceConstants.categoryBeginnerRules) {
      final type = item.data['type']?.toString();
      if (type == 'beginner_rule') {
        final sectionsRaw = item.data['sections'];
        if (sectionsRaw is List) {
          for (final raw in sectionsRaw) {
            if (raw is! Map) continue;
            final body = raw['body']?.toString().trim() ?? '';
            if (body.isEmpty) continue;
            if (_normalizeCompare(description) == _normalizeCompare(body)) {
              return true;
            }
          }
        }
      }
    }

    return false;
  }

  bool _matchesAnyListEntry(String description, dynamic listValue) {
    if (listValue is! List || listValue.isEmpty) return false;
    final normalizedDescription = _normalizeCompare(description);
    for (final entry in listValue) {
      final text = entry.toString().trim();
      if (text.isEmpty) continue;
      final normalizedEntry = _normalizeCompare(text);
      if (normalizedEntry.isEmpty) continue;
      if (normalizedDescription == normalizedEntry ||
          normalizedDescription.contains(normalizedEntry) ||
          normalizedEntry.contains(normalizedDescription)) {
        return true;
      }

      // Частый кейс: в description лежит только начало длинной черты
      final isDescriptionShorter =
          normalizedDescription.length <= normalizedEntry.length;
      final shorter =
          isDescriptionShorter ? normalizedDescription : normalizedEntry;
      final longer =
          isDescriptionShorter ? normalizedEntry : normalizedDescription;
      if (shorter.length >= 32 && longer.startsWith(shorter)) {
        return true;
      }
    }
    return false;
  }

  bool _hasNonEmptyList(dynamic value) {
    return value is List && value.any((e) => e.toString().trim().isNotEmpty);
  }

  String _normalizeCompare(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\u0400-\u04ff\s]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
