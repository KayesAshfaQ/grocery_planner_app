import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/config/theme/app_spacing.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_list.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_empty_state.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_search_bar.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/bottom_sheets/app_bottom_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// Compact, modern form field that displays the active [PurchaseList] with its
/// item count and Active/Purchased status badge and opens
/// [ShoppingListPickerBottomSheet] on tap.
class ShoppingListPickerField extends StatelessWidget {
  final List<PurchaseList> lists;
  final PurchaseList? selectedList;
  final ValueChanged<PurchaseList> onChanged;
  final String label;
  final String placeholder;
  final String sheetTitle;
  final Set<int> alreadyContainsItemListIds;
  final Future<PurchaseList?> Function(String name)? onCreateNewList;
  final FormFieldValidator<PurchaseList>? validator;

  const ShoppingListPickerField({
    super.key,
    required this.lists,
    required this.selectedList,
    required this.onChanged,
    this.label = 'Target Shopping List',
    this.placeholder = 'Select a shopping list',
    this.sheetTitle = 'Choose Shopping List',
    this.alreadyContainsItemListIds = const <int>{},
    this.onCreateNewList,
    this.validator,
  });

  bool _isSameList(PurchaseList a, PurchaseList b) {
    if (a.id != null && b.id != null) return a.id == b.id;
    return a == b;
  }

  PurchaseList? _resolvedList() {
    final selected = selectedList;
    if (selected == null) return null;
    for (final list in lists) {
      if (_isSameList(list, selected)) return list;
    }
    return selected;
  }

  String _displayName(PurchaseList list) {
    final trimmed = list.name?.trim();
    if (trimmed != null && trimmed.isNotEmpty) return trimmed;
    return list.id != null ? 'List #${list.id}' : 'Shopping List';
  }

  @override
  Widget build(BuildContext context) {
    final current = _resolvedList();

    return FormField<PurchaseList>(
      key: ValueKey('shopping_list_picker_field_${current?.id}'),
      initialValue: current,
      validator: validator,
      builder: (fieldState) {
        final theme = Theme.of(context);
        final semantic = context.semanticColors;
        final hasError = fieldState.hasError;
        final isCompleted = current?.isCompleted == true;
        final itemCount = current?.purchaseItems.length ?? 0;

        final borderColor = hasError
            ? theme.colorScheme.error
            : (current != null
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outlineVariant);

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.titleSmall),
            AppGap.hSm,
            Material(
              color:
                  theme.inputDecorationTheme.fillColor ?? semantic.mutedSurface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: borderColor,
                  width: (current != null || hasError) ? 1.5 : 1.0,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () async {
                  final picked = await ShoppingListPickerBottomSheet.show(
                    context,
                    title: sheetTitle,
                    lists: lists,
                    selectedList: current,
                    alreadyContainsItemListIds: alreadyContainsItemListIds,
                    onCreateNewList: onCreateNewList,
                  );
                  if (picked != null) {
                    fieldState.didChange(picked);
                    onChanged(picked);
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
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: isCompleted
                                ? semantic.mutedSurface
                                : theme.colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            isCompleted
                                ? Icons.check_circle_outline_rounded
                                : Icons.shopping_bag_outlined,
                            size: 18,
                            color: isCompleted
                                ? semantic.subtleText
                                : theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                        AppGap.wMd,
                      ] else ...[
                        Icon(
                          Icons.shopping_bag_outlined,
                          size: 20,
                          color: semantic.subtleText,
                        ),
                        AppGap.wMd,
                      ],
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              current != null
                                  ? _displayName(current)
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
                            if (current != null) ...[
                              AppGap.hXxs,
                              Text(
                                '$itemCount ${itemCount == 1 ? 'item' : 'items'} · ${isCompleted ? 'Purchased' : 'Active'}',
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
            if (hasError && fieldState.errorText != null) ...[
              AppGap.hXs,
              Padding(
                padding: AppEdgeInsets.horizontalSm,
                child: Text(
                  fieldState.errorText!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Modern searchable modal bottom sheet listing [PurchaseList]s with Active /
/// Purchased status pills, item counts, `"Already in list"` indicator, and an
/// optional inline `"+ Create New List"` action.
class ShoppingListPickerBottomSheet extends StatefulWidget {
  final String title;
  final List<PurchaseList> lists;
  final PurchaseList? selectedList;
  final Set<int> alreadyContainsItemListIds;
  final Future<PurchaseList?> Function(String name)? onCreateNewList;

  const ShoppingListPickerBottomSheet({
    super.key,
    this.title = 'Choose Shopping List',
    required this.lists,
    this.selectedList,
    this.alreadyContainsItemListIds = const <int>{},
    this.onCreateNewList,
  });

  static Future<PurchaseList?> show(
    BuildContext context, {
    String title = 'Choose Shopping List',
    required List<PurchaseList> lists,
    PurchaseList? selectedList,
    Set<int> alreadyContainsItemListIds = const <int>{},
    Future<PurchaseList?> Function(String name)? onCreateNewList,
  }) {
    return AppBottomSheet.show<PurchaseList>(
      context: context,
      child: ShoppingListPickerBottomSheet(
        title: title,
        lists: lists,
        selectedList: selectedList,
        alreadyContainsItemListIds: alreadyContainsItemListIds,
        onCreateNewList: onCreateNewList,
      ),
    );
  }

  @override
  State<ShoppingListPickerBottomSheet> createState() =>
      _ShoppingListPickerBottomSheetState();
}

class _ShoppingListPickerBottomSheetState
    extends State<ShoppingListPickerBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _newListController = TextEditingController();
  String _searchQuery = '';
  bool _showCreateForm = false;
  bool _isCreating = false;

  @override
  void dispose() {
    _searchController.dispose();
    _newListController.dispose();
    super.dispose();
  }

  bool _isSelected(PurchaseList list) {
    final selected = widget.selectedList;
    if (selected == null) return false;
    if (selected.id != null && list.id != null) {
      return selected.id == list.id;
    }
    return selected == list;
  }

  String _displayName(PurchaseList list) {
    final trimmed = list.name?.trim();
    if (trimmed != null && trimmed.isNotEmpty) return trimmed;
    return list.id != null ? 'List #${list.id}' : 'Shopping List';
  }

  Future<void> _handleCreate(String rawName) async {
    final callback = widget.onCreateNewList;
    final name = rawName.trim();
    if (callback == null || name.isEmpty || _isCreating) return;
    setState(() => _isCreating = true);
    try {
      final created = await callback(name);
      if (!mounted) return;
      if (created != null) {
        Navigator.of(context).pop(created);
      } else {
        setState(() => _isCreating = false);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isCreating = false);
      }
    }
  }

  Widget _buildCreateInlineCard(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    if (!_showCreateForm) {
      return Material(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.35),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: theme.colorScheme.primary.withValues(alpha: 0.35),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => setState(() => _showCreateForm = true),
          child: Padding(
            padding: AppEdgeInsets.cardCompact,
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.playlist_add_rounded,
                    size: 20,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                AppGap.wMd,
                Expanded(
                  child: Text(
                    '+ Create New List',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: theme.colorScheme.primary,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: AppEdgeInsets.allMd,
      decoration: BoxDecoration(
        color: semantic.mutedSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.colorScheme.primary, width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _newListController,
            autofocus: true,
            enabled: !_isCreating,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onSubmitted: _handleCreate,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'New List Name',
              hintText: 'e.g., Weekend Groceries',
              prefixIcon: Icon(Icons.shopping_bag_outlined),
            ),
          ),
          AppGap.hSm,
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: _isCreating
                    ? null
                    : () {
                        _newListController.clear();
                        setState(() => _showCreateForm = false);
                      },
                child: const Text('Cancel'),
              ),
              AppGap.wSm,
              FilledButton.icon(
                onPressed: _isCreating || _newListController.text.trim().isEmpty
                    ? null
                    : () => _handleCreate(_newListController.text),
                icon: _isCreating
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check_rounded, size: 18),
                label: const Text('Create'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = _searchQuery.trim().toLowerCase();
    final filtered = widget.lists.where((list) {
      if (trimmed.isEmpty) return true;
      final name = _displayName(list).toLowerCase();
      final note = (list.note ?? '').toLowerCase();
      return name.contains(trimmed) || note.contains(trimmed);
    }).toList();

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.78,
      ),
      child: AppBottomSheet(
        title: widget.title,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSearchBar(
              controller: _searchController,
              hintText: 'Search shopping lists...',
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
            if (widget.onCreateNewList != null) ...[
              AppGap.hSm,
              _buildCreateInlineCard(context),
            ],
            AppGap.hMd,
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: AppEmptyState(
                        icon: Icons.shopping_bag_outlined,
                        title: 'No matching lists',
                        description: trimmed.isNotEmpty
                            ? 'Try a different search term or create a new list.'
                            : 'Create a shopping list to get started.',
                        actionLabel:
                            (widget.onCreateNewList != null &&
                                trimmed.isNotEmpty)
                            ? 'Create "${_searchQuery.trim()}"'
                            : null,
                        actionIcon: Icons.add_rounded,
                        onAction:
                            (widget.onCreateNewList != null &&
                                trimmed.isNotEmpty)
                            ? () => _handleCreate(_searchQuery.trim())
                            : null,
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => AppGap.hSm,
                      itemBuilder: (context, index) {
                        final list = filtered[index];
                        final isSelected = _isSelected(list);
                        final alreadyContains =
                            list.id != null &&
                            widget.alreadyContainsItemListIds.contains(list.id);

                        return _ShoppingListOptionTile(
                          title: _displayName(list),
                          itemCount: list.purchaseItems.length,
                          isCompleted: list.isCompleted == true,
                          alreadyContainsItem: alreadyContains,
                          isSelected: isSelected,
                          onTap: () => Navigator.of(context).pop(list),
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

class _ShoppingListOptionTile extends StatelessWidget {
  final String title;
  final int itemCount;
  final bool isCompleted;
  final bool alreadyContainsItem;
  final bool isSelected;
  final VoidCallback onTap;

  const _ShoppingListOptionTile({
    required this.title,
    required this.itemCount,
    required this.isCompleted,
    required this.alreadyContainsItem,
    required this.isSelected,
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
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isCompleted
                      ? semantic.mutedSurface
                      : theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Icon(
                  isCompleted
                      ? Icons.check_circle_outline_rounded
                      : Icons.shopping_bag_outlined,
                  size: 20,
                  color: isCompleted
                      ? semantic.subtleText
                      : theme.colorScheme.onPrimaryContainer,
                ),
              ),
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
                    AppGap.hXs,
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        Container(
                          padding: AppEdgeInsets.chip,
                          decoration: BoxDecoration(
                            color: semantic.mutedSurface,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '$itemCount ${itemCount == 1 ? 'item' : 'items'}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: semantic.subtleText,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Container(
                          padding: AppEdgeInsets.chip,
                          decoration: BoxDecoration(
                            color: isCompleted
                                ? semantic.mutedSurface
                                : theme.colorScheme.primaryContainer.withValues(
                                    alpha: 0.65,
                                  ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            isCompleted ? 'Purchased' : 'Active',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: isCompleted
                                  ? semantic.subtleText
                                  : theme.colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (alreadyContainsItem)
                          Container(
                            padding: AppEdgeInsets.chip,
                            decoration: BoxDecoration(
                              color: semantic.warningContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Already in list',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: semantic.onWarningContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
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
