import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/config/theme/app_spacing.dart';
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
import 'package:grocery_planner_app/features/purchase_list/presentation/utils/quantity_step_utils.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/catalog_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_list.dart';
import 'package:grocery_planner_app/features/shared/domain/utils/unit_conversion_utils.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/bottom_sheets/app_bottom_sheet.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/price_calculator_section.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/shopping_list_picker_bottom_sheet.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/toast/app_toast.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/unit_selector_chips.dart';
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
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _quantityController = TextEditingController(
    text: '1',
  );
  final PriceCalculatorController _priceController =
      PriceCalculatorController();
  final TextEditingController _newListNameController = TextEditingController();
  List<PurchaseList> _lists = [];
  PurchaseList? _selectedList;
  double _quantity = 1.0;
  double? _exactQuantity;
  String? _selectedUnit;
  late List<String> _compatibleUnits;
  bool _unitChanged = false;
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _loadError;

  String get _defaultCurrency => sl.isRegistered<UserSettingsService>()
      ? UserSettingsService.instance.defaultCurrency
      : '\$';

  String? get _catalogDefaultUnit {
    final trimmed = widget.catalogItem.defaultUnit?.trim();
    return (trimmed != null && trimmed.isNotEmpty) ? trimmed : null;
  }

  String? get _resolvedUnit {
    final active = _selectedUnit?.trim();
    return (active != null && active.isNotEmpty) ? active : _catalogDefaultUnit;
  }

  double get _activeQuantity {
    final parsed = QuantityStepUtils.tryParseQuantity(_quantityController.text);
    if (parsed != null &&
        parsed >= QuantityStepUtils.minQuantity &&
        parsed <= QuantityStepUtils.maxQuantity) {
      return parsed;
    }
    return _quantity;
  }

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
    final initialUnit = _catalogDefaultUnit;
    _selectedUnit =
        UnitConversionUtils.canonicalUnit(initialUnit) ?? initialUnit;
    _compatibleUnits = UnitConversionUtils.compatibleUnits(initialUnit);
    _exactQuantity = _quantity;
    _loadPurchaseLists();
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _priceController.dispose();
    _newListNameController.dispose();
    super.dispose();
  }

  void _setQuantityFromControl(double next) {
    final clamped = next.clamp(
      QuantityStepUtils.minQuantity,
      QuantityStepUtils.maxQuantity,
    );
    setState(() {
      _exactQuantity = null;
      _quantity = clamped;
      _quantityController.text = QuantityStepUtils.formatQuantity(clamped);
    });
  }

  void _onQuantityTextChanged(String text) {
    final parsed = QuantityStepUtils.tryParseQuantity(text);
    setState(() {
      _exactQuantity = null;
      if (parsed != null &&
          parsed >= QuantityStepUtils.minQuantity &&
          parsed <= QuantityStepUtils.maxQuantity) {
        _quantity = parsed;
      }
    });
  }

  void _onUnitSelected(String nextUnit) {
    final currentUnit = _selectedUnit;
    if (currentUnit == null || nextUnit == currentUnit) return;
    final sourceQty = _exactQuantity ?? _activeQuantity;
    final convertedQty = UnitConversionUtils.convertQuantity(
      sourceQty,
      fromUnit: currentUnit,
      toUnit: nextUnit,
    );
    if (convertedQty == null) return;
    final clampedQty = convertedQty.clamp(
      QuantityStepUtils.minQuantity,
      QuantityStepUtils.maxQuantity,
    );
    _priceController.convertUnit(fromUnit: currentUnit, toUnit: nextUnit);
    setState(() {
      _exactQuantity = clampedQty;
      _quantity = clampedQty;
      _quantityController.text = QuantityStepUtils.formatQuantity(clampedQty);
      _selectedUnit = nextUnit;
      _unitChanged = true;
    });
  }

  ({
    String? existingDisplayUnit,
    String? targetUnitForSave,
    String? targetDisplayUnit,
    double mergedQty,
    double? mergedUnitPrice,
  })
  _computeDuplicateMerge(
    PurchaseItem existing, {
    required double addQty,
    required double? enteredUnitPrice,
  }) {
    final existingUnit = (existing.unit?.trim().isNotEmpty == true)
        ? existing.unit!.trim()
        : _catalogDefaultUnit;
    final addUnit = _resolvedUnit;

    if (_unitChanged &&
        addUnit != null &&
        existingUnit != null &&
        UnitConversionUtils.canConvert(existingUnit, addUnit)) {
      final convertedExistingQty =
          UnitConversionUtils.convertQuantity(
            existing.quantity,
            fromUnit: existingUnit,
            toUnit: addUnit,
          ) ??
          existing.quantity;
      final mergedQty = (convertedExistingQty + addQty).clamp(
        QuantityStepUtils.minQuantity,
        QuantityStepUtils.maxQuantity,
      );
      final convertedExistingPrice = existing.unitPrice != null
          ? UnitConversionUtils.convertUnitPrice(
              existing.unitPrice!,
              fromUnit: existingUnit,
              toUnit: addUnit,
            )
          : null;
      return (
        existingDisplayUnit: existingUnit,
        targetUnitForSave: addUnit,
        targetDisplayUnit: addUnit,
        mergedQty: mergedQty,
        mergedUnitPrice:
            enteredUnitPrice ?? convertedExistingPrice ?? existing.unitPrice,
      );
    }

    if (addUnit != null &&
        existingUnit != null &&
        UnitConversionUtils.canConvert(addUnit, existingUnit)) {
      final convertedAddQty =
          UnitConversionUtils.convertQuantity(
            addQty,
            fromUnit: addUnit,
            toUnit: existingUnit,
          ) ??
          addQty;
      final mergedQty = (existing.quantity + convertedAddQty).clamp(
        QuantityStepUtils.minQuantity,
        QuantityStepUtils.maxQuantity,
      );
      final convertedAddPrice = enteredUnitPrice != null
          ? UnitConversionUtils.convertUnitPrice(
              enteredUnitPrice,
              fromUnit: addUnit,
              toUnit: existingUnit,
            )
          : null;
      return (
        existingDisplayUnit: existingUnit,
        targetUnitForSave: existing.unit,
        targetDisplayUnit: existingUnit,
        mergedQty: mergedQty,
        mergedUnitPrice: convertedAddPrice ?? existing.unitPrice,
      );
    }

    final mergedQty = (existing.quantity + addQty).clamp(
      QuantityStepUtils.minQuantity,
      QuantityStepUtils.maxQuantity,
    );
    return (
      existingDisplayUnit: existingUnit,
      targetUnitForSave: existing.unit,
      targetDisplayUnit: existingUnit ?? addUnit,
      mergedQty: mergedQty,
      mergedUnitPrice: enteredUnitPrice ?? existing.unitPrice,
    );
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
    AppToast.showSuccess(
      context,
      message,
      actionLabel: router != null ? 'View List' : null,
      onAction: router != null
          ? () => router.go(
              '${PurchaseListPage.routePath}/${PurchaseListEditorPage.routePath}/$listId',
            )
          : null,
    );
  }

  Future<PurchaseList?> _createListInline(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty || !sl.isRegistered<AddPurchaseListUsecase>()) {
      return null;
    }
    final newList = PurchaseList(
      name: trimmed,
      currencySymbol: _defaultCurrency,
      createdAt: DateTime.now(),
      isCompleted: false,
    );
    final result = await sl<AddPurchaseListUsecase>()(newList);
    if (!mounted) return null;
    return result.fold(
      (failure) {
        AppToast.showError(context, failure.message);
        return null;
      },
      (createdList) {
        if (sl.isRegistered<AppEventBus>()) {
          sl<AppEventBus>().fire(
            list_bloc.AddPurchaseListEvent(item: createdList),
          );
        }
        setState(() {
          _lists = [createdList, ..._lists];
          _selectedList = createdList;
        });
        return createdList;
      },
    );
  }

  Future<void> _createListAndAdd() async {
    if (_isSubmitting) return;
    if (_formKey.currentState?.validate() != true) return;
    final name = _newListNameController.text.trim();
    if (name.isEmpty) {
      AppToast.showWarning(context, 'Please enter a list name');
      return;
    }

    final qty = _activeQuantity;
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

        final unitPrice = _priceController.resolveUnitPriceForSave(qty);
        final item = PurchaseItem(
          listId: createdId,
          catalogId: widget.catalogItem.id,
          customName: widget.catalogItem.name,
          quantity: qty,
          unitPrice: unitPrice,
          unit: _unitChanged ? _selectedUnit : null,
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
    if (_formKey.currentState?.validate() != true) return;

    final qty = _activeQuantity;
    setState(() => _isSubmitting = true);
    final unitPrice = _priceController.resolveUnitPriceForSave(qty);
    final existing = _existingItemInSelectedList;

    if (existing != null && sl.isRegistered<UpdatePurchaseItemUsecase>()) {
      final merge = _computeDuplicateMerge(
        existing,
        addQty: qty,
        enteredUnitPrice: unitPrice,
      );
      final updatedItem = existing.copyWith(
        quantity: merge.mergedQty,
        unitPrice: merge.mergedUnitPrice,
        unit: merge.targetUnitForSave,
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
          final savedUnitSuffix = merge.targetDisplayUnit != null
              ? ' ${merge.targetDisplayUnit}'
              : '';
          _showSuccessToast(
            'Updated ${widget.catalogItem.name} (${QuantityStepUtils.formatQuantity(merge.mergedQty)}$savedUnitSuffix) in ${targetList.name ?? 'list'}',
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
      quantity: qty,
      unitPrice: unitPrice,
      unit: _unitChanged ? _selectedUnit : null,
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
    final unit = _resolvedUnit;
    final hasUnit = unit != null;
    final unitSuffix = hasUnit ? ' $unit' : '';
    final unitLabel = hasUnit ? unit : 'unit';
    final currency = _selectedList?.currencySymbol ?? _defaultCurrency;
    final currencyFormat = NumberFormat.currency(
      symbol: currency,
      decimalDigits: 2,
    );
    final existing = _existingItemInSelectedList;
    final activeQty = _activeQuantity;
    final canDecrement = activeQty > QuantityStepUtils.stepperMinForUnit(unit);

    return AppBottomSheet(
      title: 'Quick Add: ${widget.catalogItem.name}',
      content: _isLoading
          ? const Padding(
              padding: AppEdgeInsets.verticalXl,
              child: Center(child: CircularProgressIndicator()),
            )
          : _loadError != null
          ? Padding(
              padding: AppEdgeInsets.verticalLg,
              child: Text(
                'Failed to load purchase lists: $_loadError',
                style: TextStyle(color: theme.colorScheme.error),
              ),
            )
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: AppEdgeInsets.sheetScrollTop,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_lists.isEmpty) ...[
                      Container(
                        padding: AppEdgeInsets.allMd,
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
                            AppGap.wMd,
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
                      AppGap.hMd,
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
                      ShoppingListPickerField(
                        label: 'Target Shopping List',
                        lists: _lists,
                        selectedList: _selectedList,
                        alreadyContainsItemListIds: {
                          for (final list in _lists)
                            if (list.id != null &&
                                widget.catalogItem.id != null &&
                                list.purchaseItems.any(
                                  (item) =>
                                      item.catalogId == widget.catalogItem.id,
                                ))
                              list.id!,
                        },
                        onChanged: (value) {
                          setState(() => _selectedList = value);
                        },
                        onCreateNewList:
                            sl.isRegistered<AddPurchaseListUsecase>()
                            ? _createListInline
                            : null,
                      ),
                      if (existing != null) ...[
                        AppGap.hSm,
                        Builder(
                          builder: (context) {
                            final preview = _computeDuplicateMerge(
                              existing,
                              addQty: activeQty,
                              enteredUnitPrice: null,
                            );
                            final existingUnitText =
                                preview.existingDisplayUnit != null
                                ? ' ${preview.existingDisplayUnit}'
                                : '';
                            final targetUnitText =
                                preview.targetDisplayUnit != null
                                ? ' ${preview.targetDisplayUnit}'
                                : '';
                            return Container(
                              padding: AppEdgeInsets.cardCompact,
                              decoration: BoxDecoration(
                                color: semantic.warningContainer,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.info_outline_rounded,
                                    size: 18,
                                    color: semantic.onWarningContainer,
                                  ),
                                  AppGap.wSm,
                                  Expanded(
                                    child: Text(
                                      'Already in list (qty: ${QuantityStepUtils.formatQuantity(existing.quantity)}$existingUnitText) — will increase to ${QuantityStepUtils.formatQuantity(preview.mergedQty)}$targetUnitText',
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(
                                            color: semantic.onWarningContainer,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ],
                    AppGap.hMd,
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        IconButton.filledTonal(
                          tooltip: 'Decrease quantity',
                          onPressed: canDecrement
                              ? () {
                                  HapticFeedback.selectionClick();
                                  _setQuantityFromControl(
                                    QuantityStepUtils.decrement(
                                      activeQty,
                                      unit,
                                    ),
                                  );
                                }
                              : null,
                          style: IconButton.styleFrom(
                            fixedSize: const Size(44, 44),
                          ),
                          icon: const Icon(Icons.remove_rounded, size: 20),
                        ),
                        AppGap.wMd,
                        Expanded(
                          child: TextFormField(
                            controller: _quantityController,
                            textAlign: TextAlign.center,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            textInputAction: TextInputAction.next,
                            inputFormatters: [QuantityInputFormatter()],
                            onChanged: _onQuantityTextChanged,
                            decoration: InputDecoration(
                              labelText: hasUnit
                                  ? 'Quantity ($unit)'
                                  : 'Quantity',
                              contentPadding: AppEdgeInsets.allMd,
                            ),
                            validator: (value) {
                              final parsed = QuantityStepUtils.tryParseQuantity(
                                value ?? '',
                              );
                              if (parsed == null ||
                                  parsed < QuantityStepUtils.minQuantity ||
                                  parsed > QuantityStepUtils.maxQuantity) {
                                return 'Min ${QuantityStepUtils.minQuantity}';
                              }
                              return null;
                            },
                          ),
                        ),
                        AppGap.wMd,
                        IconButton.filledTonal(
                          tooltip: 'Increase quantity',
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            _setQuantityFromControl(
                              QuantityStepUtils.increment(activeQty, unit),
                            );
                          },
                          style: IconButton.styleFrom(
                            fixedSize: const Size(44, 44),
                          ),
                          icon: const Icon(Icons.add_rounded, size: 20),
                        ),
                      ],
                    ),
                    if (_compatibleUnits.length > 1) ...[
                      AppGap.hSm,
                      UnitSelectorChips(
                        compatibleUnits: _compatibleUnits,
                        selectedUnit: _selectedUnit,
                        onUnitSelected: _onUnitSelected,
                      ),
                    ],
                    AppGap.hMd,
                    PriceCalculatorSection(
                      controller: _priceController,
                      quantity: activeQty,
                      currency: currency,
                      unitLabel: unitLabel,
                      unitSuffix: unitSuffix,
                      currencyFormat: currencyFormat,
                      isMergeAddition: existing != null,
                      onChanged: () => setState(() {}),
                    ),
                    AppGap.hLg,
                  ],
                ),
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
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.sm,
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
