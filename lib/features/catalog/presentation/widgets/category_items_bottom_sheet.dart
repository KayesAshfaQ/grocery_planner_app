import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grocery_planner_app/config/theme/app_color_palette.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/config/theme/app_spacing.dart';
import 'package:grocery_planner_app/features/catalog/presentation/blocs/catalog_bloc.dart';
import 'package:grocery_planner_app/features/catalog/presentation/widgets/catalog_item_form_bottom_sheet.dart';
import 'package:grocery_planner_app/features/catalog/presentation/widgets/quick_add_to_list_bottom_sheet.dart';
import 'package:grocery_planner_app/features/category/presentation/blocs/category_bloc.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/catalog_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/category.dart';
import 'package:grocery_planner_app/features/shared/presentation/utils/catalog_search_utils.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_empty_state.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_search_bar.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_visual_avatar.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/dialogs/delete_confirmation_dialog.dart';
import 'package:material_ui/material_ui.dart';

/// Full-screen modal page displaying all [CatalogItem]s belonging to a
/// [Category] with a left close button, fixed [AppSearchBar], rounded item
/// cards styled after `CategoryPickerBottomSheet`, live [CatalogBloc] sync,
/// and a bottom-right Extended FAB to add items directly to the category.
class CategoryItemsBottomSheet extends StatefulWidget {
  final Category category;
  final String initialSearchQuery;

  const CategoryItemsBottomSheet({
    super.key,
    required this.category,
    this.initialSearchQuery = '',
  });

  static Future<void> show(
    BuildContext context, {
    required Category category,
    String initialSearchQuery = '',
  }) {
    final catalogBloc = context.read<CatalogBloc>();
    final categoryBloc = context.read<CategoryBloc>();
    return Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider<CatalogBloc>.value(value: catalogBloc),
            BlocProvider<CategoryBloc>.value(value: categoryBloc),
          ],
          child: CategoryItemsBottomSheet(
            category: category,
            initialSearchQuery: initialSearchQuery,
          ),
        ),
      ),
    );
  }

  @override
  State<CategoryItemsBottomSheet> createState() =>
      _CategoryItemsBottomSheetState();
}

class _CategoryItemsBottomSheetState extends State<CategoryItemsBottomSheet> {
  late final TextEditingController _searchController;
  late String _searchQuery;

  @override
  void initState() {
    super.initState();
    _searchQuery = widget.initialSearchQuery;
    _searchController = TextEditingController(text: widget.initialSearchQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete(BuildContext context, CatalogItem item) async {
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

  void _clearSearch() {
    _searchController.clear();
    setState(() => _searchQuery = '');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final categoryName = widget.category.name?.trim().isNotEmpty == true
        ? widget.category.name!.trim()
        : 'Unnamed Category';
    final categoryTint = AppColorPalette.forCategory(
      theme.brightness,
      categoryId: widget.category.id,
      categoryName: widget.category.name,
    );

    return BlocBuilder<CatalogBloc, CatalogState>(
      builder: (context, catalogState) {
        final allCatalogs = catalogState is CatalogLoaded
            ? catalogState.allCatalogs
            : const <CatalogItem>[];
        final allInCategory = CatalogSearchUtils.filterCatalogItems(
          allCatalogs: allCatalogs,
          query: '',
          selectedCategoryId: widget.category.id,
        );
        final filtered = CatalogSearchUtils.filterCatalogItems(
          allCatalogs: allCatalogs,
          query: _searchQuery,
          selectedCategoryId: widget.category.id,
          includeUnitMatch: true,
        );
        final hasQuery = _searchQuery.trim().isNotEmpty;
        final subtitleText = hasQuery
            ? '${filtered.length} of ${allInCategory.length} ${allInCategory.length == 1 ? 'item' : 'items'}'
            : '${allInCategory.length} ${allInCategory.length == 1 ? 'item' : 'items'}';

        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              key: const ValueKey('category_items_close_button'),
              icon: const Icon(Icons.close_rounded),
              tooltip: 'Close',
              onPressed: () => Navigator.of(context).pop(),
            ),
            titleSpacing: 0,
            title: Row(
              children: [
                AppVisualAvatar(
                  imageUri: widget.category.imageUri,
                  defaultIcon: Icons.category_outlined,
                  tintColor: categoryTint,
                  size: 36,
                  borderRadius: 10,
                  animate: false,
                ),
                AppGap.wMd,
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        categoryName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        subtitleText,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: semantic.subtleText,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageHorizontal,
                  AppSpacing.sm,
                  AppSpacing.pageHorizontal,
                  AppSpacing.md,
                ),
                child: AppSearchBar(
                  controller: _searchController,
                  hintText: 'Search in $categoryName...',
                  onChanged: (value) => setState(() => _searchQuery = value),
                ),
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
                          padding: AppEdgeInsets.allXl,
                          child: Text(
                            catalogState.message,
                            style: TextStyle(color: theme.colorScheme.error),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    }
                    if (filtered.isEmpty) {
                      return Center(
                        child: AppEmptyState(
                          icon: Icons.inventory_2_outlined,
                          title: hasQuery
                              ? 'No matching items'
                              : 'No items in $categoryName',
                          description: hasQuery
                              ? 'Try a different search term or clear the search.'
                              : 'Add items to this category for quick shopping list building.',
                          actionLabel: hasQuery ? 'Clear Search' : 'Add Item',
                          actionIcon: hasQuery
                              ? Icons.filter_alt_off_outlined
                              : Icons.add_rounded,
                          onAction: hasQuery
                              ? _clearSearch
                              : () => CatalogItemFormBottomSheet.showAdd(
                                  context,
                                  initialCategory: widget.category,
                                ),
                        ),
                      );
                    }

                    return ListView.separated(
                      padding: AppEdgeInsets.listWithFab,
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => AppGap.hSm,
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        return _CategoryItemTile(
                          key: ValueKey(
                            item.id ?? '${item.name}_${widget.category.id}',
                          ),
                          item: item,
                          category: widget.category,
                          tintColor: categoryTint,
                          onQuickAdd: () =>
                              QuickAddToListBottomSheet.show(context, item),
                          onEdit: () => CatalogItemFormBottomSheet.showEdit(
                            context,
                            item,
                          ),
                          onDelete: () => _confirmDelete(context, item),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'category_items_add_fab',
            onPressed: () => CatalogItemFormBottomSheet.showAdd(
              context,
              initialCategory: widget.category,
            ),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Item'),
          ),
        );
      },
    );
  }
}

class _CategoryItemTile extends StatelessWidget {
  final CatalogItem item;
  final Category category;
  final Color tintColor;
  final VoidCallback onQuickAdd;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CategoryItemTile({
    super.key,
    required this.item,
    required this.category,
    required this.tintColor,
    required this.onQuickAdd,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final unit = item.defaultUnit?.trim();

    return Material(
      color: theme.colorScheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: semantic.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onQuickAdd,
        child: Padding(
          padding: AppEdgeInsets.card,
          child: Row(
            children: [
              AppVisualAvatar(
                imageUri: item.imageUri,
                fallbackImageUri: category.imageUri,
                defaultIcon: Icons.inventory_2_outlined,
                tintColor: tintColor,
                size: 42,
                borderRadius: 10,
                animate: false,
              ),
              AppGap.wMd,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (unit != null && unit.isNotEmpty) ...[
                      AppGap.hXs,
                      Container(
                        padding: AppEdgeInsets.chip,
                        decoration: BoxDecoration(
                          color: semantic.mutedSurface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: semantic.cardBorder),
                        ),
                        child: Text(
                          unit,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: semantic.subtleText,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              AppGap.wXs,
              IconButton.filledTonal(
                tooltip: 'Quick add to list',
                onPressed: onQuickAdd,
                style: IconButton.styleFrom(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  foregroundColor: theme.colorScheme.onPrimaryContainer,
                  minimumSize: const Size(36, 36),
                  padding: EdgeInsets.zero,
                ),
                icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
              ),
              PopupMenuButton<String>(
                tooltip: 'More options',
                icon: Icon(Icons.more_vert_rounded, color: semantic.subtleText),
                onSelected: (value) {
                  if (value == 'edit') {
                    onEdit();
                  } else if (value == 'delete') {
                    onDelete();
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 18),
                        AppGap.wSm,
                        Text('Edit item'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outline,
                          size: 18,
                          color: theme.colorScheme.error,
                        ),
                        AppGap.wSm,
                        Text(
                          'Delete',
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
