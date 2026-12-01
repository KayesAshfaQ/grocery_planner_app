import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/features/category/presentation/blocs/category_bloc.dart';
import 'package:grocery_planner_app/features/category/presentation/utils/category_icon_utils.dart';
import 'package:grocery_planner_app/features/category/presentation/widgets/category_form_bottom_sheet.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/category.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_empty_state.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_search_bar.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/dialogs/delete_confirmation_dialog.dart';

/// Grid-based Category management view embedded inside [CatalogPage].
class CategoriesTabView extends StatefulWidget {
  /// Optional map of categoryId -> number of catalog items in that category.
  final Map<int, int> itemCountsByCategoryId;

  const CategoriesTabView({super.key, this.itemCountsByCategoryId = const {}});

  @override
  State<CategoriesTabView> createState() => _CategoriesTabViewState();
}

class _CategoriesTabViewState extends State<CategoriesTabView> {
  final TextEditingController _searchController = TextEditingController();

  static const List<Color> _cardPalette = [
    Color(0xFF00C97B),
    Color(0xFF0EA5E9),
    Color(0xFFF59E0B),
    Color(0xFF8B5CF6),
    Color(0xFFEC4899),
    Color(0xFF14B8A6),
    Color(0xFFF97316),
    Color(0xFF6366F1),
  ];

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: AppSearchBar(
            controller: _searchController,
            hintText: 'Search categories...',
            onChanged: (query) {
              context.read<CategoryBloc>().add(SearchCategoriesEvent(query));
            },
          ),
        ),
        Expanded(
          child: BlocBuilder<CategoryBloc, CategoryState>(
            builder: (context, state) {
              if (state is CategoryLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is CategoryError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      state.message,
                      style: TextStyle(color: theme.colorScheme.error),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
              if (state is CategoryLoaded) {
                final categories = state.categories;
                if (categories.isEmpty) {
                  return AppEmptyState(
                    icon: Icons.category_outlined,
                    title: state.searchQuery.isNotEmpty
                        ? 'No matching categories'
                        : 'No categories yet',
                    description: state.searchQuery.isNotEmpty
                        ? 'Try a different search term or clear your search.'
                        : 'Organize your catalog by adding grocery categories.',
                    actionLabel: state.searchQuery.isEmpty
                        ? 'Add Category'
                        : null,
                    onAction: state.searchQuery.isEmpty
                        ? () => CategoryFormBottomSheet.showAdd(context)
                        : null,
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.08,
                  ),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    final tint =
                        _cardPalette[(category.id ?? index).abs() %
                            _cardPalette.length];
                    final icon =
                        CategoryIconUtils.parseIconFromUri(category.imageUri) ??
                        Icons.category_outlined;
                    final count = category.id != null
                        ? (widget.itemCountsByCategoryId[category.id!] ?? 0)
                        : 0;

                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () =>
                            CategoryFormBottomSheet.showEdit(context, category),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: tint.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(icon, color: tint, size: 22),
                                  ),
                                  PopupMenuButton<String>(
                                    padding: EdgeInsets.zero,
                                    icon: Icon(
                                      Icons.more_horiz_rounded,
                                      color: semantic.subtleText,
                                    ),
                                    onSelected: (value) {
                                      if (value == 'edit') {
                                        CategoryFormBottomSheet.showEdit(
                                          context,
                                          category,
                                        );
                                      } else if (value == 'delete') {
                                        _confirmDelete(context, category);
                                      }
                                    },
                                    itemBuilder: (context) => [
                                      const PopupMenuItem(
                                        value: 'edit',
                                        child: Text('Edit'),
                                      ),
                                      PopupMenuItem(
                                        value: 'delete',
                                        child: Text(
                                          'Delete',
                                          style: TextStyle(
                                            color: theme.colorScheme.error,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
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
                              const SizedBox(height: 4),
                              if ((category.description ?? '')
                                  .trim()
                                  .isNotEmpty)
                                Text(
                                  category.description!.trim(),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: semantic.subtleText,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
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
                            ],
                          ),
                        ),
                      ),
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
  }
}
