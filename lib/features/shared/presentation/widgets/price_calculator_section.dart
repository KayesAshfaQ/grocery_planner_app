import 'package:flutter/services.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/utils/price_input_utils.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/utils/quantity_step_utils.dart';
import 'package:grocery_planner_app/features/shared/domain/utils/unit_conversion_utils.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Controller for single-input Unit/Total price entry, optional discount,
/// seamless mode conversion, and 4-decimal precision retention on reopen.
class PriceCalculatorController {
  final TextEditingController priceController;
  final TextEditingController discountController;
  PriceInputMode mode = PriceInputMode.unit;
  DiscountType discountType = DiscountType.flat;
  bool showDiscount = false;
  double? _exactInitialUnitPrice;
  double? _exactOverrideUnitPrice;
  bool _priceEdited = false;

  PriceCalculatorController({double? initialUnitPrice})
    : priceController = TextEditingController(
        text: (initialUnitPrice != null && initialUnitPrice > 0)
            ? PriceInputUtils.formatDisplayInput(initialUnitPrice)
            : '',
      ),
      discountController = TextEditingController(),
      _exactInitialUnitPrice =
          (initialUnitPrice != null && initialUnitPrice > 0)
          ? initialUnitPrice
          : null;

  double? _resolvedInputPrice() {
    if (mode == PriceInputMode.unit && priceController.text.trim().isNotEmpty) {
      if (_exactOverrideUnitPrice != null) {
        return _exactOverrideUnitPrice;
      }
      if (!_priceEdited && _exactInitialUnitPrice != null) {
        return _exactInitialUnitPrice;
      }
    }
    return PriceInputUtils.tryParsePrice(priceController.text);
  }

  void onPriceChanged(String _) {
    _exactOverrideUnitPrice = null;
    _priceEdited = true;
  }

  /// Auto-converts the displayed unit price when switching between compatible
  /// units in [PriceInputMode.unit], preserving an exact in-memory value for
  /// drift-free round-trips. In [PriceInputMode.total], the total stays fixed.
  void convertUnit({required String fromUnit, required String toUnit}) {
    if (mode != PriceInputMode.unit) return;
    final currentInput = _resolvedInputPrice();
    if (currentInput == null || currentInput <= 0) return;
    final converted = UnitConversionUtils.convertUnitPrice(
      currentInput,
      fromUnit: fromUnit,
      toUnit: toUnit,
    );
    if (converted == null || converted <= 0) return;
    _exactOverrideUnitPrice = converted;
    priceController.text = PriceInputUtils.formatDisplayInput(converted);
  }

  void setMode(PriceInputMode nextMode, double quantity) {
    if (nextMode == mode) return;
    final currentInput = _resolvedInputPrice();
    if (currentInput != null && quantity > 0) {
      if (nextMode == PriceInputMode.total) {
        final subtotal = PriceInputUtils.totalPriceFromUnit(
          currentInput,
          quantity,
        );
        priceController.text = PriceInputUtils.formatDisplayInput(subtotal);
      } else {
        final perUnit = PriceInputUtils.unitPriceFromTotal(
          currentInput,
          quantity,
        );
        priceController.text = perUnit != null
            ? PriceInputUtils.formatDisplayInput(perUnit)
            : '';
      }
    }
    mode = nextMode;
    _exactOverrideUnitPrice = null;
    _priceEdited = true;
  }

  void toggleDiscountVisible(bool visible) {
    showDiscount = visible;
    if (!visible) {
      discountController.clear();
    }
  }

  void setDiscountType(DiscountType nextType) {
    discountType = nextType;
  }

  void clearPrice() {
    priceController.clear();
    discountController.clear();
    showDiscount = false;
    _exactInitialUnitPrice = null;
    _exactOverrideUnitPrice = null;
    _priceEdited = true;
  }

  PriceCalculationResult? breakdown(double quantity) {
    final inputPrice = _resolvedInputPrice();
    if (inputPrice == null) return null;
    final discountValue = showDiscount
        ? PriceInputUtils.tryParsePrice(discountController.text)
        : null;
    return PriceInputUtils.calculateBreakdown(
      mode: mode,
      inputPrice: inputPrice,
      quantity: quantity,
      discountType: discountType,
      discountValue: discountValue,
    );
  }

  double? resolveUnitPriceForSave(double quantity) {
    if (priceController.text.trim().isEmpty) {
      return null;
    }
    final result = breakdown(quantity);
    if (result == null || result.effectiveUnitPrice <= 0) {
      return null;
    }
    return result.effectiveUnitPrice;
  }

  String? validatePrice(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (PriceInputUtils.tryParsePrice(trimmed) == null) {
      return 'Enter a valid positive price';
    }
    return null;
  }

  String? validateDiscount(String? value, double quantity) {
    if (!showDiscount) return null;
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final parsed = PriceInputUtils.tryParsePrice(trimmed);
    if (parsed == null) {
      return 'Enter a valid discount';
    }
    if (discountType == DiscountType.percent && parsed >= 100) {
      return 'Must be under 100%';
    }
    final result = breakdown(quantity);
    if (result != null &&
        discountType == DiscountType.flat &&
        parsed >= result.subtotal) {
      return 'Must be less than total';
    }
    return null;
  }

  void dispose() {
    priceController.dispose();
    discountController.dispose();
  }
}

/// Single-input Unit/Total price calculator with segmented mode toggle,
/// collapsible flat/% discount, and a clean read-only summary card.
class PriceCalculatorSection extends StatelessWidget {
  final PriceCalculatorController controller;
  final double quantity;
  final String currency;
  final String unitLabel;
  final String unitSuffix;
  final NumberFormat currencyFormat;
  final VoidCallback onChanged;
  final double? previousUnitPrice;
  final bool isMergeAddition;
  final TextInputAction priceTextInputAction;
  final TextInputAction discountTextInputAction;

  const PriceCalculatorSection({
    super.key,
    required this.controller,
    required this.quantity,
    required this.currency,
    required this.unitLabel,
    required this.unitSuffix,
    required this.currencyFormat,
    required this.onChanged,
    this.previousUnitPrice,
    this.isMergeAddition = false,
    this.priceTextInputAction = TextInputAction.next,
    this.discountTextInputAction = TextInputAction.done,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final isUnitMode = controller.mode == PriceInputMode.unit;
    final result = controller.breakdown(quantity);
    final qtyText =
        '${isMergeAddition ? '+' : ''}${QuantityStepUtils.formatQuantity(quantity)}$unitSuffix';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<PriceInputMode>(
            showSelectedIcon: false,
            style: const ButtonStyle(visualDensity: VisualDensity.compact),
            segments: const [
              ButtonSegment<PriceInputMode>(
                value: PriceInputMode.unit,
                label: Text('Unit Price'),
              ),
              ButtonSegment<PriceInputMode>(
                value: PriceInputMode.total,
                label: Text('Total Price'),
              ),
            ],
            selected: {controller.mode},
            onSelectionChanged: (selection) {
              HapticFeedback.selectionClick();
              controller.setMode(selection.first, quantity);
              onChanged();
            },
          ),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: controller.priceController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: priceTextInputAction,
          inputFormatters: [PriceInputFormatter()],
          onChanged: (text) {
            controller.onPriceChanged(text);
            onChanged();
          },
          validator: controller.validatePrice,
          decoration: InputDecoration(
            labelText: isUnitMode
                ? 'Unit Price ($currency / $unitLabel)'
                : 'Total Price ($currency)',
            prefixText: '$currency ',
            hintText: 'Optional',
            border: const OutlineInputBorder(),
            suffixIcon: controller.priceController.text.isNotEmpty
                ? IconButton(
                    tooltip: 'Clear price',
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: () {
                      controller.clearPrice();
                      onChanged();
                    },
                  )
                : null,
          ),
        ),
        const SizedBox(height: 6),
        if (!controller.showDiscount)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () {
                HapticFeedback.selectionClick();
                controller.toggleDiscountVisible(true);
                onChanged();
              },
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              ),
              icon: const Icon(Icons.local_offer_outlined, size: 16),
              label: const Text('Add Discount'),
            ),
          )
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  controller: controller.discountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textInputAction: discountTextInputAction,
                  inputFormatters: [PriceInputFormatter()],
                  onChanged: (_) => onChanged(),
                  validator: (v) => controller.validateDiscount(v, quantity),
                  decoration: InputDecoration(
                    labelText: controller.discountType == DiscountType.percent
                        ? 'Discount (%)'
                        : 'Discount ($currency)',
                    prefixText: controller.discountType == DiscountType.flat
                        ? '$currency '
                        : null,
                    suffixText: controller.discountType == DiscountType.percent
                        ? '%'
                        : null,
                    hintText: '0',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _DiscountTypeToggle(
                currency: currency,
                selected: controller.discountType,
                onChanged: (nextType) {
                  HapticFeedback.selectionClick();
                  controller.setDiscountType(nextType);
                  onChanged();
                },
              ),
              IconButton(
                tooltip: 'Remove discount',
                constraints: const BoxConstraints(minWidth: 36, minHeight: 48),
                padding: EdgeInsets.zero,
                icon: Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: semantic.subtleText,
                ),
                onPressed: () {
                  controller.toggleDiscountVisible(false);
                  onChanged();
                },
              ),
            ],
          ),
        const SizedBox(height: 8),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: result != null
              ? Container(
                  key: const ValueKey('price_summary_active'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer.withValues(
                      alpha: 0.45,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: theme.colorScheme.primary.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isUnitMode ? 'Total' : 'Per $unitLabel',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Flexible(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (isUnitMode && result.hasDiscount) ...[
                                  Text(
                                    currencyFormat.format(result.subtotal),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: semantic.subtleText,
                                      decoration: TextDecoration.lineThrough,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                Flexible(
                                  child: Text(
                                    isUnitMode
                                        ? currencyFormat.format(
                                            result.finalTotal,
                                          )
                                        : '${PriceInputUtils.formatUnitPrice(result.effectiveUnitPrice, currency, currencyFormat)} / $unitLabel',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      color: theme.colorScheme.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isUnitMode
                            ? '$qtyText × ${PriceInputUtils.formatUnitPrice(result.rawUnitPrice, currency, currencyFormat)} / $unitLabel'
                                  '${result.hasDiscount ? ' • −${currencyFormat.format(result.discountAmount)} off → ${PriceInputUtils.formatUnitPrice(result.effectiveUnitPrice, currency, currencyFormat)} / $unitLabel' : ''}'
                            : 'Total: ${currencyFormat.format(result.finalTotal)} for $qtyText'
                                  '${result.hasDiscount ? ' (after −${currencyFormat.format(result.discountAmount)} off)' : ''}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: semantic.subtleText,
                        ),
                      ),
                    ],
                  ),
                )
              : Padding(
                  key: const ValueKey('price_summary_hint'),
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                    isUnitMode
                        ? 'Enter unit price to calculate total'
                        : 'Enter total price to calculate per-$unitLabel rate',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: semantic.subtleText,
                      fontStyle: FontStyle.italic,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
        ),
        if (previousUnitPrice != null && previousUnitPrice! > 0) ...[
          const SizedBox(height: 6),
          Text(
            'Previous Unit Price: ${PriceInputUtils.formatUnitPrice(previousUnitPrice!, currency, currencyFormat)}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: semantic.subtleText,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

class _DiscountTypeToggle extends StatelessWidget {
  final String currency;
  final DiscountType selected;
  final ValueChanged<DiscountType> onChanged;

  const _DiscountTypeToggle({
    required this.currency,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: semantic.mutedSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: semantic.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildSegment(
            theme: theme,
            label: currency,
            isSelected: selected == DiscountType.flat,
            onTap: () => onChanged(DiscountType.flat),
          ),
          VerticalDivider(width: 1, thickness: 1, color: semantic.cardBorder),
          _buildSegment(
            theme: theme,
            label: '%',
            isSelected: selected == DiscountType.percent,
            onTap: () => onChanged(DiscountType.percent),
          ),
        ],
      ),
    );
  }

  Widget _buildSegment({
    required ThemeData theme,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minWidth: 36),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        alignment: Alignment.center,
        color: isSelected
            ? theme.colorScheme.primaryContainer
            : Colors.transparent,
        child: Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? theme.colorScheme.onPrimaryContainer
                : theme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}
