import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/core/di/service_locator.dart';
import 'package:grocery_planner_app/core/services/user_settings_service.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/utils/quantity_step_utils.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_item.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/bottom_sheets/app_bottom_sheet.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Bottom sheet for updating purchase item quantity, unit price, and note.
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
  late final TextEditingController _priceController;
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

  @override
  void initState() {
    super.initState();
    _currentQuantity = widget.item.quantity;
    _quantityController = TextEditingController(
      text: QuantityStepUtils.formatQuantity(_currentQuantity),
    );
    _priceController = TextEditingController(
      text: widget.item.unitPrice != null && widget.item.unitPrice! > 0
          ? _formatEditablePrice(widget.item.unitPrice!)
          : '',
    );
    _noteController = TextEditingController(text: widget.item.note ?? '');
    _priceController.addListener(_onFieldChanged);
    _quantityController.addListener(_onQuantityTextChanged);
  }

  String _formatEditablePrice(double price) {
    if (price == price.roundToDouble()) {
      return price.toStringAsFixed(2);
    }
    return price.toStringAsFixed(2);
  }

  void _onFieldChanged() {
    if (mounted) setState(() {});
  }

  void _onQuantityTextChanged() {
    final parsed = double.tryParse(_quantityController.text.trim());
    if (parsed != null &&
        parsed >= QuantityStepUtils.minQuantity &&
        parsed <= QuantityStepUtils.maxQuantity &&
        parsed != _currentQuantity) {
      setState(() {
        _currentQuantity = parsed;
      });
    } else if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _priceController.removeListener(_onFieldChanged);
    _quantityController.removeListener(_onQuantityTextChanged);
    _quantityController.dispose();
    _priceController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _increaseQuantity() {
    HapticFeedback.selectionClick();
    final next = QuantityStepUtils.increment(_currentQuantity, _resolvedUnit);
    setState(() {
      _currentQuantity = next;
      _quantityController.text = QuantityStepUtils.formatQuantity(next);
    });
  }

  void _decreaseQuantity() {
    if (_currentQuantity <= QuantityStepUtils.minQuantity) return;
    HapticFeedback.selectionClick();
    final next = QuantityStepUtils.decrement(_currentQuantity, _resolvedUnit);
    setState(() {
      _currentQuantity = next;
      _quantityController.text = QuantityStepUtils.formatQuantity(next);
    });
  }

  void _handleSave() {
    if (_formKey.currentState?.validate() != true) {
      return;
    }

    final parsedQuantity =
        double.tryParse(_quantityController.text.trim()) ?? _currentQuantity;
    final trimmedPrice = _priceController.text.trim();
    final parsedPrice = trimmedPrice.isNotEmpty
        ? double.tryParse(trimmedPrice)
        : null;
    final trimmedNote = _noteController.text.trim();

    final updatedItem = widget.item.copyWith(
      quantity: parsedQuantity.clamp(
        QuantityStepUtils.minQuantity,
        QuantityStepUtils.maxQuantity,
      ),
      unitPrice: parsedPrice,
      clearUnitPrice: parsedPrice == null,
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
    final currencyFormat = NumberFormat.currency(
      symbol: currency,
      decimalDigits: 2,
    );
    final step = QuantityStepUtils.stepForUnit(unit);
    final stepLabel = QuantityStepUtils.formatQuantity(step);
    final canDecrement = _currentQuantity > QuantityStepUtils.minQuantity;

    final typedQuantity =
        double.tryParse(_quantityController.text.trim()) ?? _currentQuantity;
    final typedPrice = double.tryParse(_priceController.text.trim());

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
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton.filledTonal(
                    tooltip: 'Decrease by $stepLabel$unitSuffix',
                    onPressed: canDecrement ? _decreaseQuantity : null,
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
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^\d*\.?\d{0,2}'),
                        ),
                      ],
                      decoration: InputDecoration(
                        labelText: unit != null
                            ? 'Quantity ($unit)'
                            : 'Quantity',
                        border: const OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final parsed = double.tryParse(value?.trim() ?? '');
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
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _priceController,
                decoration: InputDecoration(
                  labelText: unit != null
                      ? 'Unit Price ($currency / $unit)'
                      : 'Unit Price ($currency)',
                  border: const OutlineInputBorder(),
                  prefixText: '$currency ',
                  hintText: 'Optional',
                  suffixIcon: _priceController.text.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear price',
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () {
                            _priceController.clear();
                          },
                        )
                      : null,
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) return null;
                  final parsed = double.tryParse(trimmed);
                  if (parsed == null || parsed <= 0) {
                    return 'Enter a valid positive price';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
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
              const SizedBox(height: 14),
              if (widget.item.unitPrice != null && widget.item.unitPrice! > 0)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    'Previous Unit Price: ${currencyFormat.format(widget.item.unitPrice!)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: semantic.subtleText,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              if (typedPrice != null && typedPrice > 0)
                Text(
                  'Total: ${currencyFormat.format(typedQuantity * typedPrice)}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.primary,
                  ),
                  textAlign: TextAlign.center,
                )
              else
                Text(
                  'Enter unit price to see total',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: semantic.subtleText,
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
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
