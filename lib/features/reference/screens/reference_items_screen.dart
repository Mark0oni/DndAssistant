import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/reference_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../core/theme/app_accent_scope.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_widget.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/reference_constants.dart';
import '../../../router/app_router.dart';
import '../../../domain/reference/reference_list_sort_mode.dart';
import '../widgets/reference_item_tile.dart';
import '../widgets/reference_filters_widget.dart';
import '../widgets/detail/reference_detail_shared.dart';
import '../../../core/widgets/marquee_text.dart';
import '../../../core/widgets/scroll_to_top_button.dart';

/// Экран со списком элементов категории справочника
class ReferenceItemsScreen extends StatefulWidget {
  final String categoryId;

  const ReferenceItemsScreen({
    super.key,
    required this.categoryId,
  });

  @override
  State<ReferenceItemsScreen> createState() => _ReferenceItemsScreenState();
}

class _ReferenceItemsScreenState extends State<ReferenceItemsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _showSearchAndFilters = true;
  static const double _filtersShowThreshold = 6;
  static const double _filtersHideThreshold = 36;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ReferenceProvider>();

      // Если категория изменилась, сбрасываем фильтры и поиск в провайдере
      // При следующей загрузке категории список элементов будет очищен в провайдере
      if (provider.currentCategoryId != null &&
          provider.currentCategoryId != widget.categoryId) {
        provider.clearFilters();
        _searchController.clear();
      }

      // Инициализируем поиск из провайдера только если категория совпадает
      if (provider.currentCategoryId == widget.categoryId &&
          provider.searchQuery.isNotEmpty) {
        _searchController.text = provider.searchQuery;
      }

      // Загружаем категории если их нет
      if (provider.categories.isEmpty) {
        provider.loadCategories().then((_) {
          provider.loadCategoryItems(categoryId: widget.categoryId);
        });
      } else {
        // Всегда загружаем элементы, даже если категория совпадает
        // (для обновления данных при возврате на экран)
        provider.loadCategoryItems(categoryId: widget.categoryId);
      }
    });

    // Слушатель прокрутки для подгрузки следующих страниц списка
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final pixels = _scrollController.position.pixels;
    final shouldShow = _showSearchAndFilters
        ? pixels <= _filtersHideThreshold
        : pixels <= _filtersShowThreshold;
    if (shouldShow != _showSearchAndFilters) {
      setState(() {
        _showSearchAndFilters = shouldShow;
      });
    }

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.9) {
      final provider = context.read<ReferenceProvider>();
      if (provider.hasNextPage && !provider.isLoading) {
        provider.loadNextPage();
      }
    }
  }

  void _handleSearchChanged(String query) {
    context.read<ReferenceProvider>().searchItems(query);
  }

  void _handleFiltersChanged(Map<String, dynamic> filters) {
    // Обновляем фильтры напрямую в провайдере
    context.read<ReferenceProvider>().setFilters(filters);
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

    // Получаем название категории безопасно, даже если категории еще не загружены
    final category = provider.categories
            .where((cat) => cat.id == widget.categoryId)
            .isNotEmpty
        ? provider.categories.firstWhere((cat) => cat.id == widget.categoryId)
        : null;

    return Scaffold(
      appBar: AppBar(
        title: MarqueeText(text: category?.name ?? AppStrings.reference),
        iconTheme: IconThemeData(color: appBarIconColor, size: 24),
        actionsIconTheme: IconThemeData(color: appBarIconColor),
        actions: [
          if (provider.currentCategoryId == widget.categoryId &&
              widget.categoryId != ReferenceConstants.categoryFavorites)
            PopupMenuButton<ReferenceListSortMode>(
              tooltip: AppStrings.referenceSortMenuTooltip,
              icon: Icon(Icons.sort_rounded, color: appBarIconColor),
              onSelected: (mode) =>
                  context.read<ReferenceProvider>().setSortMode(mode),
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: ReferenceListSortMode.defaultOrder,
                  child: Text(AppStrings.referenceSortDefault),
                ),
                PopupMenuItem(
                  value: ReferenceListSortMode.nameAsc,
                  child: Text(AppStrings.referenceSortName),
                ),
                if (widget.categoryId == ReferenceConstants.categorySpells)
                  PopupMenuItem(
                    value: ReferenceListSortMode.spellLevelAsc,
                    child: Text(AppStrings.referenceSortSpellLevel),
                  ),
                if (widget.categoryId ==
                    ReferenceConstants.categoryBeginnerRules)
                  PopupMenuItem(
                    value: ReferenceListSortMode.beginnerLearningOrder,
                    child: Text(AppStrings.referenceSortLearningOrder),
                  ),
              ],
            ),
          if (provider.currentCategoryId == widget.categoryId &&
              (provider.searchQuery.isNotEmpty || provider.filters.isNotEmpty))
            IconButton(
              tooltip: AppStrings.clear,
              icon: const Icon(Icons.filter_alt_off_outlined),
              onPressed: () {
                _searchController.clear();
                final ref = context.read<ReferenceProvider>();
                ref.clearFilters();
                ref.searchItems('');
                setState(() {});
              },
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            ClipRect(
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeInOutCubic,
                alignment: Alignment.topCenter,
                heightFactor: _showSearchAndFilters ? 1 : 0,
                child: Padding(
                  padding: AppStyles.paddingScreen,
                  child: ReferenceFiltersWidget(
                    isDark: isDark,
                    searchQuery: _searchController.text,
                    // Используем фильтры из провайдера только если категория совпадает
                    filters: provider.currentCategoryId == widget.categoryId
                        ? provider.filters
                        : <String, dynamic>{},
                    onSearchChanged: _handleSearchChanged,
                    onFiltersChanged: _handleFiltersChanged,
                    categoryId: widget.categoryId,
                    searchController: _searchController,
                  ),
                ),
              ),
            ),
            // Список элементов
            Expanded(
              child: _buildItemsList(
                provider,
                isDark,
                category?.name ?? AppStrings.reference,
                categoryAccent,
              ),
            ),
          ],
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

  Widget _buildItemsList(
    ReferenceProvider provider,
    bool isDark,
    String categoryName,
    Color categoryAccent,
  ) {
    // Показываем загрузку, если:
    // 1. Загружается и список пуст (начальная загрузка)
    // 2. Категория не совпадает с текущей (переход на новую категорию)
    final isInitialLoad = (provider.isInitialLoading || provider.isLoading) &&
        provider.currentItems.isEmpty;
    final isCategoryMismatch = provider.currentCategoryId != widget.categoryId;

    if (isInitialLoad || isCategoryMismatch) {
      return const LoadingWidget();
    }

    if (provider.hasError && provider.currentItems.isEmpty) {
      return ErrorDisplayWidget(
        message: provider.error ?? AppStrings.error,
        onRetry: () =>
            provider.loadCategoryItems(categoryId: widget.categoryId),
        isDark: isDark,
      );
    }

    if (provider.currentItems.isEmpty) {
      if (widget.categoryId == ReferenceConstants.categoryFavorites) {
        return EmptyState(
          icon: Icons.star_border,
          accentColor: categoryAccent,
          iconColor: categoryAccent,
          title: AppStrings.referenceFavoritesEmptyTitle,
          isDark: isDark,
        );
      }

      // Проверяем, может быть это офлайн режим
      if (provider.hasError &&
          (provider.error?.contains(AppStrings.internetKeyword) == true ||
              provider.error?.contains('network') == true ||
              provider.error?.contains('SocketException') == true)) {
        return EmptyState(
          icon: Icons.wifi_off,
          accentColor: categoryAccent,
          iconColor: categoryAccent,
          title: AppStrings.referenceOfflineEmptyTitle,
          isDark: isDark,
        );
      }

      return EmptyState(
        icon: Icons.search_off,
        accentColor: categoryAccent,
        iconColor: categoryAccent,
        title: AppStrings.referenceItemsEmptyTitle,
        isDark: isDark,
      );
    }

    final showPaginationLoader =
        (provider.isPaginating || provider.isLoading) &&
            provider.currentItems.isNotEmpty;
    final showAllLoadedFooter =
        !provider.hasNextPage && provider.currentItems.isNotEmpty;
    final footerCount = (showPaginationLoader || showAllLoadedFooter) ? 1 : 0;
    final totalCount = provider.currentItems.length + footerCount;

    return Scrollbar(
      controller: _scrollController,
      child: ListView.builder(
        controller: _scrollController,
        padding: AppStyles.paddingScreen.copyWith(top: 8),
        cacheExtent: 1200,
        itemCount: totalCount,
        itemBuilder: (context, index) {
        if (index < provider.currentItems.length) {
          final item = provider.currentItems[index];
          return RepaintBoundary(
            child: ReferenceItemTile(
              item: item,
              isDark: isDark,
              categoryId: widget.categoryId,
              onTap: () {
                final targetCategoryId =
                    widget.categoryId == ReferenceConstants.categoryFavorites
                        ? (item.data['__categoryId']?.toString() ??
                            ReferenceConstants.categoryFavorites)
                        : widget.categoryId;

                Navigator.pushNamed(
                  context,
                  AppRouter.referenceItem,
                  arguments: {
                    'categoryId': targetCategoryId,
                    'itemId': item.id,
                  },
                );
              },
            ),
          );
        }

        if (showPaginationLoader) {
          return const Padding(
            padding: AppStyles.paddingMedium,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        return Padding(
          padding: AppStyles.paddingMedium,
          child: Text(
            AppStrings.referenceAllItemsLoaded,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppStyles.textSecondary(isDark),
                ),
          ),
        );
      },
      ),
    );
  }
}
