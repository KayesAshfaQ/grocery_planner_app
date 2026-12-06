import 'package:grocery_planner_app/config/theme/app_color_palette.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/config/theme/app_spacing.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/category.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_empty_state.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_search_bar.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_visual_avatar.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/bottom_sheets/app_bottom_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// Selection wrapper distinguishing sheet dismissal (`null` Future) from
/// explicitly choosing "Uncategorized" (`CategoryPickerSelection(null)`).
class CategoryPickerSelection {
  final Category? category;

  const CategoryPickerSelection(this.category);
}

/// Compact, modern form field that displays the active [Category] with its
/// color-tinted visual badge and opens [CategoryPickerBottomSheet] on tap.
class CategoryPickerField extends StatelessWidget {
  final List<Category> categories;
  final Category? selectedCategory;
  final ValueChanged<Category?> onChanged;
  final String label;
  final String placeholder;
  final bool allowClear;

  const CategoryPickerField({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onChanged,
    this.label = 'Category',
    this.placeholder = 'Select a category',
    this.allowClear = true,
  });

  bool _isSameCategory(Category a, Category b) {
    if (a.id != null && b.id != null) return a.id == b.id;
    return a == b;
  }

  Category? _resolvedCategory() {
    final selected = selectedCategory;
    if (selected == null) return null;
    for (final cat in categories) {
      if (_isSameCategory(cat, selected)) return cat;
    }
    return selected;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final current = _resolvedCategory();
    final tintColor = current != null
        ? AppColorPalette.forCategory(
            theme.brightness,
            categoryId: current.id,
            categoryName: current.name,
          )
        : semantic.subtleText;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.titleSmall),
        AppGap.hSm,
        Material(
          color: theme.inputDecorationTheme.fillColor ?? semantic.mutedSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: current != null
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outlineVariant,
              width: current != null ? 1.5 : 1.0,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () async {
              final result = await CategoryPickerBottomSheet.show(
                context,
                categories: categories,
                selectedCategory: current,
                allowClear: allowClear,
              );
              if (result != null) {
                onChanged(result.category);
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.md,
              ),
              child: Row(
                children: [
                  if (current != null) ...[
                    AppVisualAvatar(
                      imageUri: current.imageUri,
                      defaultIcon: Icons.category_outlined,
                      tintColor: tintColor,
                      size: 32,
                      borderRadius: 8,
                      animate: false,
                    ),
                    AppGap.wMd,
                  ] else ...[
                    Icon(
                      Icons.category_outlined,
                      size: 20,
                      color: semantic.subtleText,
                    ),
                    AppGap.wMd,
                  ],
                  Expanded(
                    child: Text(
                      current?.name?.trim().isNotEmpty == true
                          ? current!.name!.trim()
                          : placeholder,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: current != null
                            ? theme.colorScheme.onSurface
                            : semantic.subtleText,
                        fontWeight: current != null
                            ? FontWeight.w500
                            : FontWeight.w400,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  AppGap.wSm,
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: semantic.subtleText,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Modern searchable modal bottom sheet listing categories with color-tinted
/// icon/emoji badges, descriptions, and active checkmarks.
class CategoryPickerBottomSheet extends StatefulWidget {
  final List<Category> categories;
  final Category? selectedCategory;
  final bool allowClear;

  const CategoryPickerBottomSheet({
    super.key,
    required this.categories,
    this.selectedCategory,
    this.allowClear = true,
  });

  static Future<CategoryPickerSelection?> show(
    BuildContext context, {
    required List<Category> categories,
    Category? selectedCategory,
    bool allowClear = true,
  }) {
    return AppBottomSheet.show<CategoryPickerSelection>(
      context: context,
      child: CategoryPickerBottomSheet(
        categories: categories,
        selectedCategory: selectedCategory,
        allowClear: allowClear,
      ),
    );
  }

  @override
  State<CategoryPickerBottomSheet> createState() =>
      _CategoryPickerBottomSheetState();
}

class _CategoryPickerBottomSheetState extends State<CategoryPickerBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _isSelected(Category category) {
    final selected = widget.selectedCategory;
    if (selected == null) return false;
    if (selected.id != null && category.id != null) {
      return selected.id == category.id;
    }
    return selected == category;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final trimmed = _searchQuery.trim().toLowerCase();
    final filtered = widget.categories.where((cat) {
      if (trimmed.isEmpty) return true;
      final name = (cat.name ?? '').toLowerCase();
      final desc = (cat.description ?? '').toLowerCase();
      return name.contains(trimmed) || desc.contains(trimmed);
    }).toList();

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.78,
      ),
      child: AppBottomSheet(
        title: 'Choose Category',
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSearchBar(
              controller: _searchController,
              hintText: 'Search categories...',
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
            AppGap.hMd,
            Expanded(
              child: filtered.isEmpty
                  ? const Center(
                      child: AppEmptyState(
                        icon: Icons.category_outlined,
                        title: 'No matching categories',
                        description: 'Try a different search term.',
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      itemCount:
                          filtered.length +
                          (widget.allowClear && trimmed.isEmpty ? 1 : 0),
                      separatorBuilder: (_, __) => AppGap.hSm,
                      itemBuilder: (context, index) {
                        final showClearTile =
                            widget.allowClear && trimmed.isEmpty;
                        if (showClearTile && index == 0) {
                          final isSelected = widget.selectedCategory == null;
                          return _CategoryOptionTile(
                            title: 'Uncategorized',
                            subtitle: 'No category assigned',
                            isSelected: isSelected,
                            leading: AppVisualAvatar(
                              defaultIcon: Icons.block_rounded,
                              tintColor: semantic.subtleText,
                              size: 40,
                              borderRadius: 10,
                              animate: false,
                            ),
                            onTap: () =>
                                Navigator.of(context)
                                    .pop(const CategoryPickerSelection(null)),
                          );
                        }

                        final cat = filtered[showClearTile ? index - 1 : index];
                        final isSelected = _isSelected(cat);
                        final tint = AppColorPalette.forCategory(
                          theme.brightness,
                          categoryId: cat.id,
                          categoryName: cat.name,
                        );
                        final desc = cat.description?.trim();

                        return _CategoryOptionTile(
                          title: cat.name?.trim().isNotEmpty == true
                              ? cat.name!.trim()
                              : 'Unnamed Category',
                          subtitle: (desc != null && desc.isNotEmpty)
                              ? desc
                              : null,
                          isSelected: isSelected,
                          leading: AppVisualAvatar(
                            imageUri: cat.imageUri,
                            defaultIcon: Icons.category_outlined,
                            tintColor: tint,
                            size: 40,
                            borderRadius: 10,
                            animate: false,
                          ),
                          onTap: () =>
                              Navigator.of(context)
                                  .pop(CategoryPickerSelection(cat)),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryOptionTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool isSelected;
  final Widget leading;
  final VoidCallback onTap;

  const _CategoryOptionTile({
    required this.title,
    this.subtitle,
    required this.isSelected,
    required this.leading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return Material(
      color: isSelected
          ? theme.colorScheme.primaryContainer.withValues(alpha: 0.45)
          : theme.colorScheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isSelected ? theme.colorScheme.primary : semantic.cardBorder,
          width: isSelected ? 1.5 : 1.0,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: AppEdgeInsets.card,
          child: Row(
            children: [
              leading,
              AppGap.wMd,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (subtitle != null) ...[
                      AppGap.hXxs,
                      Text(
                        subtitle!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: semantic.subtleText,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              if (isSelected) ...[
                AppGap.wSm,
                Icon(
                  Icons.check_circle_rounded,
                  color: theme.colorScheme.primary,
                  size: 22,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
