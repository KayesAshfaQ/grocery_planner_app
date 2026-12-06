import 'package:grocery_planner_app/config/theme/app_icons.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/config/theme/app_spacing.dart';
import 'package:grocery_planner_app/features/category/presentation/utils/category_icon_utils.dart';
import 'package:grocery_planner_app/features/shared/presentation/utils/product_visual_utils.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_empty_state.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_search_bar.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_visual_avatar.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/bottom_sheets/app_bottom_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// Result returned by [ProductVisualPickerBottomSheet.show].
/// A `null` Future result means the user dismissed without changes;
/// a [ProductVisualSelection] with `imageUri == null` means cleared.
class ProductVisualSelection {
  final String? imageUri;

  const ProductVisualSelection(this.imageUri);
}

/// Custom searchable bottom sheet for picking a colorful product emoji,
/// curated/Line Awesome vector icon, or optional image URL.
class ProductVisualPickerBottomSheet extends StatefulWidget {
  final String? initialUri;
  final String? itemNameHint;
  final bool allowImageUrl;
  final Color? tintColor;

  const ProductVisualPickerBottomSheet({
    super.key,
    this.initialUri,
    this.itemNameHint,
    this.allowImageUrl = true,
    this.tintColor,
  });

  static Future<ProductVisualSelection?> show(
    BuildContext context, {
    String? initialUri,
    String? itemNameHint,
    bool allowImageUrl = true,
    Color? tintColor,
  }) {
    return AppBottomSheet.show<ProductVisualSelection>(
      context: context,
      child: ProductVisualPickerBottomSheet(
        initialUri: initialUri,
        itemNameHint: itemNameHint,
        allowImageUrl: allowImageUrl,
        tintColor: tintColor,
      ),
    );
  }

  @override
  State<ProductVisualPickerBottomSheet> createState() =>
      _ProductVisualPickerBottomSheetState();
}

class _ProductVisualPickerBottomSheetState
    extends State<ProductVisualPickerBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  late final TextEditingController _urlController;
  final GlobalKey<FormState> _urlFormKey = GlobalKey<FormState>();

  String _searchQuery = '';
  int _selectedTab = 0; // 0 = Products, 1 = Icons, 2 = Image URL
  String? _previewUri;

  @override
  void initState() {
    super.initState();
    _previewUri = widget.initialUri;
    final initialVisual = ProductVisualUtils.parse(widget.initialUri);
    _urlController = TextEditingController(
      text: initialVisual is NetworkImageVisual ? initialVisual.url : '',
    );
    if (initialVisual is IconVisual) {
      _selectedTab = 1;
    } else if (initialVisual is NetworkImageVisual && widget.allowImageUrl) {
      _selectedTab = 2;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  void _selectAndClose(String? uri) {
    Navigator.of(context).pop(ProductVisualSelection(uri));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final tint = widget.tintColor ?? theme.colorScheme.primary;
    final suggestedUri = widget.itemNameHint != null
        ? ProductVisualUtils.suggestVisualUri(widget.itemNameHint!)
        : null;
    final suggestedVisual = ProductVisualUtils.parse(suggestedUri);
    final hasPreview = _previewUri?.trim().isNotEmpty == true;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.82,
      ),
      child: AppBottomSheet(
        title: 'Choose Visual',
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                AppVisualAvatar(
                  imageUri: _previewUri,
                  defaultIcon: Icons.shopping_bag_outlined,
                  tintColor: tint,
                  size: 48,
                ),
                AppGap.wMd,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasPreview ? 'Current Visual' : 'No visual selected',
                        style: theme.textTheme.titleSmall,
                      ),
                      Text(
                        widget.allowImageUrl
                            ? 'Pick an emoji, icon, or image URL'
                            : 'Pick an emoji or vector icon',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: semantic.subtleText,
                        ),
                      ),
                    ],
                  ),
                ),
                if (hasPreview)
                  TextButton(
                    onPressed: () => _selectAndClose(null),
                    child: const Text('Clear'),
                  ),
              ],
            ),
            if (suggestedVisual is EmojiVisual &&
                suggestedUri != _previewUri) ...[
              AppGap.hSm,
              Align(
                alignment: Alignment.centerLeft,
                child: ActionChip(
                  avatar: Text(suggestedVisual.emoji),
                  label: Text('Suggested for "${widget.itemNameHint!.trim()}"'),
                  onPressed: () => _selectAndClose(suggestedUri),
                ),
              ),
            ],
            AppGap.hMd,
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<int>(
                segments: [
                  const ButtonSegment<int>(
                    value: 0,
                    icon: Icon(Icons.emoji_food_beverage_outlined, size: 18),
                    label: Text('Products'),
                  ),
                  const ButtonSegment<int>(
                    value: 1,
                    icon: Icon(Icons.apps_rounded, size: 18),
                    label: Text('Icons'),
                  ),
                  if (widget.allowImageUrl)
                    const ButtonSegment<int>(
                      value: 2,
                      icon: Icon(Icons.link_rounded, size: 18),
                      label: Text('URL'),
                    ),
                ],
                selected: {_selectedTab},
                onSelectionChanged: (selection) {
                  setState(() => _selectedTab = selection.first);
                },
              ),
            ),
            if (_selectedTab != 2) ...[
              AppGap.hMd,
              AppSearchBar(
                controller: _searchController,
                hintText: _selectedTab == 0
                    ? 'Search products (e.g. apple, rice, soap)...'
                    : 'Search icons (e.g. cart, carrot, fish)...',
                onChanged: (value) => setState(() => _searchQuery = value),
              ),
            ],
            AppGap.hMd,
            Expanded(
              child: switch (_selectedTab) {
                0 => _buildProductsGrid(theme, semantic, tint),
                1 => _buildIconsGrid(theme, semantic, tint),
                _ => _buildImageUrlTab(theme, tint),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductsGrid(
    ThemeData theme,
    AppSemanticColors semantic,
    Color tint,
  ) {
    final lowerQuery = _searchQuery.trim().toLowerCase();
    final filteredGroups = <(String title, List<ProductEmojiEntry> entries)>[];

    for (final group in ProductVisualUtils.emojiGroups) {
      final matches = group.entries
          .where((e) => e.matches(lowerQuery))
          .toList();
      if (matches.isNotEmpty) {
        filteredGroups.add((group.title, matches));
      }
    }

    if (filteredGroups.isEmpty) {
      return const Center(
        child: AppEmptyState(
          icon: Icons.search_off_rounded,
          title: 'No matching visuals',
          description:
              'Try another product keyword or switch to the Icons tab.',
        ),
      );
    }

    return CustomScrollView(
      slivers: [
        for (final group in filteredGroups) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(
                top: AppSpacing.xs,
                bottom: AppSpacing.sm,
              ),
              child: Text(
                group.$1,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: semantic.subtleText,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 72,
                mainAxisSpacing: AppSpacing.sm,
                crossAxisSpacing: AppSpacing.sm,
                childAspectRatio: 1.0,
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                final entry = group.$2[index];
                final uri = entry.uri;
                final isSelected = _previewUri == uri;

                return Tooltip(
                  message: entry.label,
                  child: Material(
                    color: isSelected
                        ? theme.colorScheme.primaryContainer
                        : semantic.mutedSurface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: isSelected
                            ? theme.colorScheme.primary
                            : semantic.cardBorder,
                        width: isSelected ? 1.75 : 1.0,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _selectAndClose(uri),
                      child: Center(
                        child: Text(
                          entry.emoji,
                          style: const TextStyle(fontSize: 28),
                        ),
                      ),
                    ),
                  ),
                );
              }, childCount: group.$2.length),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildIconsGrid(
    ThemeData theme,
    AppSemanticColors semantic,
    Color tint,
  ) {
    final lowerQuery = _searchQuery.trim().toLowerCase();
    final curated = ProductVisualUtils.curatedVectorIcons
        .where((entry) => entry.matches(lowerQuery))
        .toList();

    final curatedCodePoints = curated.map((e) => e.icon.codePoint).toSet();
    final extraLineIcons = AppIcons.lineIcons.entries.where((entry) {
      if (curatedCodePoints.contains(entry.value.data.codePoint)) {
        return false;
      }
      if (lowerQuery.isEmpty) return true;
      return entry.key.toLowerCase().replaceAll('_', ' ').contains(lowerQuery);
    }).toList();

    if (curated.isEmpty && extraLineIcons.isEmpty) {
      return const Center(
        child: AppEmptyState(
          icon: Icons.search_off_rounded,
          title: 'No matching icons',
          description: 'Try another keyword like cart, carrot, fish, or soap.',
        ),
      );
    }

    return CustomScrollView(
      slivers: [
        if (curated.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(
                top: AppSpacing.xs,
                bottom: AppSpacing.sm,
              ),
              child: Text(
                'Grocery & Shopping',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: semantic.subtleText,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 64,
                mainAxisSpacing: AppSpacing.sm,
                crossAxisSpacing: AppSpacing.sm,
                childAspectRatio: 1.0,
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                final entry = curated[index];
                final uri = entry.uri;
                final isSelected = uri != null && _previewUri == uri;

                return _VectorIconTile(
                  tooltip: entry.label,
                  icon: entry.icon,
                  isSelected: isSelected,
                  tintColor: tint,
                  onTap: () => _selectAndClose(uri),
                );
              }, childCount: curated.length),
            ),
          ),
        ],
        if (extraLineIcons.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(
                top: AppSpacing.xs,
                bottom: AppSpacing.sm,
              ),
              child: Text(
                'All Icons',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: semantic.subtleText,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 64,
                mainAxisSpacing: AppSpacing.sm,
                crossAxisSpacing: AppSpacing.sm,
                childAspectRatio: 1.0,
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                final entry = extraLineIcons[index];
                final uri = CategoryIconUtils.iconToUri(entry.value.data);
                final isSelected = uri != null && _previewUri == uri;

                return _VectorIconTile(
                  tooltip: entry.key.replaceAll('_', ' '),
                  icon: entry.value.data,
                  isSelected: isSelected,
                  tintColor: tint,
                  onTap: () => _selectAndClose(uri),
                );
              }, childCount: extraLineIcons.length),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildImageUrlTab(ThemeData theme, Color tint) {
    return Form(
      key: _urlFormKey,
      child: SingleChildScrollView(
        padding: AppEdgeInsets.sheetScrollTop,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _urlController,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.done,
              onChanged: (value) {
                setState(() => _previewUri = value.trim());
              },
              decoration: const InputDecoration(
                labelText: 'Image URL',
                hintText: 'https://example.com/product.png',
                prefixIcon: Icon(Icons.link_rounded),
              ),
              validator: (value) {
                final trimmed = value?.trim() ?? '';
                if (trimmed.isEmpty) {
                  return 'Please enter an image URL';
                }
                final uri = Uri.tryParse(trimmed);
                if (uri == null ||
                    !(uri.isScheme('http') || uri.isScheme('https')) ||
                    uri.host.isEmpty) {
                  return 'Enter a valid http:// or https:// URL';
                }
                return null;
              },
            ),
            AppGap.hLg,
            Center(
              child: AppVisualAvatar(
                imageUri: _previewUri,
                defaultIcon: Icons.image_outlined,
                tintColor: tint,
                size: 72,
              ),
            ),
            AppGap.hLg,
            FilledButton.icon(
              onPressed: () {
                if (_urlFormKey.currentState?.validate() == true) {
                  _selectAndClose(_urlController.text.trim());
                }
              },
              icon: const Icon(Icons.check_rounded),
              label: const Text('Use Image URL'),
            ),
          ],
        ),
      ),
    );
  }
}

class _VectorIconTile extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final bool isSelected;
  final Color tintColor;
  final VoidCallback onTap;

  const _VectorIconTile({
    required this.tooltip,
    required this.icon,
    required this.isSelected,
    required this.tintColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: isSelected
            ? theme.colorScheme.primaryContainer
            : semantic.mutedSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isSelected ? theme.colorScheme.primary : semantic.cardBorder,
            width: isSelected ? 1.75 : 1.0,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: Icon(
              icon,
              size: 24,
              color: isSelected
                  ? theme.colorScheme.onPrimaryContainer
                  : tintColor,
            ),
          ),
        ),
      ),
    );
  }
}
