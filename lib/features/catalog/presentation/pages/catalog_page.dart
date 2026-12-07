import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/config/theme/app_spacing.dart';
import 'package:grocery_planner_app/core/di/service_locator.dart';
import 'package:grocery_planner_app/features/catalog/presentation/blocs/catalog_bloc.dart';
import 'package:grocery_planner_app/features/catalog/presentation/widgets/catalog_item_card.dart';
import 'package:grocery_planner_app/features/catalog/presentation/widgets/catalog_item_form_bottom_sheet.dart';
import 'package:grocery_planner_app/features/catalog/presentation/widgets/category_items_bottom_sheet.dart';
import 'package:grocery_planner_app/features/catalog/presentation/widgets/quick_add_to_list_bottom_sheet.dart';
import 'package:grocery_planner_app/features/category/presentation/blocs/category_bloc.dart';
import 'package:grocery_planner_app/features/category/presentation/utils/category_icon_utils.dart';
import 'package:grocery_planner_app/features/category/presentation/utils/category_view_mode_prefs.dart';
import 'package:grocery_planner_app/features/category/presentation/widgets/categories_tab_view.dart';
import 'package:grocery_planner_app/features/category/presentation/widgets/category_form_bottom_sheet.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/catalog_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/category.dart';
import 'package:grocery_planner_app/features/shared/presentation/utils/catalog_search_utils.dart';
import 'package:grocery_planner_app/features/shared/presentation/utils/product_visual_utils.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_empty_state.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_filter_chip_bar.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_search_bar.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/dialogs/delete_confirmation_dialog.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/pinned_tab_bar_header_delegate.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/settings_action_button.dart';
import 'package:material_ui/material_ui.dart';

/// Unified Catalog & Category screen with collapsible floating [SliverAppBar],
/// shared smart search, pinned Material 3 [TabBar], and [TabBarView]
/// (`Items | Categories`).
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

class _CatalogPageState extends State<CatalogPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _sharedSearchController = TextEditingController();
  int _activeTabIndex = 0;
  late CategoryViewMode _categoryViewMode;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_onTabChanged);
    _categoryViewMode = CategoryViewModePrefs.load();
  }

  void _onTabChanged() {
    if (_activeTabIndex != _tabController.index) {
      setState(() => _activeTabIndex = _tabController.index);
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    _sharedSearchController.dispose();
    super.dispose();
  }

  void _toggleCategoryViewMode() {
    final next = _categoryViewMode == CategoryViewMode.grid
        ? CategoryViewMode.list
        : CategoryViewMode.grid;
    setState(() => _categoryViewMode = next);
    CategoryViewModePrefs.save(next);
  }

  void _onSharedSearchChanged(String query) {
    context.read<CatalogBloc>().add(SearchCatalogsEvent(query));
    context.read<CategoryBloc>().add(SearchCategoriesEvent(query));
  }

  void _onCategoryChipSelected(int? categoryId) {
    context.read<CatalogBloc>().add(FilterCatalogsByCategoryEvent(categoryId));
  }

  void _clearAllFilters() {
    _sharedSearchController.clear();
    context.read<CatalogBloc>()
      ..add(SearchCatalogsEvent(''))
      ..add(FilterCatalogsByCategoryEvent(null));
    context.read<CategoryBloc>().add(SearchCategoriesEvent(''));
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

  void _openCategoryItemsSheet(
    BuildContext context, {
    required Category category,
    required List<CatalogItem> allCatalogs,
    required String activeQuery,
    required bool hasQuery,
  }) {
    final categoryId = category.id;
    final shouldPrefill =
        hasQuery &&
        categoryId != null &&
        CatalogSearchUtils.hasDirectItemMatchInCategory(
          catalogItems: allCatalogs,
          categoryId: categoryId,
          query: activeQuery,
        );
    CategoryItemsBottomSheet.show(
      context,
      category: category,
      initialSearchQuery: shouldPrefill ? activeQuery : '',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return Scaffold(
      body: BlocBuilder<CatalogBloc, CatalogState>(
        builder: (context, catalogState) {
          return BlocBuilder<CategoryBloc, CategoryState>(
            builder: (context, categoryState) {
              final allCatalogs = catalogState is CatalogLoaded
                  ? catalogState.allCatalogs
                  : const <CatalogItem>[];
              final allCategories = categoryState is CategoryLoaded
                  ? categoryState.allCategories
                  : const <Category>[];
              final activeQuery = catalogState is CatalogLoaded
                  ? catalogState.searchQuery
                  : (categoryState is CategoryLoaded
                        ? categoryState.searchQuery
                        : _sharedSearchController.text);
              final hasQuery = activeQuery.trim().isNotEmpty;
              final smartResult = CatalogSearchUtils.resolveSmartSearch(
                query: activeQuery,
                categories: allCategories,
                catalogItems: allCatalogs,
                includeUnitMatch: true,
              );

              final tabBar = TabBar(
                controller: _tabController,
                dividerColor: semantic.cardBorder,
                tabs: [
                  Tab(
                    text: hasQuery
                        ? 'Items (${smartResult.totalMatchingItems})'
                        : 'Items',
                  ),
                  Tab(
                    text: hasQuery
                        ? 'Categories (${smartResult.matchingCategories.length})'
                        : 'Categories',
                  ),
                ],
              );

              return SafeArea(
                bottom: false,
                child: NestedScrollView(
                  floatHeaderSlivers: true,
                  headerSliverBuilder: (context, innerBoxIsScrolled) => [
                    SliverAppBar(
                      title: const Text('Catalog'),
                      floating: true,
                      snap: true,
                      pinned: false,
                      primary: false,
                      forceElevated: innerBoxIsScrolled,
                      actions: [
                        if (_activeTabIndex == 1)
                          IconButton(
                            key: const ValueKey('category_view_toggle'),
                            icon: Icon(
                              _categoryViewMode == CategoryViewMode.grid
                                  ? Icons.view_list_rounded
                                  : Icons.grid_view_rounded,
                            ),
                            tooltip: _categoryViewMode == CategoryViewMode.grid
                                ? 'Switch to list view'
                                : 'Switch to grid view',
                            onPressed: _toggleCategoryViewMode,
                          ),
                        const SettingsActionButton(),
                      ],
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.pageHorizontal,
                          AppSpacing.sm,
                          AppSpacing.pageHorizontal,
                          AppSpacing.xs,
                        ),
                        child: AppSearchBar(
                          controller: _sharedSearchController,
                          hintText: 'Search items or categories...',
                          onChanged: _onSharedSearchChanged,
                        ),
                      ),
                    ),
                    SliverPersistentHeader(
                      pinned: true,
                      delegate: PinnedTabBarHeaderDelegate(
                        tabBar: tabBar,
                        backgroundColor: theme.scaffoldBackgroundColor,
                        rebuildKey:
                            '${hasQuery ? smartResult.totalMatchingItems : -1}|'
                            '${hasQuery ? smartResult.matchingCategories.length : -1}|'
                            '${theme.brightness}',
                      ),
                    ),
                  ],
                  body: TabBarView(
                    controller: _tabController,
                    children: [
                      _CatalogItemsTabView(
                        catalogState: catalogState,
                        categoryState: categoryState,
                        smartResult: smartResult,
                        onCategorySelected: _onCategoryChipSelected,
                        onClearFilters: _clearAllFilters,
                        onQuickAdd: (item) =>
                            QuickAddToListBottomSheet.show(context, item),
                        onEdit: (item) =>
                            CatalogItemFormBottomSheet.showEdit(context, item),
                        onDelete: (item) =>
                            _showDeleteConfirmationDialog(context, item),
                      ),
                      CategoriesTabView(
                        showSearchBar: false,
                        viewMode: _categoryViewMode,
                        itemCountsByCategoryId: _buildCategoryItemCounts(
                          catalogState,
                        ),
                        overrideFilteredCategories: hasQuery
                            ? smartResult.matchingCategories
                            : null,
                        matchedItemCountsByCategoryId: hasQuery
                            ? smartResult.matchedItemCountsByCategoryId
                            : const {},
                        externalSearchQuery: activeQuery,
                        onClearSearch: _clearAllFilters,
                        onCategoryTap: (category) => _openCategoryItemsSheet(
                          context,
                          category: category,
                          allCatalogs: allCatalogs,
                          activeQuery: activeQuery,
                          hasQuery: hasQuery,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'catalog_fab',
        onPressed: () {
          if (_activeTabIndex == 0) {
            CatalogItemFormBottomSheet.showAdd(context);
          } else {
            CategoryFormBottomSheet.showAdd(context);
          }
        },
        icon: const Icon(Icons.add_rounded),
        label: Text(_activeTabIndex == 0 ? 'Add Item' : 'Add Category'),
      ),
    );
  }
}

class _CatalogItemsTabView extends StatefulWidget {
  final CatalogState catalogState;
  final CategoryState categoryState;
  final SmartSearchResult smartResult;
  final ValueChanged<int?> onCategorySelected;
  final VoidCallback onClearFilters;
  final ValueChanged<CatalogItem> onQuickAdd;
  final ValueChanged<CatalogItem> onEdit;
  final ValueChanged<CatalogItem> onDelete;

  const _CatalogItemsTabView({
    required this.catalogState,
    required this.categoryState,
    required this.smartResult,
    required this.onCategorySelected,
    required this.onClearFilters,
    required this.onQuickAdd,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<_CatalogItemsTabView> createState() => _CatalogItemsTabViewState();
}

class _CatalogItemsTabViewState extends State<_CatalogItemsTabView>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final catalogState = widget.catalogState;
    final categoryState = widget.categoryState;

    return CustomScrollView(
      key: const PageStorageKey<String>('catalog_items_tab_scroll'),
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        if (categoryState is CategoryLoaded &&
            categoryState.allCategories.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: AppFilterChipBar<int?>(
                items: [
                  const AppFilterChipItem<int?>(
                    value: null,
                    label: 'All',
                    icon: Icons.apps_rounded,
                  ),
                  ...categoryState.allCategories.map((category) {
                    final visual = ProductVisualUtils.parse(category.imageUri);
                    return AppFilterChipItem<int?>(
                      value: category.id,
                      label: category.name ?? 'Unnamed',
                      avatarWidget: visual is EmojiVisual
                          ? Text(
                              visual.emoji,
                              style: const TextStyle(fontSize: 14),
                            )
                          : null,
                      icon:
                          CategoryIconUtils.parseIconFromUri(
                            category.imageUri,
                          ) ??
                          Icons.label_outline_rounded,
                    );
                  }),
                ],
                selectedValue: catalogState is CatalogLoaded
                    ? catalogState.selectedCategoryId
                    : null,
                highlightedValues: widget.smartResult.matchingCategoryIds,
                onSelected: widget.onCategorySelected,
              ),
            ),
          ),
        ..._buildBodySlivers(context, theme, catalogState),
      ],
    );
  }

  List<Widget> _buildBodySlivers(
    BuildContext context,
    ThemeData theme,
    CatalogState catalogState,
  ) {
    if (catalogState is CatalogLoading) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (catalogState is CatalogError) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Padding(
              padding: AppEdgeInsets.allXl,
              child: Text(
                catalogState.message,
                style: TextStyle(color: theme.colorScheme.error),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ];
    }
    if (catalogState is CatalogLoaded) {
      final catalogs = catalogState.catalogs;
      if (catalogs.isEmpty) {
        final hasFilter =
            catalogState.searchQuery.isNotEmpty ||
            catalogState.selectedCategoryId != null;
        final hasAlternativeMatchCategories =
            catalogState.selectedCategoryId != null &&
            widget.smartResult.matchingCategoryIds.any(
              (id) => id != catalogState.selectedCategoryId,
            );
        return [
          SliverFillRemaining(
            hasScrollBody: false,
            child: AppEmptyState(
              icon: Icons.inventory_2_outlined,
              title: hasFilter ? 'No matching items' : 'Your catalog is empty',
              description: hasAlternativeMatchCategories
                  ? 'No matching items in this category. Tap a highlighted category above or All to view matches.'
                  : (hasFilter
                        ? 'Adjust your search or category filter to see more items.'
                        : 'Add frequently bought groceries to build shopping lists in seconds.'),
              actionLabel: hasFilter ? 'Clear Filters' : 'Add Item',
              actionIcon: hasFilter
                  ? Icons.filter_alt_off_outlined
                  : Icons.add_rounded,
              onAction: () {
                if (hasFilter) {
                  widget.onClearFilters();
                } else {
                  CatalogItemFormBottomSheet.showAdd(context);
                }
              },
            ),
          ),
        ];
      }

      return [
        SliverPadding(
          padding: AppEdgeInsets.listWithFab,
          sliver: SliverList.separated(
            itemCount: catalogs.length,
            separatorBuilder: (_, __) => AppGap.hMd,
            itemBuilder: (context, index) {
              final item = catalogs[index];
              return CatalogItemCard(
                key: ValueKey(item.id ?? '${item.name}_${item.category?.id}'),
                item: item,
                onQuickAdd: () => widget.onQuickAdd(item),
                onEdit: () => widget.onEdit(item),
                onDelete: () => widget.onDelete(item),
              );
            },
          ),
        ),
      ];
    }
    return const [SliverToBoxAdapter(child: SizedBox.shrink())];
  }
}
