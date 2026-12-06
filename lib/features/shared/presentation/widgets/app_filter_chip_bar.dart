import 'package:flutter/foundation.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/config/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Descriptor for a single item in [AppFilterChipBar].
class AppFilterChipItem<T> {
  final T value;
  final String label;
  final IconData? icon;
  final Widget? avatarWidget;
  final int? count;

  const AppFilterChipItem({
    required this.value,
    required this.label,
    this.icon,
    this.avatarWidget,
    this.count,
  });
}

/// Horizontal scrollable filter chip bar with optional icons/avatars, counts,
/// and search-matched chip highlighting positioned beside the selected chip.
class AppFilterChipBar<T> extends StatefulWidget {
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
    this.padding = AppEdgeInsets.horizontalLg,
    this.highlightedValues = const [],
    this.positionHighlightedAfterSelected = true,
  });

  @override
  State<AppFilterChipBar<T>> createState() => _AppFilterChipBarState<T>();
}

class _AppFilterChipBarState<T> extends State<AppFilterChipBar<T>> {
  final ScrollController _scrollController = ScrollController();

  @override
  void didUpdateWidget(covariant AppFilterChipBar<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final selectionChanged = oldWidget.selectedValue != widget.selectedValue;
    final highlightsChanged = !listEquals(
      oldWidget.highlightedValues,
      widget.highlightedValues,
    );
    final shouldScrollToPromoted =
        widget.positionHighlightedAfterSelected &&
        widget.highlightedValues.isNotEmpty &&
        (highlightsChanged || selectionChanged);
    if (shouldScrollToPromoted &&
        _scrollController.hasClients &&
        _scrollController.offset > 0) {
      _scrollController.animateTo(
        0.0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  List<AppFilterChipItem<T>> _orderedItems() {
    final items = widget.items;
    final selectedValue = widget.selectedValue;
    final highlightedValues = widget.highlightedValues;

    if (!widget.positionHighlightedAfterSelected ||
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

    if (highlightedItems.isEmpty && selectedValue == items.first.value) {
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
    final highlightedSet = widget.highlightedValues.toSet();

    return SizedBox(
      height: 44,
      child: ListView.separated(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        padding: widget.padding,
        itemCount: displayItems.length,
        separatorBuilder: (_, __) => AppGap.wSm,
        itemBuilder: (context, index) {
          final item = displayItems[index];
          final isSelected = item.value == widget.selectedValue;
          final isHighlighted =
              !isSelected && highlightedSet.contains(item.value);

          return FilterChip(
            key: ValueKey<T>(item.value),
            selected: isSelected,
            showCheckmark: false,
            avatar:
                item.avatarWidget ??
                (item.icon != null
                    ? Icon(
                        item.icon,
                        size: 16,
                        color: isSelected
                            ? theme.colorScheme.onPrimaryContainer
                            : (isHighlighted
                                  ? theme.colorScheme.primary
                                  : semantic.subtleText),
                      )
                    : null),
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
            onSelected: (_) => widget.onSelected(item.value),
          );
        },
      ),
    );
  }
}
