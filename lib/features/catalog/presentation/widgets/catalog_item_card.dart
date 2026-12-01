import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/features/category/presentation/utils/category_icon_utils.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/catalog_item.dart';

/// Modern Material 3 card for a [CatalogItem] displaying an optional thumbnail
/// (with graceful category-icon fallback), category pill, unit chip, and quick-add.
class CatalogItemCard extends StatelessWidget {
  final CatalogItem item;
  final VoidCallback onQuickAdd;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const CatalogItemCard({
    super.key,
    required this.item,
    required this.onQuickAdd,
    required this.onEdit,
    required this.onDelete,
  });

  static const List<Color> _badgePalette = [
    Color(0xFF00C97B),
    Color(0xFF0EA5E9),
    Color(0xFFF59E0B),
    Color(0xFF8B5CF6),
    Color(0xFFEC4899),
    Color(0xFF14B8A6),
    Color(0xFFF97316),
    Color(0xFF6366F1),
  ];

  Color _badgeColor(ThemeData theme) {
    final seed = item.category?.id ?? item.name.hashCode;
    return _badgePalette[seed.abs() % _badgePalette.length];
  }

  Widget _buildLeadingAvatar(ThemeData theme, Color tintColor) {
    final fallbackIcon =
        CategoryIconUtils.parseIconFromUri(item.category?.imageUri) ??
        Icons.inventory_2_outlined;

    final fallback = Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: tintColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(fallbackIcon, color: tintColor, size: 22),
    );

    final uri = item.imageUri?.trim();
    if (uri == null || uri.isEmpty) {
      return fallback;
    }

    final isNetwork = uri.startsWith('http://') || uri.startsWith('https://');
    if (isNetwork) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          uri,
          width: 48,
          height: 48,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => fallback,
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.file(
        File(uri),
        width: 48,
        height: 48,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final tintColor = _badgeColor(theme);
    final categoryName = item.category?.name?.trim();
    final unit = item.defaultUnit?.trim();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onQuickAdd,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              _buildLeadingAvatar(theme, tintColor),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: tintColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            (categoryName != null && categoryName.isNotEmpty)
                                ? categoryName
                                : 'Uncategorized',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: tintColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (unit != null && unit.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: semantic.mutedSurface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: semantic.cardBorder),
                            ),
                            child: Text(
                              unit,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: semantic.subtleText,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              IconButton.filledTonal(
                tooltip: 'Quick add to list',
                onPressed: onQuickAdd,
                style: IconButton.styleFrom(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  foregroundColor: theme.colorScheme.onPrimaryContainer,
                  minimumSize: const Size(36, 36),
                  padding: EdgeInsets.zero,
                ),
                icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
              ),
              PopupMenuButton<String>(
                tooltip: 'More options',
                icon: Icon(Icons.more_vert_rounded, color: semantic.subtleText),
                onSelected: (value) {
                  if (value == 'edit') {
                    onEdit();
                  } else if (value == 'delete') {
                    onDelete();
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 18),
                        SizedBox(width: 10),
                        Text('Edit item'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outline,
                          size: 18,
                          color: theme.colorScheme.error,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Delete',
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
