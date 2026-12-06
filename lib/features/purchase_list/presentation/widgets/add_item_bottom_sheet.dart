import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:grocery_planner_app/config/theme/app_color_palette.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/config/theme/app_spacing.dart';
import 'package:grocery_planner_app/features/category/presentation/utils/category_icon_utils.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/blocs/purchase_list_editor/purchase_list_editor_bloc.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/catalog_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_item.dart';
import 'package:grocery_planner_app/features/shared/presentation/utils/catalog_search_utils.dart';
import 'package:grocery_planner_app/features/shared/presentation/utils/product_visual_utils.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_empty_state.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_filter_chip_bar.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_search_bar.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_visual_avatar.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/bottom_sheets/app_bottom_sheet.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/toast/app_toast.dart';

class AddItemBottomSheet extends StatefulWidget {
  final int? listId;

  const AddItemBottomSheet({super.key, this.listId});

  @override
  State<AddItemBottomSheet> createState() => _AddItemBottomSheetState();

  /// Show this bottom sheet
  static Future<void> show(BuildContext context, {int? listId}) {
    return AppBottomSheet.show(
      context: context,
      child: BlocProvider.value(
        value: context.read<PurchaseListEditorBloc>(),
        child: AddItemBottomSheet(listId: listId),
      ),
    );
  }
}

class _AddItemBottomSheetState extends State<AddItemBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  final List<CatalogItem> _selectedCatalogItems = [];
  int? _selectedCategoryId;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CatalogItem> _filterCatalogItems(List<CatalogItem> allItems) {
    final trimmed = _searchQuery.trim().toLowerCase();
    return allItems.where((item) {
      if (_selectedCategoryId != null &&
          item.category?.id != _selectedCategoryId) {
        return false;
      }
      if (trimmed.isNotEmpty) {
        return item.name.toLowerCase().contains(trimmed) ||
            (item.category?.name ?? '').toLowerCase().contains(trimmed);
      }
      return true;
    }).toList();
  }

  List<CatalogItem> _getNewCatalogItems(PurchaseListEditorLoadedState state) {
    final existingCatalogIds =
        state.purchaseList?.purchaseItems
            .map((p) => p.catalogId)
            .whereType<int>()
            .toSet() ??
        {};
    return _selectedCatalogItems
        .where((item) => !existingCatalogIds.contains(item.id))
        .toList();
  }

  void _onCatalogItemSelected(CatalogItem item) {
    setState(() {
      if (_selectedCatalogItems.contains(item)) {
        _selectedCatalogItems.remove(item);
      } else {
        _selectedCatalogItems.add(item);
      }
    });
  }

  void _onAddItems(PurchaseListEditorLoadedState state) {
    if (_selectedCatalogItems.isEmpty || widget.listId == null) return;

    final newCatalogItems = _getNewCatalogItems(state);
    if (newCatalogItems.isEmpty) {
      AppToast.showInfo(context, 'All selected items are already in the list');
      context.pop();
      return;
    }

    final purchaseItems = newCatalogItems.map((catalogItem) {
      return PurchaseItem(
        listId: widget.listId!,
        catalogId: catalogItem.id,
        customName: catalogItem.name,
        quantity: 1.0,
        isPurchased: false,
      );
    }).toList();

    context.read<PurchaseListEditorBloc>().add(
      AddMultipleItemsToPurchaseListEvent(items: purchaseItems),
    );

    final itemCount = newCatalogItems.length;
    AppToast.showSuccess(
      context,
      'Added $itemCount item${itemCount > 1 ? 's' : ''} to the list',
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return BlocListener<PurchaseListEditorBloc, PurchaseListEditorState>(
      listener: (context, state) {
        if (state is PurchaseListEditorErrorState) {
          AppToast.showError(context, 'Error: ${state.message}');
        }
      },
      child: BlocBuilder<PurchaseListEditorBloc, PurchaseListEditorState>(
        builder: (context, state) {
          if (state is! PurchaseListEditorLoadedState) {
            return const AppBottomSheet(
              title: 'Add Items',
              content: Center(child: CircularProgressIndicator()),
            );
          }

          final filteredItems = _filterCatalogItems(state.catalogItems);
          final highlightedCategoryIds =
              CatalogSearchUtils.findMatchingCategoryIds(
                query: _searchQuery,
                categories: state.categories,
                catalogItems: state.catalogItems,
              );
          final hasAlternativeMatchCategories =
              _selectedCategoryId != null &&
              highlightedCategoryIds.any((id) => id != _selectedCategoryId);
          final existingCatalogIds =
              state.purchaseList?.purchaseItems
                  .map((p) => p.catalogId)
                  .whereType<int>()
                  .toSet() ??
              {};
          final newSelected = _getNewCatalogItems(state);

          final chipItems = <AppFilterChipItem<int?>>[
            const AppFilterChipItem<int?>(
              value: null,
              label: 'All',
              icon: Icons.apps_rounded,
            ),
            ...state.categories.map((cat) {
              final visual = ProductVisualUtils.parse(cat.imageUri);
              return AppFilterChipItem<int?>(
                value: cat.id,
                label: cat.name ?? 'Unnamed',
                avatarWidget: visual is EmojiVisual
                    ? Text(visual.emoji, style: const TextStyle(fontSize: 14))
                    : null,
                icon:
                    CategoryIconUtils.parseIconFromUri(cat.imageUri) ??
                    Icons.label_outline_rounded,
              );
            }),
          ];

          return ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.82,
            ),
            child: AppBottomSheet(
              title: 'Add Items from Catalog',
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppSearchBar(
                    controller: _searchController,
                    hintText: 'Search catalog items...',
                    onChanged: (value) {
                      setState(() => _searchQuery = value);
                    },
                  ),
                  if (chipItems.length > 1) ...[
                    AppGap.hMd,
                    AppFilterChipBar<int?>(
                      padding: EdgeInsets.zero,
                      items: chipItems,
                      selectedValue: _selectedCategoryId,
                      highlightedValues: highlightedCategoryIds,
                      onSelected: (catId) {
                        setState(() => _selectedCategoryId = catId);
                      },
                    ),
                  ],
                  AppGap.hMd,
                  Expanded(
                    child: filteredItems.isEmpty
                        ? Center(
                            child: SingleChildScrollView(
                              child: AppEmptyState(
                                icon: Icons.search_off_rounded,
                                title: 'No matching items',
                                description: hasAlternativeMatchCategories
                                    ? 'No matching items in this category. Tap a highlighted category above or All to view matches.'
                                    : 'Try another keyword or clear your category filter.',
                              ),
                            ),
                          )
                        : ClipRect(
                            child: Material(
                              type: MaterialType.transparency,
                              child: ListView.separated(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.xs,
                                ),
                                itemCount: filteredItems.length,
                                separatorBuilder: (_, __) => AppGap.hSm,
                                itemBuilder: (context, index) {
                                  final item = filteredItems[index];
                                  final isSelected = _selectedCatalogItems
                                      .contains(item);
                                  final isAlreadyInList = existingCatalogIds
                                      .contains(item.id);
                                  final tintColor = AppColorPalette.forCategory(
                                    theme.brightness,
                                    categoryId: item.category?.id,
                                    categoryName:
                                        item.category?.name ?? item.name,
                                  );

                                  return Material(
                                    color: isSelected
                                        ? theme.colorScheme.primaryContainer
                                              .withValues(alpha: 0.45)
                                        : Colors.transparent,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      side: BorderSide(
                                        color: isSelected
                                            ? theme.colorScheme.primary
                                            : semantic.cardBorder,
                                      ),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: ListTile(
                                      dense: true,
                                      leading: AppVisualAvatar(
                                        imageUri: item.imageUri,
                                        fallbackImageUri:
                                            item.category?.imageUri,
                                        defaultIcon: Icons.inventory_2_outlined,
                                        tintColor: tintColor,
                                        size: 36,
                                        borderRadius: 10,
                                        animate: false,
                                      ),
                                      title: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              item.name,
                                              style: theme.textTheme.bodyMedium
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            ),
                                          ),
                                          if (isAlreadyInList)
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: AppSpacing.sm,
                                                    vertical: AppSpacing.xxs,
                                                  ),
                                              decoration: BoxDecoration(
                                                color:
                                                    semantic.warningContainer,
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: Text(
                                                'In List',
                                                style: theme
                                                    .textTheme
                                                    .labelSmall
                                                    ?.copyWith(
                                                      color: semantic.warning,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      subtitle: Text(
                                        '${item.category?.name ?? 'Uncategorized'} • ${item.defaultUnit ?? 'pcs'}',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: semantic.subtleText,
                                            ),
                                      ),
                                      onTap: isAlreadyInList
                                          ? null
                                          : () => _onCatalogItemSelected(item),
                                      trailing: isAlreadyInList
                                          ? null
                                          : Icon(
                                              isSelected
                                                  ? Icons.check_circle_rounded
                                                  : Icons
                                                        .add_circle_outline_rounded,
                                              color: isSelected
                                                  ? theme.colorScheme.primary
                                                  : semantic.subtleText,
                                            ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                  ),
                  if (_selectedCatalogItems.isNotEmpty) ...[
                    AppGap.hMd,
                    Container(
                      padding: AppEdgeInsets.cardCompact,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer.withValues(
                          alpha: 0.6,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.checklist_rounded,
                            size: 18,
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                          AppGap.wSm,
                          Expanded(
                            child: Text(
                              '${newSelected.length} new item${newSelected.length == 1 ? '' : 's'} ready to add',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              setState(() => _selectedCatalogItems.clear());
                            },
                            child: const Text('Clear'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              actions: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => context.pop(),
                    child: const Text('Cancel'),
                  ),
                  AppGap.wMd,
                  FilledButton(
                    onPressed: newSelected.isNotEmpty
                        ? () => _onAddItems(state)
                        : null,
                    child: Text(
                      newSelected.isEmpty
                          ? 'Select Items'
                          : 'Add ${newSelected.length} Item${newSelected.length == 1 ? '' : 's'}',
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
