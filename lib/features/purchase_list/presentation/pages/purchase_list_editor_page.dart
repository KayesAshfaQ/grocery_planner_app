import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:grocery_planner_app/config/theme/app_color_palette.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/config/theme/app_spacing.dart';
import 'package:grocery_planner_app/core/di/service_locator.dart';
import 'package:grocery_planner_app/core/event/app_event_bus.dart';
import 'package:grocery_planner_app/core/services/user_settings_service.dart';
import 'package:grocery_planner_app/features/category/presentation/utils/category_icon_utils.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/remove_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/update_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/blocs/purchase_list_editor/purchase_list_editor_bloc.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/utils/price_input_utils.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/utils/quantity_step_utils.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/widgets/add_item_bottom_sheet.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/widgets/purchase_list_card.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/widgets/purchase_list_form_bottom_sheet.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/widgets/quantity_update_bottom_sheet.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/catalog_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/category.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_list.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_empty_state.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_section_header.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_visual_avatar.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/dialogs/delete_confirmation_dialog.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/toast/app_toast.dart';
import 'package:intl/intl.dart';

/// Page for viewing and editing items in a [PurchaseList] with category
/// grouping, swipe-to-purchase/delete, and inline quantity steppers.
class PurchaseListEditorPage extends StatefulWidget {
  final int? listId;
  final PurchaseList? initialList;

  const PurchaseListEditorPage({super.key, this.listId, this.initialList});

  /// Route path for this page (relative to parent)
  static const String routePath = 'editor';

  /// Factory method that creates the page wrapped with necessary BlocProviders
  static Widget create({required int id, PurchaseList? initialList}) {
    return BlocProvider(
      create: (_) =>
          sl<PurchaseListEditorBloc>()..add(LoadInitialDataEvent(id: id)),
      child: PurchaseListEditorPage(listId: id, initialList: initialList),
    );
  }

  @override
  State<PurchaseListEditorPage> createState() => _PurchaseListEditorPageState();
}

class _PurchaseListEditorPageState extends State<PurchaseListEditorPage> {
  String _resolveCurrency(PurchaseList? list) {
    final explicit = list?.currencySymbol?.trim();
    if (explicit != null && explicit.isNotEmpty) {
      return explicit;
    }
    if (sl.isRegistered<UserSettingsService>()) {
      return UserSettingsService.instance.defaultCurrency;
    }
    return '\$';
  }

  void _showAddItemBottomSheet(BuildContext context, int listId) {
    AddItemBottomSheet.show(context, listId: listId);
  }

  void _showQuantityUpdateBottomSheet(
    BuildContext context,
    PurchaseItem item, {
    required String currencySymbol,
    String? unit,
  }) {
    QuantityUpdateBottomSheet.show(
      context,
      item: item,
      currencySymbol: currencySymbol,
      unit: unit,
      onUpdate: (updatedItem) {
        context.read<PurchaseListEditorBloc>().add(
          UpdatePurchaseItemEvent(item: updatedItem),
        );
      },
    );
  }

  void _togglePurchased(BuildContext context, PurchaseItem item) {
    HapticFeedback.selectionClick();
    final nextPurchased = !item.isPurchased;
    final updatedItem = item.copyWith(
      isPurchased: nextPurchased,
      purchasedAt: nextPurchased ? DateTime.now().toIso8601String() : null,
      clearPurchasedAt: !nextPurchased,
    );
    context.read<PurchaseListEditorBloc>().add(
      UpdatePurchaseItemEvent(item: updatedItem),
    );
  }

  void _stepQuantity(
    BuildContext context,
    PurchaseItem item,
    String? unit,
    bool isIncrement,
  ) {
    final nextQuantity = isIncrement
        ? QuantityStepUtils.increment(item.quantity, unit)
        : QuantityStepUtils.decrement(item.quantity, unit);
    if (nextQuantity == item.quantity) return;
    HapticFeedback.selectionClick();
    context.read<PurchaseListEditorBloc>().add(
      UpdatePurchaseItemEvent(item: item.copyWith(quantity: nextQuantity)),
    );
  }

  Future<void> _confirmDeleteList(
    BuildContext context,
    PurchaseList purchaseList,
  ) async {
    final listId = purchaseList.id;
    if (listId == null) return;

    final bloc = context.read<PurchaseListEditorBloc>();
    int linkedScheduleCount = 0;

    if (sl.isRegistered<RemovePurchaseListUsecase>()) {
      final countResult = await sl<RemovePurchaseListUsecase>()
          .getLinkedScheduleCount(listId);
      countResult.fold((_) {}, (count) => linkedScheduleCount = count);
    }

    if (!context.mounted) return;

    final listName = purchaseList.name?.trim().isNotEmpty == true
        ? '"${purchaseList.name}"'
        : 'this shopping list';
    final warningSuffix = linkedScheduleCount > 0
        ? '\n\nThis will also remove $linkedScheduleCount linked shopping ${linkedScheduleCount == 1 ? 'trip' : 'trips'} and cancel ${linkedScheduleCount == 1 ? 'its' : 'their'} reminders.'
        : '\n\nAll items inside this list will be permanently deleted.';

    final shouldDelete = await DeleteConfirmationDialog.show(
      context,
      title: 'Delete Shopping List',
      content: 'Are you sure you want to delete $listName?$warningSuffix',
    );

    if (shouldDelete == true && !bloc.isClosed) {
      bloc.add(DeletePurchaseListFromEditorEvent(id: listId));
    }
  }

  void _showEditListBottomSheet(
    BuildContext context,
    PurchaseList purchaseList,
  ) {
    final bloc = context.read<PurchaseListEditorBloc>();
    PurchaseListFormBottomSheet.showEdit(
      context,
      purchaseList,
      onSubmit: (updatedList) {
        if (!bloc.isClosed) {
          bloc.add(UpdatePurchaseListMetadataEvent(list: updatedList));
        }
      },
    );
  }

  void _toggleListCompletion(BuildContext context, PurchaseList purchaseList) {
    final bloc = context.read<PurchaseListEditorBloc>();
    final nextCompleted = !(purchaseList.isCompleted ?? false);
    bloc.add(SetPurchaseListCompletionEvent(isCompleted: nextCompleted));

    if (nextCompleted && purchaseList.purchaseItems.isEmpty) {
      AppToast.showWarning(
        context,
        'Marked as purchased (no items added yet)',
        actionLabel: 'Undo',
        onAction: () {
          if (!bloc.isClosed) {
            bloc.add(const SetPurchaseListCompletionEvent(isCompleted: false));
          }
        },
      );
    } else {
      AppToast.showSuccess(
        context,
        nextCompleted ? 'List marked as Purchased' : 'List moved to To Buy',
      );
    }
  }

  void _removeItemWithUndo(BuildContext context, PurchaseItem item) {
    if (item.id == null) return;
    final bloc = context.read<PurchaseListEditorBloc>();
    bloc.add(RemoveItemFromPurchaseListEvent(id: item.id!));

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Removed ${item.customName ?? 'item'}'),
        persist: false,
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () {
            if (bloc.isClosed) return;
            bloc.add(
              AddItemToPurchaseListEvent(
                item: PurchaseItem(
                  listId: item.listId,
                  catalogId: item.catalogId,
                  customName: item.customName,
                  quantity: item.quantity,
                  unitPrice: item.unitPrice,
                  unit: item.unit,
                  note: item.note,
                  isPurchased: item.isPurchased,
                  purchasedAt: item.purchasedAt,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PurchaseListEditorBloc, PurchaseListEditorState>(
      listener: (context, state) {
        if (state is PurchaseListDeletedState) {
          AppToast.showSuccess(context, 'Shopping list deleted');
          if (context.canPop()) {
            context.pop();
          } else {
            Navigator.of(context).maybePop();
          }
        } else if (state is PurchaseListEditorErrorState) {
          AppToast.showError(context, state.message);
        } else if (state is PurchaseListEditorLoadedState) {
          if (state.feedbackMessage != null) {
            if (state.isErrorFeedback) {
              AppToast.showError(context, state.feedbackMessage!);
            } else {
              AppToast.showSuccess(context, state.feedbackMessage!);
            }
          }
          if (state.justAutoCompleted) {
            final editorBloc = context.read<PurchaseListEditorBloc>();
            final completedList = state.purchaseList;
            AppToast.showSuccess(
              context,
              'All items purchased — list marked as Purchased',
              duration: const Duration(seconds: 4),
              actionLabel: 'Cancel',
              onAction: () {
                if (mounted && !editorBloc.isClosed) {
                  editorBloc.add(
                    const SetPurchaseListCompletionEvent(isCompleted: false),
                  );
                } else if (completedList != null &&
                    sl.isRegistered<UpdatePurchaseListUsecase>()) {
                  unawaited(
                    sl<UpdatePurchaseListUsecase>()(
                      completedList.copyWith(isCompleted: false),
                    ).then((_) {
                      if (sl.isRegistered<AppEventBus>()) {
                        sl<AppEventBus>().fire(
                          const SetPurchaseListCompletionEvent(
                            isCompleted: false,
                          ),
                        );
                      }
                    }),
                  );
                }
              },
            );
          }
        }
      },
      builder: (context, state) {
        PurchaseList? purchaseList = widget.initialList;
        if (state is PurchaseListEditorLoadedState) {
          purchaseList = state.purchaseList;
        }

        final title = purchaseList?.name?.trim().isNotEmpty == true
            ? purchaseList!.name!
            : 'Shopping List';

        final isCompleted = purchaseList?.isCompleted == true;

        return Scaffold(
          appBar: AppBar(
            title: Text(title),
            leading: IconButton(
              tooltip: 'Back',
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => context.pop(),
            ),
            actions: [
              if (purchaseList != null)
                PopupMenuButton<String>(
                  tooltip: 'List actions',
                  icon: const Icon(Icons.more_vert_rounded),
                  onSelected: (value) {
                    if (value == 'edit') {
                      _showEditListBottomSheet(context, purchaseList!);
                    } else if (value == 'toggle_completion') {
                      _toggleListCompletion(context, purchaseList!);
                    } else if (value == 'delete') {
                      _confirmDeleteList(context, purchaseList!);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem<String>(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 18),
                          AppGap.wSm,
                          Text('Edit List'),
                        ],
                      ),
                    ),
                    PopupMenuItem<String>(
                      value: 'toggle_completion',
                      child: Row(
                        children: [
                          Icon(
                            isCompleted
                                ? Icons.undo_rounded
                                : Icons.check_circle_outline_rounded,
                            size: 18,
                          ),
                          AppGap.wSm,
                          Text(
                            isCompleted ? 'Move to To Buy' : 'Mark Purchased',
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem<String>(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline_rounded,
                            size: 18,
                            color: Theme.of(context).colorScheme.error,
                          ),
                          AppGap.wSm,
                          Text(
                            'Delete List',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'purchase_list_editor_fab',
            onPressed: () {
              if (state is PurchaseListEditorLoadedState) {
                final listId = state.purchaseList?.id;
                if (listId != null) {
                  _showAddItemBottomSheet(context, listId);
                }
              }
            },
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Items'),
          ),
          body: _buildBody(context, state, purchaseList),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    PurchaseListEditorState state,
    PurchaseList? purchaseList,
  ) {
    if (state is PurchaseListEditorInitialState ||
        state is PurchaseListEditorLoadingState) {
      if (widget.initialList != null) {
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageHorizontal,
                  AppSpacing.sm,
                  AppSpacing.pageHorizontal,
                  AppSpacing.md,
                ),
                child: PurchaseListCard(
                  purchaseList: widget.initialList!,
                  showOverflowMenu: false,
                  enableHero: true,
                ),
              ),
            ),
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            ),
          ],
        );
      }
      return const Center(child: CircularProgressIndicator());
    }

    if (state is PurchaseListEditorLoadedState && purchaseList != null) {
      return _buildLoadedBody(context, state, purchaseList);
    }

    final theme = Theme.of(context);
    final errorMessage = state is PurchaseListEditorErrorState
        ? state.message
        : 'Failed to load shopping list. Please try again.';
    final retryId = widget.listId;

    return Center(
      child: Padding(
        padding: AppEdgeInsets.allXl,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 56,
              color: theme.colorScheme.error,
            ),
            AppGap.hLg,
            Text(
              errorMessage,
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            if (retryId != null) ...[
              AppGap.hLg,
              FilledButton.icon(
                onPressed: () {
                  context.read<PurchaseListEditorBloc>().add(
                    LoadInitialDataEvent(id: retryId),
                  );
                },
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLoadedBody(
    BuildContext context,
    PurchaseListEditorLoadedState state,
    PurchaseList purchaseList,
  ) {
    final catalogById = <int, CatalogItem>{
      for (final c in state.catalogItems)
        if (c.id != null) c.id!: c,
    };
    final categoryById = <int, Category>{
      for (final cat in state.categories)
        if (cat.id != null) cat.id!: cat,
    };

    final items = purchaseList.purchaseItems;
    final grouped = <String, _CategoryGroup>{};

    for (final item in items) {
      final catalogItem = item.catalogId != null
          ? catalogById[item.catalogId!]
          : null;
      final categoryId = catalogItem?.category?.id;
      final category =
          (categoryId != null ? categoryById[categoryId] : null) ??
          catalogItem?.category;
      final categoryName = category?.name?.trim().isNotEmpty == true
          ? category!.name!.trim()
          : 'Uncategorized';

      grouped.putIfAbsent(
        categoryName,
        () => _CategoryGroup(
          categoryId: category?.id,
          name: categoryName,
          imageUri: category?.imageUri,
          icon:
              CategoryIconUtils.parseIconFromUri(category?.imageUri) ??
              (categoryName == 'Uncategorized'
                  ? Icons.shopping_basket_outlined
                  : Icons.label_outline_rounded),
          items: [],
        ),
      );
      final effectiveUnit = (item.unit?.trim().isNotEmpty == true)
          ? item.unit!.trim()
          : catalogItem?.defaultUnit;
      grouped[categoryName]!.items.add(
        _ItemWithMeta(item: item, unit: effectiveUnit),
      );
    }

    final sortedGroups = grouped.values.toList()
      ..sort((a, b) {
        if (a.name == 'Uncategorized') return 1;
        if (b.name == 'Uncategorized') return -1;
        return a.name.compareTo(b.name);
      });

    for (final group in sortedGroups) {
      group.items.sort((a, b) {
        if (a.item.isPurchased == b.item.isPurchased) return 0;
        return a.item.isPurchased ? 1 : -1;
      });
    }

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageHorizontal,
              AppSpacing.sm,
              AppSpacing.pageHorizontal,
              AppSpacing.md,
            ),
            child: PurchaseListCard(
              purchaseList: purchaseList,
              showOverflowMenu: false,
              enableHero: true,
            ),
          ),
        ),
        if (items.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: AppEmptyState(
              icon: Icons.shopping_cart_outlined,
              title: 'No items in this list yet',
              description:
                  'Tap Add Items below to pick groceries from your catalog.',
              actionLabel: 'Add Items',
              onAction: () {
                if (purchaseList.id != null) {
                  _showAddItemBottomSheet(context, purchaseList.id!);
                }
              },
            ),
          )
        else ...[
          for (final group in sortedGroups) ...[
            SliverToBoxAdapter(
              child: Builder(
                builder: (context) {
                  final iconColor = group.name == 'Uncategorized'
                      ? null
                      : AppColorPalette.forCategory(
                          Theme.of(context).brightness,
                          categoryId: group.categoryId,
                          categoryName: group.name,
                        );
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pageHorizontal,
                      AppSpacing.md,
                      AppSpacing.pageHorizontal,
                      AppSpacing.xs,
                    ),
                    child: AppSectionHeader(
                      title: group.name,
                      leadingWidget: AppVisualAvatar(
                        imageUri: group.imageUri,
                        defaultIcon: group.icon,
                        tintColor:
                            iconColor ?? context.semanticColors.subtleText,
                        size: 30,
                        borderRadius: 8,
                        animate: false,
                      ),
                      iconColor: iconColor,
                      subtitle:
                          '${group.items.where((i) => i.item.isPurchased).length}/${group.items.length} bought',
                    ),
                  );
                },
              ),
            ),
            SliverPadding(
              padding: AppEdgeInsets.horizontalLg,
              sliver: SliverList.separated(
                itemCount: group.items.length,
                separatorBuilder: (_, __) => AppGap.hSm,
                itemBuilder: (context, index) {
                  final entry = group.items[index];
                  final resolvedCurrency = _resolveCurrency(purchaseList);
                  return _PurchaseChecklistTile(
                    item: entry.item,
                    unit: entry.unit,
                    currencySymbol: resolvedCurrency,
                    onTogglePurchased: () =>
                        _togglePurchased(context, entry.item),
                    onTap: () => _showQuantityUpdateBottomSheet(
                      context,
                      entry.item,
                      currencySymbol: resolvedCurrency,
                      unit: entry.unit,
                    ),
                    onIncrement: () =>
                        _stepQuantity(context, entry.item, entry.unit, true),
                    onDecrement: () =>
                        _stepQuantity(context, entry.item, entry.unit, false),
                    onDelete: () => _removeItemWithUndo(context, entry.item),
                  );
                },
              ),
            ),
          ],
          const SliverToBoxAdapter(
            child: SizedBox(height: AppSpacing.fabBottomClearance),
          ),
        ],
      ],
    );
  }
}

class _PurchaseChecklistTile extends StatelessWidget {
  final PurchaseItem item;
  final String? unit;
  final String currencySymbol;
  final VoidCallback onTogglePurchased;
  final VoidCallback onTap;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onDelete;

  const _PurchaseChecklistTile({
    required this.item,
    required this.unit,
    required this.currencySymbol,
    required this.onTogglePurchased,
    required this.onTap,
    required this.onIncrement,
    required this.onDecrement,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final formattedQty = QuantityStepUtils.formatQuantity(item.quantity);
    final trimmedUnit = unit?.trim();
    final hasUnit = trimmedUnit != null && trimmedUnit.isNotEmpty;
    final unitSuffix = hasUnit ? ' $trimmedUnit' : '';
    final unitLabel = hasUnit ? trimmedUnit : 'unit';
    final canDecrement =
        item.quantity > QuantityStepUtils.stepperMinForUnit(trimmedUnit);
    final note = item.note?.trim();
    final hasPrice = item.unitPrice != null && item.unitPrice! > 0;
    final currencyFormat = NumberFormat.currency(
      symbol: currencySymbol,
      decimalDigits: 2,
    );
    final lineTotal = hasPrice
        ? PriceInputUtils.totalPriceFromUnit(item.unitPrice!, item.quantity)
        : null;

    final swipeBg = item.isPurchased ? semantic.warning : semantic.success;
    final swipeFg = item.isPurchased ? semantic.onWarning : semantic.onSuccess;

    return Dismissible(
      key: ValueKey('purchase_item_${item.id ?? item.hashCode}'),
      background: Container(
        decoration: BoxDecoration(
          color: swipeBg,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Row(
          children: [
            Icon(
              item.isPurchased ? Icons.undo_rounded : Icons.check_rounded,
              color: swipeFg,
            ),
            AppGap.wSm,
            Text(
              item.isPurchased ? 'Mark Unpurchased' : 'Mark Purchased',
              style: TextStyle(color: swipeFg, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
      secondaryBackground: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.error,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              'Delete',
              style: TextStyle(
                color: theme.colorScheme.onError,
                fontWeight: FontWeight.w600,
              ),
            ),
            AppGap.wSm,
            Icon(
              Icons.delete_outline_rounded,
              color: theme.colorScheme.onError,
            ),
          ],
        ),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          onTogglePurchased();
          return false;
        }
        return true;
      },
      onDismissed: (_) => onDelete(),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xs,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Semantics(
                  label: item.isPurchased
                      ? 'Mark ${item.customName ?? 'item'} as unpurchased'
                      : 'Mark ${item.customName ?? 'item'} as purchased',
                  checked: item.isPurchased,
                  button: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onTogglePurchased,
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: Center(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: item.isPurchased
                                  ? semantic.success
                                  : semantic.subtleText,
                              width: 2,
                            ),
                            color: item.isPurchased
                                ? semantic.success
                                : Colors.transparent,
                          ),
                          child: item.isPurchased
                              ? Icon(
                                  Icons.check_rounded,
                                  color: semantic.onSuccess,
                                  size: 16,
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                ),
                AppGap.wXs,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.customName ?? 'Item #${item.catalogId ?? 'N/A'}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          decoration: item.isPurchased
                              ? TextDecoration.lineThrough
                              : null,
                          color: item.isPurchased
                              ? semantic.subtleText
                              : theme.colorScheme.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      AppGap.hXxs,
                      if (hasPrice && lineTotal != null)
                        item.quantity != 1.0
                            ? Wrap(
                                spacing: AppSpacing.xs,
                                runSpacing: AppSpacing.xxs,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    currencyFormat.format(lineTotal),
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: item.isPurchased
                                              ? semantic.subtleText
                                              : theme.colorScheme.onSurface,
                                          decoration: item.isPurchased
                                              ? TextDecoration.lineThrough
                                              : null,
                                        ),
                                  ),
                                  Text(
                                    '• ${PriceInputUtils.formatUnitPrice(item.unitPrice!, currencySymbol, currencyFormat)} / $unitLabel',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: semantic.subtleText,
                                    ),
                                  ),
                                ],
                              )
                            : Text(
                                '${PriceInputUtils.formatUnitPrice(item.unitPrice!, currencySymbol, currencyFormat)} / $unitLabel',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: item.isPurchased
                                      ? semantic.subtleText
                                      : theme.colorScheme.onSurface,
                                ),
                              )
                      else
                        Text(
                          'Tap to set price',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: semantic.subtleText,
                          ),
                        ),
                      if (note != null && note.isNotEmpty) ...[
                        AppGap.hXxs,
                        Text(
                          note,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: semantic.subtleText,
                            fontStyle: FontStyle.italic,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                AppGap.wSm,
                if (!item.isPurchased)
                  Container(
                    constraints: const BoxConstraints(minHeight: 34),
                    decoration: BoxDecoration(
                      color: semantic.mutedSurface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: semantic.cardBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Semantics(
                          button: true,
                          enabled: canDecrement,
                          label:
                              'Decrease quantity for ${item.customName ?? 'item'}',
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: canDecrement ? onDecrement : null,
                            child: Padding(
                              padding: AppEdgeInsets.chip,
                              child: Icon(
                                Icons.remove_rounded,
                                size: 16,
                                color: canDecrement
                                    ? theme.colorScheme.onSurface
                                    : semantic.subtleText.withValues(
                                        alpha: 0.4,
                                      ),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: AppEdgeInsets.horizontalXs,
                          child: Text(
                            '$formattedQty$unitSuffix',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Semantics(
                          button: true,
                          enabled: true,
                          label:
                              'Increase quantity for ${item.customName ?? 'item'}',
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: onIncrement,
                            child: Padding(
                              padding: AppEdgeInsets.chip,
                              child: Icon(Icons.add_rounded, size: 16),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Container(
                    constraints: const BoxConstraints(minHeight: 34),
                    padding: AppEdgeInsets.chip,
                    decoration: BoxDecoration(
                      color: semantic.successContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      widthFactor: 1.0,
                      child: Text(
                        '$formattedQty$unitSuffix',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: semantic.onSuccessContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryGroup {
  final int? categoryId;
  final String name;
  final String? imageUri;
  final IconData icon;
  final List<_ItemWithMeta> items;

  _CategoryGroup({
    this.categoryId,
    required this.name,
    this.imageUri,
    required this.icon,
    required this.items,
  });
}

class _ItemWithMeta {
  final PurchaseItem item;
  final String? unit;

  const _ItemWithMeta({required this.item, this.unit});
}
