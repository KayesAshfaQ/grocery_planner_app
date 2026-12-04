import 'package:flutter/services.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/utils/quantity_step_utils.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Animated inline banner prompting the user to treat an entered price as a
/// Total Price (auto-dividing by quantity) or switch back to Unit Price mode.
class TotalPriceHintBanner extends StatelessWidget {
  final bool isTotalPriceMode;
  final double? typedPrice;
  final double quantity;
  final double? derivedUnitPrice;
  final String unitLabel;
  final String unitSuffix;
  final NumberFormat currencyFormat;
  final ValueChanged<bool> onModeChanged;

  const TotalPriceHintBanner({
    super.key,
    required this.isTotalPriceMode,
    required this.typedPrice,
    required this.quantity,
    required this.derivedUnitPrice,
    required this.unitLabel,
    required this.unitSuffix,
    required this.currencyFormat,
    required this.onModeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (isTotalPriceMode) {
      return Material(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.7),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: theme.colorScheme.primary),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onModeChanged(false);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Icon(
                  Icons.check_circle_outline_rounded,
                  size: 16,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    derivedUnitPrice != null
                        ? 'Total ÷ ${QuantityStepUtils.formatQuantity(quantity)}$unitSuffix = ${currencyFormat.format(derivedUnitPrice)} / $unitLabel'
                        : 'Total Price mode — will divide by quantity',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Use Unit',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (typedPrice == null || derivedUnitPrice == null) {
      return const SizedBox.shrink();
    }

    return Material(
      color: theme.colorScheme.primaryContainer.withValues(alpha: 0.35),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: theme.colorScheme.primary.withValues(alpha: 0.45),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onModeChanged(true);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Icon(
                Icons.calculate_outlined,
                size: 16,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Entered ${currencyFormat.format(typedPrice)} as total? Tap to use as Total (${currencyFormat.format(derivedUnitPrice)} / $unitLabel)',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
