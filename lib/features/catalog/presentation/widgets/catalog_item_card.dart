import 'package:material_ui/material_ui.dart';
import 'package:grocery_planner_app/config/theme/app_color_palette.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/config/theme/app_spacing.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/catalog_item.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_visual_avatar.dart';

/// Modern Material 3 card for a [CatalogItem] displaying a rich animated
/// visual (emoji, vector icon, or image URL with category fallback), category
/// pill, unit chip, and quick-add action.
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

  Color _badgeColor(ThemeData theme) {
    return AppColorPalette.forCategory(
      theme.brightness,
      categoryId: item.category?.id,
      categoryName: item.category?.name ?? item.name,
    );
  }

  Widget _buildLeadingAvatar(Color tintColor) {
    return AppVisualAvatar(
      imageUri: item.imageUri,
      fallbackImageUri: item.category?.imageUri,
      defaultIcon: Icons.inventory_2_outlined,
      tintColor: tintColor,
      size: 48,
      borderRadius: 12,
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
          padding: AppEdgeInsets.card,
          child: Row(
            children: [
              _buildLeadingAvatar(tintColor),
              AppGap.wMd,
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
                    AppGap.hXs,
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: AppEdgeInsets.chip,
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
                            padding: AppEdgeInsets.chip,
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
              AppGap.wXs,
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
                        AppGap.wSm,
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
                        AppGap.wSm,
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
