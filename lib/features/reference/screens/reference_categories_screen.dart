import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/reference_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_widget.dart';
import '../../../core/constants/app_strings.dart';
import '../../../router/app_router.dart';
import '../widgets/reference_category_tile.dart';

/// Экран со списком категорий справочника
class ReferenceCategoriesScreen extends StatefulWidget {
  const ReferenceCategoriesScreen({super.key});

  @override
  State<ReferenceCategoriesScreen> createState() =>
      _ReferenceCategoriesScreenState();
}

class _ReferenceCategoriesScreenState extends State<ReferenceCategoriesScreen> {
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

    return Scaffold(
      body: SafeArea(
        child: _buildBody(provider, isDark),
      ),
    );
  }

  Widget _buildBody(ReferenceProvider provider, bool isDark) {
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
        title: AppStrings.nothingFound,
        subtitle: 'Не удалось загрузить категории справочника',
        isDark: isDark,
      );
    }

    return SingleChildScrollView(
      padding: AppStyles.paddingScreen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...provider.categories.asMap().entries.map((entry) {
            final index = entry.key;
            final category = entry.value;
            return Padding(
              padding: EdgeInsets.only(
                bottom: index < provider.categories.length - 1 ? 12 : 0,
              ),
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
