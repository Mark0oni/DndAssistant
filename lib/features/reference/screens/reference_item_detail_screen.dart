import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/reference_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../domain/models/reference/reference_item_model.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/fantasy_decorations.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/error_widget.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/favorite_star_button.dart';
import '../widgets/reference_detail_sections.dart';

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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadItemIfNeeded();
    });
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

    if (itemInList != null && mounted) {
      if (_cachedItem == null || _cachedItem!.id != itemInList.id) {
        setState(() {
          _cachedItem = itemInList;
          if (_isLoading) {
            _isLoading = false;
          }
        });
      }
    } else if (mounted && _cachedItem == null) {
      setState(() {
        _isLoading = true;
      });
    }

    final translatedItem = await provider
        .getItemById(widget.categoryId, widget.itemId, seedItem: itemInList);

    if (mounted) {
      final updatedItemFromList = _findItemInProviderList(provider);

      final shouldUpdate = updatedItemFromList != null &&
          (_cachedItem == null ||
              _cachedItem!.name != updatedItemFromList.name ||
              _cachedItem!.description != updatedItemFromList.description);

      if (shouldUpdate) {
        setState(() {
          _cachedItem = updatedItemFromList;
          _isLoading = false;
        });
      } else if (translatedItem != null && _cachedItem == null) {
        setState(() {
          _cachedItem = translatedItem;
          _isLoading = false;
        });
      } else if (_isLoading) {
        setState(() {
          _isLoading = false;
        });
      }
    }

    _isLoadingItem = false;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    final provider = context.watch<ReferenceProvider>();

    final itemFromList = _findItemInProviderList(provider);

    final item = itemFromList ?? _cachedItem;

    if (itemFromList != null && mounted) {
      final wasUpdated = _cachedItem == null ||
          _cachedItem!.id != itemFromList.id ||
          _cachedItem!.name != itemFromList.name ||
          _cachedItem!.description != itemFromList.description;

      if (wasUpdated) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            setState(() {
              _cachedItem = itemFromList;
            });
          }
        });
      }
    }

    if (_isLoading && item == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Загрузка...')),
        body: const LoadingWidget(),
      );
    }

    if (item == null) {
      final isOffline = provider.hasError &&
          (provider.error?.contains('интернет') == true ||
              provider.error?.contains('network') == true ||
              provider.error?.contains('SocketException') == true);

      return Scaffold(
        appBar: AppBar(title: const Text('Ошибка')),
        body: ErrorDisplayWidget(
          message: isOffline
              ? 'Элемент не найден в кэше. Подключитесь к интернету, чтобы загрузить его.'
              : 'Элемент не найден',
          onRetry: () => _loadItemIfNeeded(),
          isDark: isDark,
        ),
      );
    }

    final isTranslating = provider.isTranslating(widget.itemId);
    final isFavorite = provider.isFavorite(widget.categoryId, widget.itemId);

    return Scaffold(
      appBar: AppBar(
        title: Text(item.name),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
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
            ? const PreferredSize(
                preferredSize: Size.fromHeight(2),
                child: LinearProgressIndicator(minHeight: 2),
              )
            : null,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppStyles.paddingScreen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isTranslating) ...[
                FantasyCard(
                  isDark: isDark,
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Переводим…',
                          style: AppStyles.body(isDark),
                        ),
                      ),
                    ],
                  ),
                ),
                AppStyles.spacingMedium,
              ],
              if (item.description.isNotEmpty) ...[
                SectionHeader(
                  title: 'Описание',
                  subtitle: 'Основная информация',
                  icon: Icons.description,
                  isDark: isDark,
                ),
                AppStyles.spacingSmall,
                FantasyCard(
                  isDark: isDark,
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    item.description,
                    style: AppStyles.body(isDark).copyWith(
                      fontSize: 15,
                      height: 1.7,
                    ),
                  ),
                ),
                AppStyles.spacingMedium,
              ],
              ...ReferenceDetailSections.buildDataSections(
                item,
                isDark,
                widget.categoryId,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
