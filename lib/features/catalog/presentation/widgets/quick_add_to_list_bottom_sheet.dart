import 'package:flutter/material.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/core/di/service_locator.dart';
import 'package:grocery_planner_app/core/event/app_event_bus.dart';
import 'package:grocery_planner_app/core/services/user_settings_service.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/add_purchase_item_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/get_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/blocs/purchase_list_editor/purchase_list_editor_bloc.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/catalog_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_list.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/bottom_sheets/app_bottom_sheet.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/toast/app_toast.dart';

/// 1-tap quick-add sheet for adding a [CatalogItem] directly to an active
/// (or existing) purchase list.
class QuickAddToListBottomSheet extends StatefulWidget {
  final CatalogItem catalogItem;

  const QuickAddToListBottomSheet({
    super.key,
    required this.catalogItem,
  });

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
  List<PurchaseList> _lists = [];
  PurchaseList? _selectedList;
  double _quantity = 1.0;
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadPurchaseLists();
  }

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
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

  Future<void> _submit() async {
    final targetList = _selectedList;
    if (targetList?.id == null || _isSubmitting) return;

    setState(() => _isSubmitting = true);
    final unitPrice = double.tryParse(_priceController.text.trim());

    final item = PurchaseItem(
      listId: targetList!.id!,
      catalogId: widget.catalogItem.id,
      customName: widget.catalogItem.name,
      quantity: _quantity,
      unitPrice: unitPrice != null && unitPrice > 0 ? unitPrice : null,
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
        sl<AppEventBus>().fire(AddItemToPurchaseListEvent(item: inserted));
        Navigator.of(context).pop();
        AppToast.showSuccess(
          context,
          'Added ${widget.catalogItem.name} to ${targetList.name ?? 'list'}',
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final unit = widget.catalogItem.defaultUnit?.trim();
    final currency = _selectedList?.currencySymbol ??
        UserSettingsService.instance.defaultCurrency;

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
              : _lists.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        'Create a shopping list in the Lists tab first to quick-add items.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: semantic.subtleText,
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DropdownButtonFormField<PurchaseList>(
                            value: _selectedList,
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
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      unit != null && unit.isNotEmpty
                                          ? 'Quantity ($unit)'
                                          : 'Quantity',
                                      style: theme.textTheme.labelLarge,
                                    ),
                                    const SizedBox(height: 6),
                                    Container(
                                      decoration: BoxDecoration(
                                        color: semantic.mutedSurface,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                            color: semantic.cardBorder),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            onPressed: _quantity > 1
                                                ? () => setState(
                                                    () => _quantity -= 1)
                                                : null,
                                            icon: const Icon(
                                                Icons.remove_rounded),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12),
                                            child: Text(
                                              _quantity ==
                                                      _quantity.roundToDouble()
                                                  ? _quantity
                                                      .toInt()
                                                      .toString()
                                                  : _quantity
                                                      .toStringAsFixed(1),
                                              style: theme.textTheme.titleMedium
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                          IconButton(
                                            onPressed: () =>
                                                setState(() => _quantity += 1),
                                            icon: const Icon(Icons.add_rounded),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextField(
                                  controller: _priceController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                          decimal: true),
                                  decoration: InputDecoration(
                                    labelText: 'Unit Price ($currency)',
                                    hintText: 'Optional',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
      actions: _lists.isEmpty || _isLoading
          ? Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed:
                      _isSubmitting ? null : () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: _isSubmitting ? null : _submit,
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.add_shopping_cart_rounded, size: 18),
                  label: const Text('Add to List'),
                ),
              ],
            ),
    );
  }
}
