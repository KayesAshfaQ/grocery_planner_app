import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/core/di/service_locator.dart';
import 'package:grocery_planner_app/core/event/app_event_bus.dart';
import 'package:grocery_planner_app/core/services/user_settings_service.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/add_purchase_item_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/add_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/get_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/update_purchase_item_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/update_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/blocs/purchase_list/purchase_list_bloc.dart'
    as list_bloc;
import 'package:grocery_planner_app/features/purchase_list/presentation/blocs/purchase_list_editor/purchase_list_editor_bloc.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/pages/purchase_list_editor_page.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/pages/purchase_list_page.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/utils/price_input_utils.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/utils/quantity_step_utils.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/catalog_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_list.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/bottom_sheets/app_bottom_sheet.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/toast/app_toast.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/total_price_hint_banner.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// 1-tap quick-add sheet for adding a [CatalogItem] directly to an active
/// (or existing) purchase list, merging duplicates or creating a list inline.
class QuickAddToListBottomSheet extends StatefulWidget {
  final CatalogItem catalogItem;

  const QuickAddToListBottomSheet({super.key, required this.catalogItem});

  static Future<void> show(BuildContext context, CatalogItem item) {
    return AppBottomSheet.show(
      context: context,
      child: QuickAddToListBottomSheet(catalogItem: item),
    );
  }

  @override
  State<QuickAddToListBottomSheet> createState() =>
      _QuickAddToListBottomSheetState();
}

class _QuickAddToListBottomSheetState extends State<QuickAddToListBottomSheet> {
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _newListNameController = TextEditingController();
  List<PurchaseList> _lists = [];
  PurchaseList? _selectedList;
  double _quantity = 1.0;
  bool _isTotalPriceMode = false;
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _loadError;

  String get _defaultCurrency => sl.isRegistered<UserSettingsService>()
      ? UserSettingsService.instance.defaultCurrency
      : '\$';

  PurchaseItem? get _existingItemInSelectedList {
    final target = _selectedList;
    final catalogId = widget.catalogItem.id;
    if (target == null || catalogId == null) return null;
    for (final item in target.purchaseItems) {
      if (item.catalogId == catalogId) {
        return item;
      }
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _priceController.addListener(_onPriceChanged);
    _loadPurchaseLists();
  }

  void _onPriceChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _priceController.removeListener(_onPriceChanged);
    _priceController.dispose();
    _newListNameController.dispose();
    super.dispose();
  }

  double? _resolveUnitPrice() {
    final parsed = double.tryParse(_priceController.text.trim());
    if (parsed == null || parsed <= 0) return null;
    if (_isTotalPriceMode) {
      return PriceInputUtils.unitPriceFromTotal(parsed, _quantity);
    }
    return parsed;
  }

  Future<void> _loadPurchaseLists() async {
    final result = await sl<GetPurchaseListUsecase>()();
    if (!mounted) return;
    result.fold(
      (failure) {
        setState(() {
          _isLoading = false;
          _loadError = failure.message;
        });
      },
      (lists) {
        final active = lists.where((l) => l.isCompleted != true).toList();
        final completed = lists.where((l) => l.isCompleted == true).toList();
        final ordered = [...active, ...completed];
        setState(() {
          _lists = ordered;
          _selectedList = ordered.isNotEmpty ? ordered.first : null;
          _isLoading = false;
        });
      },
    );
  }

  void _showSuccessToast(String message, int listId) {
    final router = GoRouter.maybeOf(context);
    AppToast.showCustom(
      context,
      message,
      backgroundColor: Colors.green,
      icon: Icons.check_circle,
      actionLabel: router != null ? 'View List' : null,
      onAction: router != null
          ? () => router.go(
              '${PurchaseListPage.routePath}/${PurchaseListEditorPage.routePath}/$listId',
            )
          : null,
    );
  }

  Future<void> _createListAndAdd() async {
    if (_isSubmitting) return;
    final name = _newListNameController.text.trim();
    if (name.isEmpty) {
      AppToast.showWarning(context, 'Please enter a list name');
      return;
    }

    setState(() => _isSubmitting = true);

    final newList = PurchaseList(
      name: name,
      currencySymbol: _defaultCurrency,
      createdAt: DateTime.now(),
      isCompleted: false,
    );

    final createResult = await sl<AddPurchaseListUsecase>()(newList);
    if (!mounted) return;

    await createResult.fold(
      (failure) async {
        setState(() => _isSubmitting = false);
        AppToast.showError(context, failure.message);
      },
      (createdList) async {
        final createdId = createdList.id;
        if (createdId == null) {
          setState(() => _isSubmitting = false);
          AppToast.showError(context, 'Failed to create shopping list');
          return;
        }
        if (sl.isRegistered<AppEventBus>()) {
          sl<AppEventBus>().fire(
            list_bloc.AddPurchaseListEvent(item: createdList),
          );
        }

        final unitPrice = _resolveUnitPrice();
        final item = PurchaseItem(
          listId: createdId,
          catalogId: widget.catalogItem.id,
          customName: widget.catalogItem.name,
          quantity: _quantity,
          unitPrice: unitPrice,
          isPurchased: false,
        );

        final addResult = await sl<AddPurchaseItemUsecase>()(item);
        if (!mounted) return;

        addResult.fold(
          (failure) {
            setState(() => _isSubmitting = false);
            AppToast.showError(context, failure.message);
          },
          (inserted) {
            if (sl.isRegistered<AppEventBus>()) {
              sl<AppEventBus>().fire(
                AddItemToPurchaseListEvent(item: inserted),
              );
            }
            _showSuccessToast(
              'Created "$name" & added ${widget.catalogItem.name}',
              createdId,
            );
            Navigator.of(context).pop();
          },
        );
      },
    );
  }

  Future<void> _submit() async {
    final targetList = _selectedList;
    final targetListId = targetList?.id;
    if (targetList == null || targetListId == null || _isSubmitting) return;

    setState(() => _isSubmitting = true);
    final unitPrice = _resolveUnitPrice();
    final existing = _existingItemInSelectedList;

    if (existing != null && sl.isRegistered<UpdatePurchaseItemUsecase>()) {
      final mergedQty = (_quantity + existing.quantity).clamp(
        QuantityStepUtils.minQuantity,
        QuantityStepUtils.maxQuantity,
      );
      final updatedItem = existing.copyWith(
        quantity: mergedQty,
        unitPrice: unitPrice ?? existing.unitPrice,
        isPurchased: false,
        clearPurchasedAt: true,
      );

      final result = await sl<UpdatePurchaseItemUsecase>()(updatedItem);
      if (!mounted) return;

      await result.fold(
        (failure) async {
          setState(() => _isSubmitting = false);
          AppToast.showError(context, failure.message);
        },
        (saved) async {
          if (targetList.isCompleted == true &&
              sl.isRegistered<UpdatePurchaseListUsecase>()) {
            await sl<UpdatePurchaseListUsecase>()(
              targetList.copyWith(isCompleted: false),
            );
          }
          if (!mounted) return;
          if (sl.isRegistered<AppEventBus>()) {
            sl<AppEventBus>().fire(UpdatePurchaseItemEvent(item: saved));
          }
          _showSuccessToast(
            'Updated ${widget.catalogItem.name} (${QuantityStepUtils.formatQuantity(mergedQty)}) in ${targetList.name ?? 'list'}',
            targetListId,
          );
          Navigator.of(context).pop();
        },
      );
      return;
    }

    final item = PurchaseItem(
      listId: targetListId,
      catalogId: widget.catalogItem.id,
      customName: widget.catalogItem.name,
      quantity: _quantity,
      unitPrice: unitPrice,
      isPurchased: false,
    );

    final result = await sl<AddPurchaseItemUsecase>()(item);
    if (!mounted) return;

    result.fold(
      (failure) {
        setState(() => _isSubmitting = false);
        AppToast.showError(context, failure.message);
      },
      (inserted) {
        if (sl.isRegistered<AppEventBus>()) {
          sl<AppEventBus>().fire(AddItemToPurchaseListEvent(item: inserted));
        }
        _showSuccessToast(
          'Added ${widget.catalogItem.name} to ${targetList.name ?? 'list'}',
          targetListId,
        );
        Navigator.of(context).pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final unit = widget.catalogItem.defaultUnit?.trim();
    final hasUnit = unit != null && unit.isNotEmpty;
    final unitSuffix = hasUnit ? ' $unit' : '';
    final unitLabel = hasUnit ? unit : 'unit';
    final currency = _selectedList?.currencySymbol ?? _defaultCurrency;
    final currencyFormat = NumberFormat.currency(
      symbol: currency,
      decimalDigits: 2,
    );
    final existing = _existingItemInSelectedList;
    final canDecrement = _quantity > QuantityStepUtils.minQuantity;
    final typedPrice = double.tryParse(_priceController.text.trim());
    final showTotalPriceHint =
        _isTotalPriceMode ||
        PriceInputUtils.shouldOfferTotalPriceMode(
          typedPrice: typedPrice,
          quantity: _quantity,
        );
    final derivedUnitPrice =
        (typedPrice != null && typedPrice > 0 && _quantity > 0)
        ? PriceInputUtils.unitPriceFromTotal(typedPrice, _quantity)
        : null;

    return AppBottomSheet(
      title: 'Quick Add: ${widget.catalogItem.name}',
      content: _isLoading
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(child: CircularProgressIndicator()),
            )
          : _loadError != null
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'Failed to load purchase lists: $_loadError',
                style: TextStyle(color: theme.colorScheme.error),
              ),
            )
          : SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_lists.isEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer.withValues(
                          alpha: 0.4,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.playlist_add_rounded,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'No shopping lists yet — create one right now:',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _newListNameController,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'New List Name',
                        hintText: 'e.g., Weekly Groceries',
                        prefixIcon: Icon(Icons.shopping_bag_outlined),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ] else ...[
                    DropdownButtonFormField<PurchaseList>(
                      initialValue: _selectedList,
                      decoration: const InputDecoration(
                        labelText: 'Target Shopping List',
                        prefixIcon: Icon(Icons.shopping_bag_outlined),
                      ),
                      items: _lists.map((list) {
                        final label = list.name?.trim().isNotEmpty == true
                            ? list.name!
                            : 'List #${list.id}';
                        final suffix = list.isCompleted == true
                            ? ' (Purchased)'
                            : '';
                        return DropdownMenuItem<PurchaseList>(
                          value: list,
                          child: Text(
                            '$label$suffix',
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() => _selectedList = value);
                      },
                    ),
                    if (existing != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: semantic.warningContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              size: 18,
                              color: semantic.warning,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Already in list (qty: ${QuantityStepUtils.formatQuantity(existing.quantity)}$unitSuffix) — will increase to ${QuantityStepUtils.formatQuantity(existing.quantity + _quantity)}$unitSuffix',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: semantic.warning,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: semantic.mutedSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: semantic.cardBorder),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            hasUnit ? 'Quantity ($unit)' : 'Quantity',
                            style: theme.textTheme.labelLarge,
                          ),
                        ),
                        IconButton.filledTonal(
                          tooltip: 'Decrease quantity',
                          onPressed: canDecrement
                              ? () {
                                  HapticFeedback.selectionClick();
                                  setState(() {
                                    _quantity = QuantityStepUtils.decrement(
                                      _quantity,
                                      unit,
                                    );
                                  });
                                }
                              : null,
                          style: IconButton.styleFrom(
                            fixedSize: const Size(38, 38),
                          ),
                          icon: const Icon(Icons.remove_rounded, size: 18),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            QuantityStepUtils.formatQuantity(_quantity),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton.filledTonal(
                          tooltip: 'Increase quantity',
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            setState(() {
                              _quantity = QuantityStepUtils.increment(
                                _quantity,
                                unit,
                              );
                            });
                          },
                          style: IconButton.styleFrom(
                            fixedSize: const Size(38, 38),
                          ),
                          icon: const Icon(Icons.add_rounded, size: 18),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _priceController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d*\.?\d{0,2}'),
                      ),
                    ],
                    decoration: InputDecoration(
                      labelText: _isTotalPriceMode
                          ? 'Total Price ($currency)'
                          : (hasUnit
                                ? 'Unit Price ($currency / $unit)'
                                : 'Unit Price ($currency)'),
                      prefixText: '$currency ',
                      hintText: 'Optional',
                      suffixIcon: _priceController.text.isNotEmpty
                          ? IconButton(
                              tooltip: 'Clear price',
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () {
                                _priceController.clear();
                                if (_isTotalPriceMode) {
                                  setState(() => _isTotalPriceMode = false);
                                }
                              },
                            )
                          : null,
                    ),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: SizedBox(
                      width: double.infinity,
                      child: showTotalPriceHint
                          ? Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: TotalPriceHintBanner(
                                isTotalPriceMode: _isTotalPriceMode,
                                typedPrice: typedPrice,
                                quantity: _quantity,
                                derivedUnitPrice: derivedUnitPrice,
                                unitLabel: unitLabel,
                                unitSuffix: unitSuffix,
                                currencyFormat: currencyFormat,
                                onModeChanged: (nextMode) {
                                  setState(() => _isTotalPriceMode = nextMode);
                                },
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
      actions: _isLoading || _loadError != null
          ? Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            )
          : SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  TextButton(
                    onPressed: _isSubmitting
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  FilledButton.icon(
                    onPressed: _isSubmitting
                        ? null
                        : (_lists.isEmpty ? _createListAndAdd : _submit),
                    icon: _isSubmitting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            _lists.isEmpty
                                ? Icons.playlist_add_rounded
                                : (existing != null
                                      ? Icons.exposure_plus_1_rounded
                                      : Icons.add_shopping_cart_rounded),
                            size: 18,
                          ),
                    label: Text(
                      _lists.isEmpty
                          ? 'Create List & Add'
                          : (existing != null
                                ? 'Update Quantity'
                                : 'Add to List'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
