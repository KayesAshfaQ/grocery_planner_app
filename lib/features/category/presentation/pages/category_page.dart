import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grocery_planner_app/core/di/service_locator.dart';
import 'package:grocery_planner_app/features/catalog/presentation/blocs/catalog_bloc.dart';
import 'package:grocery_planner_app/features/catalog/presentation/widgets/category_items_bottom_sheet.dart';
import 'package:grocery_planner_app/features/category/presentation/blocs/category_bloc.dart';
import 'package:grocery_planner_app/features/category/presentation/utils/category_view_mode_prefs.dart';
import 'package:grocery_planner_app/features/category/presentation/widgets/categories_tab_view.dart';
import 'package:grocery_planner_app/features/category/presentation/widgets/category_form_bottom_sheet.dart';
import 'package:grocery_planner_app/features/shared/presentation/utils/catalog_search_utils.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/settings_action_button.dart';
import 'package:material_ui/material_ui.dart';

/// Standalone Category route wrapper reusing [CategoriesTabView] with
/// persisted Grid/List toggle and category item sheet browsing.
class CategoryPage extends StatefulWidget {
  const CategoryPage({super.key});

  /// Route path for this page
  static const String routePath = '/categories';

  /// Factory method that creates the page wrapped with [CategoryBloc] and [CatalogBloc]
  static Widget create() {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<CategoryBloc>()..add(LoadCategoriesEvent()),
        ),
        BlocProvider(
          create: (_) => sl<CatalogBloc>()..add(LoadCatalogsEvent()),
        ),
      ],
      child: const CategoryPage(),
    );
  }

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  late CategoryViewMode _viewMode;

  @override
  void initState() {
    super.initState();
    _viewMode = CategoryViewModePrefs.load();
  }

  void _toggleViewMode() {
    final next = _viewMode == CategoryViewMode.grid
        ? CategoryViewMode.list
        : CategoryViewMode.grid;
    setState(() => _viewMode = next);
    CategoryViewModePrefs.save(next);
  }

  Map<int, int> _buildItemCounts(CatalogState catalogState) {
    if (catalogState is! CatalogLoaded) return const {};
    final counts = <int, int>{};
    for (final item in CatalogSearchUtils.deduplicateItems(
      catalogState.allCatalogs,
    )) {
      final categoryId = item.category?.id;
      if (categoryId != null) {
        counts[categoryId] = (counts[categoryId] ?? 0) + 1;
      }
    }
    return counts;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        actions: [
          IconButton(
            key: const ValueKey('category_view_toggle'),
            icon: Icon(
              _viewMode == CategoryViewMode.grid
                  ? Icons.view_list_rounded
                  : Icons.grid_view_rounded,
            ),
            tooltip: _viewMode == CategoryViewMode.grid
                ? 'Switch to list view'
                : 'Switch to grid view',
            onPressed: _toggleViewMode,
          ),
          const SettingsActionButton(),
        ],
      ),
      body: BlocBuilder<CatalogBloc, CatalogState>(
        builder: (context, catalogState) {
          return CategoriesTabView(
            viewMode: _viewMode,
            itemCountsByCategoryId: _buildItemCounts(catalogState),
            onCategoryTap: (category) =>
                CategoryItemsBottomSheet.show(context, category: category),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'category_fab',
        onPressed: () => CategoryFormBottomSheet.showAdd(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Category'),
      ),
    );
  }
}
