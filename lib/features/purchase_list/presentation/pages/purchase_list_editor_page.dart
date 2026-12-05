import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/core/di/service_locator.dart';
import 'package:grocery_planner_app/core/event/app_event_bus.dart';
import 'package:grocery_planner_app/core/extensions/datetime_extension.dart';
import 'package:grocery_planner_app/core/services/user_settings_service.dart';
import 'package:grocery_planner_app/features/category/presentation/utils/category_icon_utils.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/update_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/blocs/purchase_list_editor/purchase_list_editor_bloc.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/utils/price_input_utils.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/utils/quantity_step_utils.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/widgets/add_item_bottom_sheet.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/widgets/quantity_update_bottom_sheet.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/catalog_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/category.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_list.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_empty_state.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_progress_bar.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_section_header.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/toast/app_toast.dart';
import 'package:intl/intl.dart';

/// Page for viewing and editing items in a [PurchaseList] with category
/// grouping, swipe-to-purchase/delete, and inline quantity steppers.
class PurchaseListEditorPage extends StatefulWidget {
  final int? listId;

  const PurchaseListEditorPage({super.key, this.listId});

  /// Route path for this page (relative to parent)
  static const String routePath = 'editor';

  /// Factory method that creates the page wrapped with necessary BlocProviders
  static Widget create({required int id}) {
    return BlocProvider(
      create: (_) =>
          sl<PurchaseListEditorBloc>()..add(LoadInitialDataEvent(id: id)),
      child: PurchaseListEditorPage(listId: id),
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

  void _toggleListCompletion(BuildContext context, PurchaseList purchaseList) {
    final bloc = context.read<PurchaseListEditorBloc>();
    final nextCompleted = !(purchaseList.isCompleted ?? false);
    bloc.add(SetPurchaseListCompletionEvent(isCompleted: nextCompleted));

    if (nextCompleted && purchaseList.purchaseItems.isEmpty) {
      AppToast.showCustom(
        context,
        'Marked as purchased (no items added yet)',
        backgroundColor: Colors.orange,
        icon: Icons.info_outline_rounded,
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
        if (state is PurchaseListEditorErrorState) {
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
            AppToast.showCustom(
              context,
              'All items purchased — list marked as Purchased',
              backgroundColor: context.semanticColors.success,
              icon: Icons.check_circle_rounded,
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
        PurchaseList? purchaseList;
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
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => context.pop(),
            ),
            actions: [
              if (purchaseList != null)
                PopupMenuButton<String>(
                  tooltip: 'List actions',
                  icon: const Icon(Icons.more_vert_rounded),
                  onSelected: (value) {
                    if (value == 'toggle_completion') {
                      _toggleListCompletion(context, purchaseList!);
                    }
                  },
                  itemBuilder: (context) => [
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
                          const SizedBox(width: 10),
                          Text(
                            isCompleted ? 'Move to To Buy' : 'Mark Purchased',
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
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 56,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              errorMessage,
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            if (retryId != null) ...[
              const SizedBox(height: 16),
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
          name: categoryName,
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
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: _SummaryHeaderCard(purchaseList: purchaseList),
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
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                child: AppSectionHeader(
                  title: group.name,
                  leadingIcon: group.icon,
                  subtitle:
                      '${group.items.where((i) => i.item.isPurchased).length}/${group.items.length} bought',
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList.separated(
                itemCount: group.items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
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
          const SliverToBoxAdapter(child: SizedBox(height: 96)),
        ],
      ],
    );
  }
}

class _SummaryHeaderCard extends StatelessWidget {
  final PurchaseList purchaseList;

  const _SummaryHeaderCard({required this.purchaseList});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final symbol = purchaseList.currencySymbol?.trim().isNotEmpty == true
        ? purchaseList.currencySymbol!
        : UserSettingsService.instance.defaultCurrency;
    final currencyFormat = NumberFormat.currency(
      symbol: symbol,
      decimalDigits: 2,
    );

    final items = purchaseList.purchaseItems;
    final completedCount = items.where((i) => i.isPurchased).length;
    final totalCount = items.length;
    final purchasedSpent = items
        .where((i) => i.isPurchased && i.unitPrice != null)
        .fold<double>(
          0.0,
          (sum, i) =>
              sum +
              PriceInputUtils.totalPriceFromUnit(i.unitPrice!, i.quantity),
        );
    final unpurchasedEstimated = items
        .where((i) => !i.isPurchased && i.unitPrice != null)
        .fold<double>(
          0.0,
          (sum, i) =>
              sum +
              PriceInputUtils.totalPriceFromUnit(i.unitPrice!, i.quantity),
        );
    final totalEstimated = purchasedSpent + unpurchasedEstimated;
    final budget = purchaseList.budget;
    final hasBudget = budget != null && budget > 0;
    final progress = hasBudget ? purchasedSpent / budget : 0.0;
    final remaining = hasBudget ? budget - purchasedSpent : 0.0;

    final isCompleted = purchaseList.isCompleted == true;
    final isInProgress = !isCompleted && completedCount > 0;

    final Color statusColor;
    final Color statusBg;
    final String statusLabel;
    if (isCompleted) {
      statusColor = semantic.success;
      statusBg = semantic.successContainer;
      statusLabel = 'Purchased';
    } else if (isInProgress) {
      statusColor = semantic.warning;
      statusBg = semantic.warningContainer;
      statusLabel = 'In Progress';
    } else {
      statusColor = theme.colorScheme.primary;
      statusBg = theme.colorScheme.primaryContainer;
      statusLabel = 'To Buy';
    }

    Color progressColor = semantic.success;
    if (progress > 1.0) {
      progressColor = semantic.overBudget;
    } else if (progress >= 0.8) {
      progressColor = semantic.warning;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (purchaseList.note?.trim().isNotEmpty == true)
                        Text(
                          purchaseList.note!.trim(),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: semantic.subtleText,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      if (purchaseList.createdAt != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          'Created ${purchaseList.createdAt!.relativeTime}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: semantic.subtleText,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: statusBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        statusLabel,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: (completedCount == totalCount && totalCount > 0)
                            ? semantic.successContainer
                            : theme.colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$completedCount / $totalCount bought',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color:
                              (completedCount == totalCount && totalCount > 0)
                              ? semantic.success
                              : theme.colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Spent: ${currencyFormat.format(purchasedSpent)}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: hasBudget
                        ? progressColor
                        : theme.colorScheme.primary,
                  ),
                ),
                if (hasBudget)
                  Text(
                    remaining >= 0
                        ? '${currencyFormat.format(remaining)} left'
                        : '${currencyFormat.format(remaining.abs())} over',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: remaining >= 0
                          ? semantic.success
                          : semantic.overBudget,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                else
                  Text(
                    'No budget set',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: semantic.subtleText,
                    ),
                  ),
              ],
            ),
            if (unpurchasedEstimated > 0) ...[
              const SizedBox(height: 2),
              Text(
                'Est. total: ${currencyFormat.format(totalEstimated)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: semantic.subtleText,
                ),
              ),
            ],
            if (hasBudget) ...[
              const SizedBox(height: 8),
              AppProgressBar(
                value: progress,
                height: 8,
                color: progressColor,
                useTintedTrack: true,
                semanticsLabel: 'Budget used',
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Budget: ${currencyFormat.format(budget)}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: semantic.subtleText,
                    ),
                  ),
                  Text(
                    '${(progress * 100).toStringAsFixed(0)}% used',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: progressColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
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

    return Dismissible(
      key: ValueKey('purchase_item_${item.id ?? item.hashCode}'),
      background: Container(
        decoration: BoxDecoration(
          color: semantic.success,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            Icon(
              item.isPurchased ? Icons.undo_rounded : Icons.check_rounded,
              color: semantic.onSuccess,
            ),
            const SizedBox(width: 8),
            Text(
              item.isPurchased ? 'Mark Unpurchased' : 'Mark Purchased',
              style: TextStyle(
                color: semantic.onSuccess,
                fontWeight: FontWeight.w600,
              ),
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
        padding: const EdgeInsets.symmetric(horizontal: 20),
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
            const SizedBox(width: 8),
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
            padding: const EdgeInsets.fromLTRB(4, 8, 12, 8),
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
                                  : theme.colorScheme.outline,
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
                const SizedBox(width: 4),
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
                      const SizedBox(height: 3),
                      if (hasPrice && lineTotal != null)
                        item.quantity != 1.0
                            ? Wrap(
                                spacing: 6,
                                runSpacing: 2,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    currencyFormat.format(lineTotal),
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: item.isPurchased
                                              ? semantic.subtleText
                                              : theme.colorScheme.primary,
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
                                      : theme.colorScheme.primary,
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
                        const SizedBox(height: 2),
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
                const SizedBox(width: 8),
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
                        InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: canDecrement ? onDecrement : null,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 7,
                            ),
                            child: Icon(
                              Icons.remove_rounded,
                              size: 16,
                              color: canDecrement
                                  ? theme.colorScheme.onSurface
                                  : semantic.subtleText.withValues(alpha: 0.4),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            '$formattedQty$unitSuffix',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: onIncrement,
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 7,
                            ),
                            child: Icon(Icons.add_rounded, size: 16),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Container(
                    constraints: const BoxConstraints(minHeight: 34),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: semantic.successContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      widthFactor: 1.0,
                      child: Text(
                        '$formattedQty$unitSuffix',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: semantic.success,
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
  final String name;
  final IconData icon;
  final List<_ItemWithMeta> items;

  _CategoryGroup({required this.name, required this.icon, required this.items});
}

class _ItemWithMeta {
  final PurchaseItem item;
  final String? unit;

  const _ItemWithMeta({required this.item, this.unit});
}
