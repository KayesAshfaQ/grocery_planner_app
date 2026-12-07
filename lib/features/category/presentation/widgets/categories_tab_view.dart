import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grocery_planner_app/config/theme/app_color_palette.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/config/theme/app_spacing.dart';
import 'package:grocery_planner_app/features/category/presentation/blocs/category_bloc.dart';
import 'package:grocery_planner_app/features/category/presentation/utils/category_view_mode_prefs.dart';
import 'package:grocery_planner_app/features/category/presentation/widgets/category_form_bottom_sheet.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/category.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_empty_state.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_search_bar.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_visual_avatar.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/dialogs/delete_confirmation_dialog.dart';
import 'package:material_ui/material_ui.dart';

/// Grid- or list-based Category management view embedded inside `CatalogPage` or
/// standalone `CategoryPage`.
class CategoriesTabView extends StatefulWidget {
  /// Optional map of categoryId -> number of catalog items in that category.
  final Map<int, int> itemCountsByCategoryId;

  /// Whether to render the local search bar (false when hosted under `CatalogPage`'s shared bar).
  final bool showSearchBar;

  /// Optional externally filtered categories (e.g., smart search matching items inside categories).
  final List<Category>? overrideFilteredCategories;

  /// Optional map of categoryId -> number of search-matching items inside that category.
  final Map<int, int> matchedItemCountsByCategoryId;

  /// Active external search query when [showSearchBar] is false.
  final String? externalSearchQuery;

  /// Callback invoked when user taps "Clear Search" in empty state while external search is active.
  final VoidCallback? onClearSearch;

  /// Layout mode for rendering categories (2-column grid or horizontal list).
  final CategoryViewMode viewMode;

  /// Optional callback invoked when tapping a category card.
  /// Falls back to editing the category if omitted.
  final ValueChanged<Category>? onCategoryTap;

  const CategoriesTabView({
    super.key,
    this.itemCountsByCategoryId = const {},
    this.showSearchBar = true,
    this.overrideFilteredCategories,
    this.matchedItemCountsByCategoryId = const {},
    this.externalSearchQuery,
    this.onClearSearch,
    this.viewMode = CategoryViewMode.grid,
    this.onCategoryTap,
  });

  @override
  State<CategoriesTabView> createState() => _CategoriesTabViewState();
}

class _CategoriesTabViewState extends State<CategoriesTabView>
    with AutomaticKeepAliveClientMixin {
  final TextEditingController _searchController = TextEditingController();

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete(BuildContext context, Category category) async {
    final bloc = context.read<CategoryBloc>();
    final shouldDelete = await DeleteConfirmationDialog.show(
      context,
      title: 'Delete Category',
      content:
          'Are you sure you want to delete "${category.name}"?\n\nThis action cannot be undone.',
    );
    if (shouldDelete == true && category.id != null) {
      bloc.add(DeleteCategoryEvent(category.id!));
    }
  }

  void _handleTap(BuildContext context, Category category) {
    if (widget.onCategoryTap != null) {
      widget.onCategoryTap!(category);
    } else {
      CategoryFormBottomSheet.showEdit(context, category);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return BlocBuilder<CategoryBloc, CategoryState>(
      builder: (context, state) {
        return CustomScrollView(
          key: const PageStorageKey<String>('categories_tab_scroll'),
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            if (widget.showSearchBar)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pageHorizontal,
                    AppSpacing.md,
                    AppSpacing.pageHorizontal,
                    AppSpacing.sm,
                  ),
                  child: AppSearchBar(
                    controller: _searchController,
                    hintText: 'Search categories...',
                    onChanged: (query) {
                      context.read<CategoryBloc>().add(
                        SearchCategoriesEvent(query),
                      );
                    },
                  ),
                ),
              ),
            ..._buildContentSlivers(context, theme, semantic, state),
          ],
        );
      },
    );
  }

  List<Widget> _buildContentSlivers(
    BuildContext context,
    ThemeData theme,
    AppSemanticColors semantic,
    CategoryState state,
  ) {
    if (state is CategoryLoading) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (state is CategoryError) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Padding(
              padding: AppEdgeInsets.allXl,
              child: Text(
                state.message,
                style: TextStyle(color: theme.colorScheme.error),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ];
    }
    if (state is CategoryLoaded) {
      final activeQuery = (widget.externalSearchQuery ?? state.searchQuery)
          .trim();
      final hasQuery = activeQuery.isNotEmpty;
      final categories = widget.overrideFilteredCategories ?? state.categories;

      if (categories.isEmpty) {
        return [
          SliverFillRemaining(
            hasScrollBody: false,
            child: AppEmptyState(
              icon: Icons.category_outlined,
              title: hasQuery ? 'No matching categories' : 'No categories yet',
              description: hasQuery
                  ? 'Try a different search term or clear your search.'
                  : 'Organize your catalog by adding grocery categories.',
              actionLabel: hasQuery
                  ? (widget.onClearSearch != null ? 'Clear Search' : null)
                  : 'Add Category',
              actionIcon: hasQuery
                  ? Icons.filter_alt_off_outlined
                  : Icons.add_rounded,
              onAction: hasQuery
                  ? widget.onClearSearch
                  : () => CategoryFormBottomSheet.showAdd(context),
            ),
          ),
        ];
      }

      const listPadding = EdgeInsets.fromLTRB(
        AppSpacing.pageHorizontal,
        AppSpacing.sm,
        AppSpacing.pageHorizontal,
        AppSpacing.fabBottomClearance,
      );

      if (widget.viewMode == CategoryViewMode.list) {
        return [
          SliverPadding(
            padding: listPadding,
            sliver: SliverList.separated(
              itemCount: categories.length,
              separatorBuilder: (_, __) => AppGap.hSm,
              itemBuilder: (context, index) => _buildCategoryTile(
                context,
                theme,
                semantic,
                categories[index],
                hasQuery: hasQuery,
                isGrid: false,
              ),
            ),
          ),
        ];
      }

      return [
        SliverPadding(
          padding: listPadding,
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: AppSpacing.md,
              crossAxisSpacing: AppSpacing.md,
              childAspectRatio: 1.05,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) => _buildCategoryTile(
                context,
                theme,
                semantic,
                categories[index],
                hasQuery: hasQuery,
                isGrid: true,
              ),
              childCount: categories.length,
            ),
          ),
        ),
      ];
    }
    return const [SliverToBoxAdapter(child: SizedBox.shrink())];
  }

  Widget _buildCategoryTile(
    BuildContext context,
    ThemeData theme,
    AppSemanticColors semantic,
    Category category, {
    required bool hasQuery,
    required bool isGrid,
  }) {
    final tint = AppColorPalette.forCategory(
      theme.brightness,
      categoryId: category.id,
      categoryName: category.name,
    );
    final count = category.id != null
        ? (widget.itemCountsByCategoryId[category.id!] ?? 0)
        : 0;
    final matchedCount = category.id != null
        ? (widget.matchedItemCountsByCategoryId[category.id!] ?? 0)
        : 0;
    final desc = category.description?.trim();
    final hasDescription = desc != null && desc.isNotEmpty;

    final badges = Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        Container(
          padding: AppEdgeInsets.chip,
          decoration: BoxDecoration(
            color: semantic.mutedSurface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '$count ${count == 1 ? 'item' : 'items'}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: semantic.subtleText,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (hasQuery && matchedCount > 0)
          Container(
            padding: AppEdgeInsets.chip,
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$matchedCount ${matchedCount == 1 ? 'match' : 'matches'}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );

    final popupMenu = PopupMenuButton<String>(
      padding: EdgeInsets.zero,
      icon: Icon(Icons.more_horiz_rounded, color: semantic.subtleText),
      onSelected: (value) {
        if (value == 'edit') {
          CategoryFormBottomSheet.showEdit(context, category);
        } else if (value == 'delete') {
          _confirmDelete(context, category);
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(value: 'edit', child: Text('Edit')),
        PopupMenuItem(
          value: 'delete',
          child: Text(
            'Delete',
            style: TextStyle(color: theme.colorScheme.error),
          ),
        ),
      ],
    );

    if (!isGrid) {
      return Card(
        key: ValueKey('category_list_card_${category.id ?? category.name}'),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _handleTap(context, category),
          child: Padding(
            padding: AppEdgeInsets.card,
            child: Row(
              children: [
                AppVisualAvatar(
                  imageUri: category.imageUri,
                  defaultIcon: Icons.category_outlined,
                  tintColor: tint,
                  size: 44,
                  borderRadius: 12,
                ),
                AppGap.wMd,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.name ?? 'Unnamed Category',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (hasDescription) ...[
                        AppGap.hXxs,
                        Text(
                          desc,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: semantic.subtleText,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      AppGap.hXs,
                      badges,
                    ],
                  ),
                ),
                popupMenu,
              ],
            ),
          ),
        ),
      );
    }

    return Card(
      key: ValueKey('category_grid_card_${category.id ?? category.name}'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _handleTap(context, category),
        child: Padding(
          padding: AppEdgeInsets.allMd,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppVisualAvatar(
                    imageUri: category.imageUri,
                    defaultIcon: Icons.category_outlined,
                    tintColor: tint,
                    size: 42,
                    borderRadius: 12,
                  ),
                  popupMenu,
                ],
              ),
              const Spacer(),
              Text(
                category.name ?? 'Unnamed Category',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              AppGap.hXs,
              if (hasDescription)
                Text(
                  desc,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: semantic.subtleText,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              AppGap.hSm,
              badges,
            ],
          ),
        ),
      ),
    );
  }
}
