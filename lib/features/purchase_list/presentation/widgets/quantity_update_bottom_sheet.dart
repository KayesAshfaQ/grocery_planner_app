import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/core/di/service_locator.dart';
import 'package:grocery_planner_app/core/services/user_settings_service.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/utils/quantity_step_utils.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_item.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/bottom_sheets/app_bottom_sheet.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/price_calculator_section.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/toast/app_toast.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Bottom sheet for updating purchase item quantity, unit/total price,
/// optional discount, and note.
class QuantityUpdateBottomSheet extends StatefulWidget {
  final PurchaseItem item;
  final Function(PurchaseItem) onUpdate;
  final String? currencySymbol;
  final String? unit;

  const QuantityUpdateBottomSheet({
    super.key,
    required this.item,
    required this.onUpdate,
    this.currencySymbol,
    this.unit,
  });

  /// Shows the quantity update bottom sheet.
  static Future<void> show(
    BuildContext context, {
    required PurchaseItem item,
    required Function(PurchaseItem) onUpdate,
    String? currencySymbol,
    String? unit,
  }) {
    return AppBottomSheet.show(
      context: context,
      child: QuantityUpdateBottomSheet(
        item: item,
        onUpdate: onUpdate,
        currencySymbol: currencySymbol,
        unit: unit,
      ),
    );
  }

  @override
  State<QuantityUpdateBottomSheet> createState() =>
      _QuantityUpdateBottomSheetState();
}

class _QuantityUpdateBottomSheetState extends State<QuantityUpdateBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  late double _currentQuantity;
  late final TextEditingController _quantityController;
  late final PriceCalculatorController _priceController;
  late final TextEditingController _noteController;

  String get _resolvedCurrency {
    final explicit = widget.currencySymbol?.trim();
    if (explicit != null && explicit.isNotEmpty) {
      return explicit;
    }
    if (sl.isRegistered<UserSettingsService>()) {
      return UserSettingsService.instance.defaultCurrency;
    }
    return '\$';
  }

  String? get _resolvedUnit {
    final trimmed = widget.unit?.trim();
    return (trimmed != null && trimmed.isNotEmpty) ? trimmed : null;
  }

  double get _activeQuantity {
    final parsed = QuantityStepUtils.tryParseQuantity(_quantityController.text);
    if (parsed != null &&
        parsed >= QuantityStepUtils.minQuantity &&
        parsed <= QuantityStepUtils.maxQuantity) {
      return parsed;
    }
    return _currentQuantity;
  }

  @override
  void initState() {
    super.initState();
    _currentQuantity = widget.item.quantity;
    _quantityController = TextEditingController(
      text: QuantityStepUtils.formatQuantity(_currentQuantity),
    );
    _priceController = PriceCalculatorController(
      initialUnitPrice: widget.item.unitPrice,
    );
    _noteController = TextEditingController(text: widget.item.note ?? '');
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _priceController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _setQuantityFromControl(double next) {
    final clamped = next.clamp(
      QuantityStepUtils.minQuantity,
      QuantityStepUtils.maxQuantity,
    );
    setState(() {
      _currentQuantity = clamped;
      _quantityController.text = QuantityStepUtils.formatQuantity(clamped);
    });
  }

  void _increaseQuantity() {
    HapticFeedback.selectionClick();
    _setQuantityFromControl(
      QuantityStepUtils.increment(_currentQuantity, _resolvedUnit),
    );
  }

  void _decreaseQuantity() {
    if (_currentQuantity <=
        QuantityStepUtils.stepperMinForUnit(_resolvedUnit)) {
      return;
    }
    HapticFeedback.selectionClick();
    _setQuantityFromControl(
      QuantityStepUtils.decrement(_currentQuantity, _resolvedUnit),
    );
  }

  void _onQuantityTextChanged(String text) {
    final parsed = QuantityStepUtils.tryParseQuantity(text);
    setState(() {
      if (parsed != null &&
          parsed >= QuantityStepUtils.minQuantity &&
          parsed <= QuantityStepUtils.maxQuantity) {
        _currentQuantity = parsed;
      }
    });
  }

  void _handleSave() {
    if (_formKey.currentState?.validate() != true) {
      return;
    }

    final parsedQuantity = QuantityStepUtils.tryParseQuantity(
      _quantityController.text,
    );
    if (parsedQuantity == null ||
        parsedQuantity < QuantityStepUtils.minQuantity ||
        parsedQuantity > QuantityStepUtils.maxQuantity) {
      AppToast.showWarning(
        context,
        'Enter a quantity between ${QuantityStepUtils.minQuantity} and ${QuantityStepUtils.maxQuantity.toInt()}',
      );
      return;
    }

    final clampedQuantity = parsedQuantity.clamp(
      QuantityStepUtils.minQuantity,
      QuantityStepUtils.maxQuantity,
    );
    final resolvedUnitPrice = _priceController.resolveUnitPriceForSave(
      clampedQuantity,
    );
    final trimmedNote = _noteController.text.trim();

    final updatedItem = widget.item.copyWith(
      quantity: clampedQuantity,
      unitPrice: resolvedUnitPrice,
      clearUnitPrice: resolvedUnitPrice == null,
      note: trimmedNote,
      clearNote: trimmedNote.isEmpty,
    );
    widget.onUpdate(updatedItem);
    if (GoRouter.maybeOf(context) != null) {
      context.pop();
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final currency = _resolvedCurrency;
    final unit = _resolvedUnit;
    final unitSuffix = unit != null ? ' $unit' : '';
    final unitLabel = unit ?? 'unit';
    final currencyFormat = NumberFormat.currency(
      symbol: currency,
      decimalDigits: 2,
    );
    final step = QuantityStepUtils.stepForUnit(unit);
    final stepLabel = QuantityStepUtils.formatQuantity(step);
    final activeQty = _activeQuantity;
    final canDecrement = activeQty > QuantityStepUtils.stepperMinForUnit(unit);

    return AppBottomSheet(
      title: 'Update Item',
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.item.customName ??
                    'Item #${widget.item.catalogId ?? 'N/A'}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                'Current: ${QuantityStepUtils.formatQuantity(widget.item.quantity)}$unitSuffix',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: semantic.subtleText,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  IconButton.filledTonal(
                    tooltip: 'Decrease by $stepLabel$unitSuffix',
                    onPressed: canDecrement ? _decreaseQuantity : null,
                    style: IconButton.styleFrom(fixedSize: const Size(48, 48)),
                    icon: const Icon(Icons.remove_rounded),
                  ),
                  const SizedBox(width: 12),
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
                        labelText: unit != null
                            ? 'Quantity ($unit)'
                            : 'Quantity',
                        border: const OutlineInputBorder(),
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
                  const SizedBox(width: 12),
                  IconButton.filledTonal(
                    tooltip: 'Increase by $stepLabel$unitSuffix',
                    onPressed: _increaseQuantity,
                    style: IconButton.styleFrom(fixedSize: const Size(48, 48)),
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              PriceCalculatorSection(
                controller: _priceController,
                quantity: activeQty,
                currency: currency,
                unitLabel: unitLabel,
                unitSuffix: unitSuffix,
                currencyFormat: currencyFormat,
                previousUnitPrice: widget.item.unitPrice,
                priceTextInputAction: TextInputAction.next,
                discountTextInputAction: TextInputAction.next,
                onChanged: () => setState(() {}),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _noteController,
                decoration: InputDecoration(
                  labelText: 'Note (Optional)',
                  hintText: 'e.g., organic, brand preference...',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.notes_outlined),
                  suffixIcon: _noteController.text.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear note',
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () {
                            _noteController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                ),
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                onChanged: (_) => setState(() {}),
              ),
            ],
          ),
        ),
      ),
      actions: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          const SizedBox(width: 12),
          FilledButton(onPressed: _handleSave, child: const Text('Update')),
        ],
      ),
    );
  }
}
