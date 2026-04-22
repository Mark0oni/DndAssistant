import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/reference_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_widget.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/reference_constants.dart';
import '../../../router/app_router.dart';
import '../widgets/reference_item_tile.dart';
import '../widgets/reference_filters_widget.dart';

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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ReferenceProvider>();

      // Если категория изменилась, сбрасываем фильтры и поиск в провайдере
      // loadCategoryItems автоматически очистит элементы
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

    // Добавляем слушатель скролла для infinite scroll
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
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

    // Получаем название категории безопасно, даже если категории еще не загружены.
    final category = provider.categories.where((cat) => cat.id == widget.categoryId).isNotEmpty
        ? provider.categories.firstWhere((cat) => cat.id == widget.categoryId)
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(category?.name ?? AppStrings.reference),
        actions: [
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
            // Фильтры и поиск
            Padding(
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
            // Список элементов
            Expanded(
              child: _buildItemsList(
                provider,
                isDark,
                category?.name ?? AppStrings.reference,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsList(
      ReferenceProvider provider, bool isDark, String categoryName) {
    // Показываем загрузку, если:
    // 1. Загружается и список пуст (начальная загрузка)
    // 2. Категория не совпадает с текущей (переход на новую категорию)
    final isInitialLoad =
        (provider.isInitialLoading || provider.isLoading) &&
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
          accentColor: AppStyles.bronze,
          iconColor: AppStyles.bronze,
          title: AppStrings.referenceFavoritesEmptyTitle,
          subtitle: AppStrings.referenceFavoritesEmptySubtitle,
          isDark: isDark,
        );
      }

      // Проверяем, может быть это офлайн режим
      if (provider.hasError &&
          (provider.error?.contains('интернет') == true ||
              provider.error?.contains('network') == true ||
              provider.error?.contains('SocketException') == true)) {
        return EmptyState(
          icon: Icons.wifi_off,
          title: AppStrings.noInternetConnection,
          subtitle: AppStrings.referenceOfflineBrowseHint,
          isDark: isDark,
        );
      }

      return EmptyState(
        icon: Icons.search_off,
        title: AppStrings.nothingFound,
        subtitle: AppStrings.referenceSearchAdjustHint,
        isDark: isDark,
      );
    }

    return SingleChildScrollView(
      controller: _scrollController,
      padding: AppStyles.paddingScreen.copyWith(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...provider.currentItems.map((item) {
            return ReferenceItemTile(
              item: item,
              isDark: isDark,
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
            );
          }),
          // Индикатор загрузки следующей страницы
          if ((provider.isPaginating || provider.isLoading) &&
              provider.currentItems.isNotEmpty)
            const Padding(
              padding: AppStyles.paddingMedium,
              child: Center(
                child: CircularProgressIndicator(),
              ),
            ),
          if (!provider.hasNextPage && provider.currentItems.isNotEmpty)
            Padding(
              padding: AppStyles.paddingMedium,
              child: Text(
                AppStrings.referenceAllItemsLoaded,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppStyles.textSecondary(isDark),
                    ),
              ),
            ),
        ],
      ),
    );
  }
}
