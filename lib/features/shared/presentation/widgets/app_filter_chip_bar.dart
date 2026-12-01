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

/// Horizontal scrollable filter chip bar with optional icons and counts.
class AppFilterChipBar<T> extends StatelessWidget {
  final List<AppFilterChipItem<T>> items;
  final T selectedValue;
  final ValueChanged<T> onSelected;
  final EdgeInsetsGeometry padding;

  const AppFilterChipBar({
    super.key,
    required this.items,
    required this.selectedValue,
    required this.onSelected,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = items[index];
          final isSelected = item.value == selectedValue;

          return FilterChip(
            selected: isSelected,
            showCheckmark: false,
            avatar: item.icon != null
                ? Icon(
                    item.icon,
                    size: 16,
                    color: isSelected
                        ? theme.colorScheme.onPrimaryContainer
                        : semantic.subtleText,
                  )
                : null,
            label: Text(
              item.count != null ? '${item.label} (${item.count})' : item.label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: isSelected
                    ? theme.colorScheme.onPrimaryContainer
                    : theme.colorScheme.onSurface,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
            backgroundColor: theme.colorScheme.surfaceContainerLowest,
            selectedColor: theme.colorScheme.primaryContainer,
            side: BorderSide(
              color: isSelected
                  ? theme.colorScheme.primary.withValues(alpha: 0.45)
                  : semantic.cardBorder,
            ),
            onSelected: (_) => onSelected(item.value),
          );
        },
      ),
    );
  }
}
