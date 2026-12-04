import 'package:material_ui/material_ui.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';

/// Descriptor for a single item in [AppFilterChipBar].
class AppFilterChipItem<T> {
  final T value;
  final String label;
  final IconData? icon;
  final int? count;

  const AppFilterChipItem({
    required this.value,
    required this.label,
    this.icon,
    this.count,
  });
}

/// Horizontal scrollable filter chip bar with optional icons, counts,
/// and search-matched chip highlighting positioned beside the selected chip.
class AppFilterChipBar<T> extends StatelessWidget {
  final List<AppFilterChipItem<T>> items;
  final T selectedValue;
  final ValueChanged<T> onSelected;
  final EdgeInsetsGeometry padding;
  final List<T> highlightedValues;
  final bool positionHighlightedAfterSelected;

  const AppFilterChipBar({
    super.key,
    required this.items,
    required this.selectedValue,
    required this.onSelected,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    this.highlightedValues = const [],
    this.positionHighlightedAfterSelected = true,
  });

  List<AppFilterChipItem<T>> _orderedItems() {
    if (!positionHighlightedAfterSelected ||
        highlightedValues.isEmpty ||
        items.isEmpty) {
      return items;
    }

    final itemByValue = <T, AppFilterChipItem<T>>{
      for (final item in items) item.value: item,
    };

    final highlightedItems = <AppFilterChipItem<T>>[];
    final placedHighlighted = <T>{};
    for (final val in highlightedValues) {
      if (val == selectedValue || placedHighlighted.contains(val)) continue;
      final match = itemByValue[val];
      if (match != null) {
        placedHighlighted.add(val);
        highlightedItems.add(match);
      }
    }

    if (highlightedItems.isEmpty) {
      return items;
    }

    final firstItem = items.first;
    final selectedIndex = items.indexWhere((i) => i.value == selectedValue);

    if (selectedIndex == -1) {
      return [
        ...highlightedItems,
        ...items.where((i) => !placedHighlighted.contains(i.value)),
      ];
    }

    if (selectedIndex == 0) {
      return [
        firstItem,
        ...highlightedItems,
        ...items.skip(1).where((i) => !placedHighlighted.contains(i.value)),
      ];
    }

    final selectedItem = items[selectedIndex];
    return [
      firstItem,
      selectedItem,
      ...highlightedItems,
      ...items
          .skip(1)
          .where(
            (i) =>
                i.value != selectedValue &&
                !placedHighlighted.contains(i.value),
          ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final displayItems = _orderedItems();
    final highlightedSet = highlightedValues.toSet();

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: displayItems.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = displayItems[index];
          final isSelected = item.value == selectedValue;
          final isHighlighted =
              !isSelected && highlightedSet.contains(item.value);

          return FilterChip(
            selected: isSelected,
            showCheckmark: false,
            avatar: item.icon != null
                ? Icon(
                    item.icon,
                    size: 16,
                    color: isSelected
                        ? theme.colorScheme.onPrimaryContainer
                        : (isHighlighted
                              ? theme.colorScheme.primary
                              : semantic.subtleText),
                  )
                : null,
            label: Text(
              item.count != null ? '${item.label} (${item.count})' : item.label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: isSelected
                    ? theme.colorScheme.onPrimaryContainer
                    : (isHighlighted
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurface),
                fontWeight: (isSelected || isHighlighted)
                    ? FontWeight.w600
                    : FontWeight.w500,
              ),
            ),
            backgroundColor: isHighlighted
                ? theme.colorScheme.primaryContainer.withValues(alpha: 0.22)
                : theme.colorScheme.surfaceContainerLowest,
            selectedColor: theme.colorScheme.primaryContainer,
            side: BorderSide(
              color: isSelected
                  ? theme.colorScheme.primary.withValues(alpha: 0.45)
                  : (isHighlighted
                        ? theme.colorScheme.primary
                        : semantic.cardBorder),
              width: isHighlighted ? 1.75 : 1.0,
            ),
            onSelected: (_) => onSelected(item.value),
          );
        },
      ),
    );
  }
}
