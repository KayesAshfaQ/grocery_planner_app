import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grocery_planner_app/core/di/service_locator.dart';
import 'package:grocery_planner_app/features/catalog/presentation/blocs/catalog_bloc.dart';
import 'package:grocery_planner_app/features/catalog/presentation/widgets/catalog_item_card.dart';
import 'package:grocery_planner_app/features/catalog/presentation/widgets/catalog_item_form_bottom_sheet.dart';
import 'package:grocery_planner_app/features/catalog/presentation/widgets/quick_add_to_list_bottom_sheet.dart';
import 'package:grocery_planner_app/features/category/presentation/blocs/category_bloc.dart';
import 'package:grocery_planner_app/features/category/presentation/utils/category_icon_utils.dart';
import 'package:grocery_planner_app/features/category/presentation/widgets/categories_tab_view.dart';
import 'package:grocery_planner_app/features/category/presentation/widgets/category_form_bottom_sheet.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/catalog_item.dart';
import 'package:grocery_planner_app/features/shared/presentation/utils/catalog_search_utils.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_empty_state.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_filter_chip_bar.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_search_bar.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/dialogs/delete_confirmation_dialog.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/settings_action_button.dart';

/// Unified Catalog & Category screen with segmented (`Items | Categories`) switch.
class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key});

  /// Route path for this page
  static const String routePath = '/catalog';

  /// Factory method that creates the page wrapped with necessary BlocProviders
  static Widget create() {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<CatalogBloc>()..add(LoadCatalogsEvent()),
        ),
        BlocProvider(
          create: (_) => sl<CategoryBloc>()..add(LoadCategoriesEvent()),
        ),
      ],
      child: const CatalogPage(),
    );
  }

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  int _selectedSegment = 0; // 0 = Items, 1 = Categories
  final TextEditingController _itemSearchController = TextEditingController();

  @override
  void dispose() {
    _itemSearchController.dispose();
    super.dispose();
  }

  Future<void> _showDeleteConfirmationDialog(
    BuildContext context,
    CatalogItem item,
  ) async {
    final bloc = context.read<CatalogBloc>();
    final shouldDelete = await DeleteConfirmationDialog.show(
      context,
      title: 'Delete Catalog Item',
      content:
          'Are you sure you want to delete "${item.name}"?\n\nThis action cannot be undone.',
    );
    if (shouldDelete == true && item.id != null) {
      bloc.add(DeleteCatalogEvent(item.id!));
    }
  }

  Map<int, int> _buildCategoryItemCounts(CatalogState catalogState) {
    if (catalogState is! CatalogLoaded) return const {};
    final counts = <int, int>{};
    for (final item in catalogState.allCatalogs) {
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
        title: const Text('Catalog'),
        actions: const [SettingsActionButton()],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<int>(
                segments: const [
                  ButtonSegment<int>(
                    value: 0,
                    icon: Icon(Icons.inventory_2_outlined, size: 18),
                    label: Text('Items'),
                  ),
                  ButtonSegment<int>(
                    value: 1,
                    icon: Icon(Icons.category_outlined, size: 18),
                    label: Text('Categories'),
                  ),
                ],
                selected: {_selectedSegment},
                onSelectionChanged: (selection) {
                  setState(() => _selectedSegment = selection.first);
                },
              ),
            ),
          ),
          Expanded(
            child: _selectedSegment == 0
                ? _buildItemsTab(context)
                : BlocBuilder<CatalogBloc, CatalogState>(
                    builder: (context, catalogState) {
                      return CategoriesTabView(
                        itemCountsByCategoryId: _buildCategoryItemCounts(
                          catalogState,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'catalog_fab',
        onPressed: () {
          if (_selectedSegment == 0) {
            CatalogItemFormBottomSheet.showAdd(context);
          } else {
            CategoryFormBottomSheet.showAdd(context);
          }
        },
        icon: const Icon(Icons.add_rounded),
        label: Text(_selectedSegment == 0 ? 'Add Item' : 'Add Category'),
      ),
    );
  }

  Widget _buildItemsTab(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<CatalogBloc, CatalogState>(
      builder: (context, catalogState) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: AppSearchBar(
                controller: _itemSearchController,
                hintText: 'Search catalog items...',
                onChanged: (query) {
                  context.read<CatalogBloc>().add(SearchCatalogsEvent(query));
                },
              ),
            ),
            BlocBuilder<CategoryBloc, CategoryState>(
              builder: (context, categoryState) {
                if (categoryState is! CategoryLoaded ||
                    categoryState.allCategories.isEmpty) {
                  return const SizedBox.shrink();
                }

                final selectedCatId = catalogState is CatalogLoaded
                    ? catalogState.selectedCategoryId
                    : null;
                final highlightedCategoryIds = catalogState is CatalogLoaded
                    ? CatalogSearchUtils.findMatchingCategoryIds(
                        query: catalogState.searchQuery,
                        categories: categoryState.allCategories,
                        catalogItems: catalogState.allCatalogs,
                        includeUnitMatch: true,
                      )
                    : const <int>[];

                final items = <AppFilterChipItem<int?>>[
                  const AppFilterChipItem<int?>(
                    value: null,
                    label: 'All',
                    icon: Icons.apps_rounded,
                  ),
                  ...categoryState.allCategories.map(
                    (category) => AppFilterChipItem<int?>(
                      value: category.id,
                      label: category.name ?? 'Unnamed',
                      icon:
                          CategoryIconUtils.parseIconFromUri(
                            category.imageUri,
                          ) ??
                          Icons.label_outline_rounded,
                    ),
                  ),
                ];

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppFilterChipBar<int?>(
                    items: items,
                    selectedValue: selectedCatId,
                    highlightedValues: highlightedCategoryIds,
                    onSelected: (categoryId) {
                      context.read<CatalogBloc>().add(
                        FilterCatalogsByCategoryEvent(categoryId),
                      );
                    },
                  ),
                );
              },
            ),
            Expanded(
              child: Builder(
                builder: (context) {
                  if (catalogState is CatalogLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (catalogState is CatalogError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          catalogState.message,
                          style: TextStyle(color: theme.colorScheme.error),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }
                  if (catalogState is CatalogLoaded) {
                    final catalogs = catalogState.catalogs;
                    if (catalogs.isEmpty) {
                      final hasFilter =
                          catalogState.searchQuery.isNotEmpty ||
                          catalogState.selectedCategoryId != null;
                      return AppEmptyState(
                        icon: Icons.inventory_2_outlined,
                        title: hasFilter
                            ? 'No matching items'
                            : 'Your catalog is empty',
                        description: hasFilter
                            ? 'Adjust your search or category filter to see more items.'
                            : 'Add frequently bought groceries to build shopping lists in seconds.',
                        actionLabel: hasFilter ? 'Clear Filters' : 'Add Item',
                        actionIcon: hasFilter
                            ? Icons.filter_alt_off_outlined
                            : Icons.add_rounded,
                        onAction: () {
                          if (hasFilter) {
                            _itemSearchController.clear();
                            context.read<CatalogBloc>()
                              ..add(SearchCatalogsEvent(''))
                              ..add(FilterCatalogsByCategoryEvent(null));
                          } else {
                            CatalogItemFormBottomSheet.showAdd(context);
                          }
                        },
                      );
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                      itemCount: catalogs.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = catalogs[index];
                        return CatalogItemCard(
                          item: item,
                          onQuickAdd: () =>
                              QuickAddToListBottomSheet.show(context, item),
                          onEdit: () => CatalogItemFormBottomSheet.showEdit(
                            context,
                            item,
                          ),
                          onDelete: () =>
                              _showDeleteConfirmationDialog(context, item),
                        );
                      },
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
