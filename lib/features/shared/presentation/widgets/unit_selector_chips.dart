import 'package:flutter/services.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/config/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Compact one-tap Material 3 chip selector for switching between compatible
/// measurement units (e.g. `kg` ↔ `g` ↔ `lb` ↔ `oz`) inside bottom sheets.
class UnitSelectorChips extends StatelessWidget {
  final List<String> compatibleUnits;
  final String? selectedUnit;
  final ValueChanged<String> onUnitSelected;
  final String? conversionHint;

  const UnitSelectorChips({
    super.key,
    required this.compatibleUnits,
    required this.selectedUnit,
    required this.onUnitSelected,
    this.conversionHint,
  });

  @override
  Widget build(BuildContext context) {
    if (compatibleUnits.length <= 1) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final hint = conversionHint?.trim();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: compatibleUnits.map((unit) {
            final isSelected = unit == selectedUnit;
            return ChoiceChip(
              label: Text(unit),
              selected: isSelected,
              showCheckmark: false,
              visualDensity: VisualDensity.compact,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              onSelected: (_) {
                if (isSelected) return;
                HapticFeedback.selectionClick();
                onUnitSelected(unit);
              },
            );
          }).toList(),
        ),
        if (hint != null && hint.isNotEmpty) ...[
          AppGap.hXs,
          Text(
            hint,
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
