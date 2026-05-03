import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/reference_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_widget.dart';
import '../../../core/widgets/section_toolbar.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/reference_constants.dart';
import '../../../router/app_router.dart';
import '../../../domain/models/reference/reference_category_model.dart';
import '../widgets/reference_category_tile.dart';

/// Экран со списком категорий справочника
class ReferenceCategoriesScreen extends StatefulWidget {
  /// Если true — своя шапка (например при открытии поверх игрового стола)
  final bool showAppBar;

  const ReferenceCategoriesScreen({
    super.key,
    this.showAppBar = false,
  });

  @override
  State<ReferenceCategoriesScreen> createState() =>
      _ReferenceCategoriesScreenState();
}

class _ReferenceCategoriesScreenState extends State<ReferenceCategoriesScreen> {
  static const ReferenceCategory _dndBasicsCategory = ReferenceCategory(
    id: ReferenceConstants.categoryBeginnerRules,
    name: AppStrings.referenceBeginnerRulesCategoryName,
    description: AppStrings.referenceBeginnerRulesCategoryDescription,
    icon: 'school',
  );

  static const ReferenceCategory _favoritesCategory = ReferenceCategory(
    id: ReferenceConstants.categoryFavorites,
    name: AppStrings.referenceFavoritesCategoryName,
    description: AppStrings.referenceFavoritesCategoryDescription,
    icon: 'star',
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReferenceProvider>().loadCategories();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    final provider = context.watch<ReferenceProvider>();

    final refresh = RefreshIndicator(
      onRefresh: () => provider.loadCategories(),
      child: _buildBody(provider, isDark),
    );

    return Scaffold(
      appBar: widget.showAppBar
          ? AppBar(
              title: Text(AppStrings.reference),
            )
          : null,
      body: widget.showAppBar ? refresh : SafeArea(child: refresh),
    );
  }

  Widget _buildBody(ReferenceProvider provider, bool isDark) {
    final favoriteCategory = provider.categories.firstWhere(
      (category) => category.id == ReferenceConstants.categoryFavorites,
      orElse: () => _favoritesCategory,
    );
    final regularCategories = provider.categories
        .where(
          (category) =>
              category.id != ReferenceConstants.categoryFavorites &&
              category.id != ReferenceConstants.categoryBeginnerRules,
        )
        .toList(growable: false);

    if (provider.isLoading && provider.categories.isEmpty) {
      return const LoadingWidget();
    }

    if (provider.hasError && provider.categories.isEmpty) {
      return ErrorDisplayWidget(
        message: provider.error ?? AppStrings.error,
        onRetry: () => provider.loadCategories(),
        isDark: isDark,
      );
    }

    if (provider.categories.isEmpty) {
      return EmptyState(
        icon: Icons.book_outlined,
        title: AppStrings.referenceCategoriesEmptyTitle,
        isDark: isDark,
      );
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppStyles.paddingScreen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (provider.isRefreshing) ...[
            LinearProgressIndicator(
              minHeight: 2,
              color: AppStyles.primaryAccent(isDark),
              backgroundColor:
                  AppStyles.primaryAccent(isDark).withValues(alpha: 0.2),
            ),
            AppSpacing.gap12,
          ],
          SectionToolbar(
            title: AppStrings.referenceSectionFavoritesTitle,
            subtitle: AppStrings.referenceSectionFavoritesSubtitle,
            icon: Icons.star_outline_rounded,
            isDark: isDark,
          ),
          ReferenceCategoryTile(
            category: favoriteCategory,
            isDark: isDark,
            onTap: () {
              Navigator.pushNamed(
                context,
                AppRouter.referenceCategory,
                arguments: ReferenceConstants.categoryFavorites,
              );
            },
          ),
          AppSpacing.gap16,
          SectionToolbar(
            title: AppStrings.referenceSectionCoreRulesTitle,
            subtitle: AppStrings.referenceSectionCoreRulesSubtitle,
            icon: Icons.rule,
            isDark: isDark,
          ),
          ReferenceCategoryTile(
            category: _dndBasicsCategory,
            isDark: isDark,
            onTap: () {
              Navigator.pushNamed(
                context,
                AppRouter.referenceCategory,
                arguments: ReferenceConstants.categoryBeginnerRules,
              );
            },
          ),
          AppSpacing.gap16,
          SectionToolbar(
            title: AppStrings.referenceSectionCategoriesTitle,
            subtitle: AppStrings.referenceSectionCategoriesSubtitle,
            icon: Icons.category_outlined,
            isDark: isDark,
          ),
          AppSpacing.gap12,
          ...regularCategories.asMap().entries.map((entry) {
            final index = entry.key;
            final category = entry.value;
            return Padding(
              padding: index < regularCategories.length - 1
                  ? AppSpacing.padBottom12
                  : EdgeInsets.zero,
              child: ReferenceCategoryTile(
                category: category,
                isDark: isDark,
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    AppRouter.referenceCategory,
                    arguments: category.id,
                  );
                },
              ),
            );
          }),
        ],
      ),
    );
  }
}
