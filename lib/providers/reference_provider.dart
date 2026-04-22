import 'dart:async';
import '../domain/models/reference/reference_category_model.dart';
import '../domain/models/reference/reference_favorite_model.dart';
import '../domain/models/reference/reference_item_model.dart';
import '../data/repositories/reference_favorites_repository.dart';
import '../data/repositories/reference_repository.dart';
import '../core/base_provider.dart';
import '../core/constants/reference_constants.dart';

/// Провайдер для работы со справочником
class ReferenceProvider extends BaseProvider {
  final ReferenceRepository _repository = ReferenceRepository();
  final ReferenceFavoritesRepository _favoritesRepository =
      ReferenceFavoritesRepository();

  List<ReferenceCategory> _categories = [];
  List<ReferenceItem> _currentItems = [];
  String? _currentCategoryId;
  String _searchQuery = '';
  Map<String, dynamic> _filters = {};

  String? _nextUrl;
  String? _previousUrl;
  int _totalCount = 0;
  bool _isInitialLoading = false;
  bool _isRefreshing = false;
  bool _isPaginating = false;
  DateTime? _lastCategoryItemsFetchedAt;

  Timer? _searchDebounceTimer;

  final Set<String> _translatingItemIds = {};
  bool isTranslating(String itemId) => _translatingItemIds.contains(itemId);

  final Set<String> _favoriteKeys = {};
  bool _favoritesLoaded = false;

  void _setTranslating(String itemId, bool value) {
    final changed = value
        ? _translatingItemIds.add(itemId)
        : _translatingItemIds.remove(itemId);
    if (changed) notifyListeners();
  }

  List<ReferenceCategory> get categories => _categories;
  List<ReferenceItem> get currentItems => _currentItems;
  String? get currentCategoryId => _currentCategoryId;
  String get searchQuery => _searchQuery;
  Map<String, dynamic> get filters => _filters;
  bool get hasNextPage => _nextUrl != null && _nextUrl!.isNotEmpty;
  bool get hasPreviousPage => _previousUrl != null && _previousUrl!.isNotEmpty;
  int get totalCount => _totalCount;
  bool get isInitialLoading => _isInitialLoading;
  bool get isRefreshing => _isRefreshing;
  bool get isPaginating => _isPaginating;
  DateTime? get lastCategoryItemsFetchedAt => _lastCategoryItemsFetchedAt;

  String _favoriteKey(String categoryId, String itemId) => '$categoryId::$itemId';

  /// Проверяет, добавлен ли элемент в избранное
  bool isFavorite(String categoryId, String itemId) {
    return _favoriteKeys.contains(_favoriteKey(categoryId, itemId));
  }

  Future<void> _refreshFavoriteKeys() async {
    final favorites = await _favoritesRepository.getAll();
    _favoriteKeys
      ..clear()
      ..addAll(favorites.map((f) => _favoriteKey(f.categoryId, f.itemId)));
    _favoritesLoaded = true;
  }

  Future<void> _ensureFavoritesLoaded() async {
    if (_favoritesLoaded) return;
    await _refreshFavoriteKeys();
  }

  /// Загружает все категории
  Future<void> loadCategories() async {
    await executeWithLoading(() async {
      _categories = await _repository.getCategories();
      await _ensureFavoritesLoaded();
    });
  }

  /// Загружает элементы категории с поиском и фильтрами
  Future<void> loadCategoryItems({
    required String categoryId,
    String? search,
    Map<String, dynamic>? filters,
    String? url,
  }) async {
    final categoryChanged =
        _currentCategoryId != null && _currentCategoryId != categoryId;
    if (categoryChanged) {
      _filters = {};
      _searchQuery = '';
      _currentItems = [];
      _nextUrl = null;
      _previousUrl = null;
      notifyListeners();
    }

    _currentCategoryId = categoryId;

    if (url == null && !categoryChanged) {
      _nextUrl = null;
      _previousUrl = null;
    }

    // Особая категория: "Избранное"
    if (categoryId == ReferenceConstants.categoryFavorites) {
      await executeWithLoading(() async {
        await _refreshFavoriteKeys();

        final activeSearch = url != null
            ? search
            : (search ?? (_searchQuery.isEmpty ? null : _searchQuery));

        final favorites = await _favoritesRepository.getAll(search: activeSearch);

        _currentItems = favorites
            .map(
              (f) => ReferenceItem(
                id: f.itemId,
                name: (f.name ?? f.itemId).trim(),
                description: (f.description ?? '').trim(),
                data: {
                  '__categoryId': f.categoryId,
                  '__addedAt': f.addedAt,
                },
              ),
            )
            .toList();

        _nextUrl = null;
        _previousUrl = null;
        _totalCount = _currentItems.length;
      });
      return;
    }

    final wasInitial = _currentItems.isEmpty;
    _setLoadPhase(initial: wasInitial, loading: true);
    await execute(() async {
      final activeFilters = url != null
          ? filters
          : (filters ?? (_filters.isEmpty ? null : _filters));
      final activeSearch = url != null
          ? search
          : (search ?? (_searchQuery.isEmpty ? null : _searchQuery));

      final response = await _repository.getCategoryItems(
        categoryId: categoryId,
        search: activeSearch,
        filters: activeFilters,
        url: url,
      );

      if (url != null && _currentItems.isNotEmpty) {
        _currentItems.addAll(response.results);
      } else {
        _currentItems = response.results;
      }

      _nextUrl = response.next;
      _previousUrl = response.previous;
      _totalCount = response.count;
      _lastCategoryItemsFetchedAt = DateTime.now();
      notifyListeners();
    });
    _setLoadPhase(initial: wasInitial, loading: false);
  }

  /// Поиск с debounce
  void searchItems(String query) {
    _searchQuery = query;

    _searchDebounceTimer?.cancel();

    _searchDebounceTimer = Timer(const Duration(milliseconds: 400), () {
      if (_currentCategoryId != null) {
        _performSearch();
      }
    });
  }

  /// Выполняет поиск
  Future<void> _performSearch() async {
    if (_currentCategoryId == null) return;

    await loadCategoryItems(
      categoryId: _currentCategoryId!,
      search: _searchQuery.isEmpty ? null : _searchQuery,
      filters: _filters.isEmpty ? null : _filters,
    );
  }

  /// Установка фильтров
  Future<void> setFilters(Map<String, dynamic> filters) async {
    _filters = Map<String, dynamic>.from(filters);

    _filters.removeWhere((key, value) => value == null || value == '');

    if (_currentCategoryId != null) {
      await loadCategoryItems(
        categoryId: _currentCategoryId!,
        search: _searchQuery.isEmpty ? null : _searchQuery,
        filters: _filters.isEmpty ? null : _filters,
      );
    }
  }

  /// Очистка фильтров
  void clearFilters() {
    _filters = {};
    _searchQuery = '';
    notifyListeners();
  }

  /// Загрузка следующей страницы
  Future<void> loadNextPage() async {
    if (!hasNextPage || _currentCategoryId == null) return;

    if (_currentCategoryId == ReferenceConstants.categoryFavorites) {
      return;
    }

    _setPaginating(true);
    await execute(() async {
      final response = await _repository.getCategoryItems(
        categoryId: _currentCategoryId!,
        url: _nextUrl,
      );

      _currentItems.addAll(response.results);
      _nextUrl = response.next;
      _previousUrl = response.previous;
      _totalCount = response.count;
      _lastCategoryItemsFetchedAt = DateTime.now();
      notifyListeners();
    });
    _setPaginating(false);
  }

  /// Загрузка предыдущей страницы
  Future<void> loadPreviousPage() async {
    if (!hasPreviousPage || _currentCategoryId == null) return;

    if (_currentCategoryId == ReferenceConstants.categoryFavorites) {
      return;
    }

    _setPaginating(true);
    await execute(() async {
      final response = await _repository.getCategoryItems(
        categoryId: _currentCategoryId!,
        url: _previousUrl,
      );

      _currentItems = response.results;
      _nextUrl = response.next;
      _previousUrl = response.previous;
      _totalCount = response.count;
      _lastCategoryItemsFetchedAt = DateTime.now();
      notifyListeners();
    });
    _setPaginating(false);
  }

  /// Получение конкретного элемента
  Future<ReferenceItem?> getItemById(
    String categoryId,
    String itemId, {
    ReferenceItem? seedItem,
  }) async {
    _setTranslating(itemId, true);
    final result = await execute(() async {
      try {
        final item = await _repository.getItemById(
          categoryId,
          itemId,
          seedItem: seedItem,
        );

        if (item != null) {
          // Обновляем в списке только если мы реально на экране этой категории
          if (_currentCategoryId == categoryId) {
            final index = _currentItems.indexWhere((i) => i.id == itemId);
            if (index != -1) {
              _currentItems[index] = item;
              notifyListeners();
            }
          }
        }

        return item;
      } finally {
        _setTranslating(itemId, false);
      }
    });

    return result;
  }

  /// Переключает избранное для элемента справочника
  Future<void> toggleFavoriteForItem({
    required String categoryId,
    required ReferenceItem item,
  }) async {
    await execute(() async {
      await _ensureFavoritesLoaded();
      final key = _favoriteKey(categoryId, item.id);
      final exists = _favoriteKeys.contains(key);

      if (exists) {
        await _favoritesRepository.remove(categoryId: categoryId, itemId: item.id);
        _favoriteKeys.remove(key);
      } else {
        final fav = ReferenceFavorite(
          categoryId: categoryId,
          itemId: item.id,
          name: item.name,
          description: item.description,
          addedAt: DateTime.now().millisecondsSinceEpoch,
        );
        await _favoritesRepository.upsert(fav);
        _favoriteKeys.add(key);
      }

      // Если сейчас открыт список "Избранное" — обновим его сразу
      if (_currentCategoryId == ReferenceConstants.categoryFavorites) {
        await loadCategoryItems(
          categoryId: ReferenceConstants.categoryFavorites,
          search: _searchQuery.isEmpty ? null : _searchQuery,
        );
      } else {
        notifyListeners();
      }
    });
  }

  /// Очистка состояния
  @override
  void reset() {
    _searchDebounceTimer?.cancel();
    _currentItems = [];
    _currentCategoryId = null;
    _searchQuery = '';
    _filters = {};
    _nextUrl = null;
    _previousUrl = null;
    _totalCount = 0;
    _isInitialLoading = false;
    _isRefreshing = false;
    _isPaginating = false;
    _lastCategoryItemsFetchedAt = null;
    _favoritesLoaded = false;
    _favoriteKeys.clear();
    super.reset();
  }

  @override
  void dispose() {
    _searchDebounceTimer?.cancel();
    super.dispose();
  }

  void _setLoadPhase({required bool initial, required bool loading}) {
    var changed = false;
    if (initial) {
      if (_isInitialLoading != loading) {
        _isInitialLoading = loading;
        changed = true;
      }
    } else {
      if (_isRefreshing != loading) {
        _isRefreshing = loading;
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  void _setPaginating(bool value) {
    if (_isPaginating == value) return;
    _isPaginating = value;
    notifyListeners();
  }
}
