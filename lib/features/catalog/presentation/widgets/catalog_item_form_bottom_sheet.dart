import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:grocery_planner_app/config/theme/app_color_palette.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/config/theme/app_spacing.dart';
import 'package:grocery_planner_app/features/catalog/presentation/blocs/catalog_bloc.dart';
import 'package:grocery_planner_app/features/category/presentation/blocs/category_bloc.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/catalog_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/category.dart';
import 'package:grocery_planner_app/features/shared/presentation/utils/product_visual_utils.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_visual_avatar.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/bottom_sheets/app_bottom_sheet.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/category_picker_bottom_sheet.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/product_visual_picker_bottom_sheet.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/toast/app_toast.dart';
import 'package:material_ui/material_ui.dart';

class CatalogItemFormConfig {
  final String title;
  final CatalogItem? initialItem;
  final Category? initialCategory;
  final bool isEditMode;
  final String successMessage;

  CatalogItemFormConfig({
    required this.title,
    this.initialItem,
    this.initialCategory,
    required this.isEditMode,
    required this.successMessage,
  });

  factory CatalogItemFormConfig.forAdd({Category? initialCategory}) =>
      CatalogItemFormConfig(
        title: 'Add New Catalog Item',
        initialCategory: initialCategory,
        isEditMode: false,
        successMessage: 'Catalog item added successfully',
      );

  factory CatalogItemFormConfig.forEdit(CatalogItem item) =>
      CatalogItemFormConfig(
        title: 'Edit Catalog Item',
        initialItem: item,
        isEditMode: true,
        successMessage: 'Catalog item updated successfully',
      );
}

class CatalogItemFormBottomSheet extends StatefulWidget {
  final CatalogItemFormConfig config;

  const CatalogItemFormBottomSheet({super.key, required this.config});

  static Future<void> showAdd(
    BuildContext context, {
    Category? initialCategory,
  }) {
    return AppBottomSheet.show(
      context: context,
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: context.read<CategoryBloc>()),
          BlocProvider.value(value: context.read<CatalogBloc>()),
        ],
        child: CatalogItemFormBottomSheet(
          config: CatalogItemFormConfig.forAdd(
            initialCategory: initialCategory,
          ),
        ),
      ),
    );
  }

  static Future<void> showEdit(BuildContext context, CatalogItem item) {
    return AppBottomSheet.show(
      context: context,
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: context.read<CategoryBloc>()),
          BlocProvider.value(value: context.read<CatalogBloc>()),
        ],
        child: CatalogItemFormBottomSheet(
          config: CatalogItemFormConfig.forEdit(item),
        ),
      ),
    );
  }

  @override
  State<CatalogItemFormBottomSheet> createState() =>
      _CatalogItemFormBottomSheetState();
}

class _CatalogItemFormBottomSheetState
    extends State<CatalogItemFormBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _unitController;
  late TextEditingController _barcodeController;
  Category? _selectedCategory;
  String? _selectedVisualUri;
  bool _userCustomizedVisual = false;

  @override
  void initState() {
    super.initState();
    final item = widget.config.initialItem;
    _nameController = TextEditingController(text: item?.name ?? '');
    _unitController = TextEditingController(text: item?.defaultUnit ?? '');
    _barcodeController = TextEditingController(text: item?.barcode ?? '');
    _selectedCategory = item?.category ?? widget.config.initialCategory;
    final initialVisual = item?.imageUri?.trim();
    _selectedVisualUri = (initialVisual != null && initialVisual.isNotEmpty)
        ? initialVisual
        : null;
    _userCustomizedVisual = _selectedVisualUri != null;
    _nameController.addListener(_onNameChanged);
    context.read<CategoryBloc>().add(LoadCategoriesEvent());
  }

  void _onNameChanged() {
    if (_userCustomizedVisual) return;
    final suggested = ProductVisualUtils.suggestVisualUri(_nameController.text);
    if (suggested != _selectedVisualUri) {
      setState(() => _selectedVisualUri = suggested);
    }
  }

  @override
  void dispose() {
    _nameController.removeListener(_onNameChanged);
    _nameController.dispose();
    _unitController.dispose();
    _barcodeController.dispose();
    super.dispose();
  }

  Future<void> _pickVisual(Color tintColor) async {
    final result = await ProductVisualPickerBottomSheet.show(
      context,
      initialUri: _selectedVisualUri,
      itemNameHint: _nameController.text,
      allowImageUrl: true,
      tintColor: tintColor,
    );
    if (result != null && mounted) {
      setState(() {
        _selectedVisualUri = result.imageUri;
        _userCustomizedVisual = true;
      });
    }
  }

  void _handleSubmit() {
    final catalogItem = CatalogItem(
      id: widget.config.isEditMode ? widget.config.initialItem?.id : null,
      name: _nameController.text.trim(),
      defaultUnit: _unitController.text.trim().isEmpty
          ? null
          : _unitController.text.trim(),
      barcode: _barcodeController.text.trim().isEmpty
          ? null
          : _barcodeController.text.trim(),
      category: _selectedCategory,
      imageUri: _selectedVisualUri?.trim().isEmpty == true
          ? null
          : _selectedVisualUri?.trim(),
    );

    if (widget.config.isEditMode) {
      context.read<CatalogBloc>().add(UpdateCatalogEvent(catalogItem));
    } else {
      context.read<CatalogBloc>().add(AddCatalogEvent(catalogItem));
    }
    AppToast.showSuccess(context, widget.config.successMessage);
    if (GoRouter.maybeOf(context) != null) {
      context.pop();
    } else {
      Navigator.of(context).pop();
    }
  }

  Widget _buildVisualSelector(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final tintColor = AppColorPalette.forCategory(
      theme.brightness,
      categoryId: _selectedCategory?.id,
      categoryName: _selectedCategory?.name ?? _nameController.text,
    );
    final hasVisual = _selectedVisualUri?.trim().isNotEmpty == true;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Product Visual', style: theme.textTheme.titleSmall),
        AppGap.hSm,
        Material(
          color: theme.inputDecorationTheme.fillColor ?? semantic.mutedSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _pickVisual(tintColor),
            child: Padding(
              padding: AppEdgeInsets.cardCompact,
              child: Row(
                children: [
                  AppVisualAvatar(
                    imageUri: _selectedVisualUri,
                    fallbackImageUri: _selectedCategory?.imageUri,
                    defaultIcon: Icons.inventory_2_outlined,
                    tintColor: tintColor,
                    size: 44,
                    borderRadius: 10,
                  ),
                  AppGap.wMd,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hasVisual
                              ? 'Custom Visual Selected'
                              : 'Choose Product Icon or Emoji',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          hasVisual
                              ? 'Tap to change emoji, icon, or image URL'
                              : 'Auto-suggests as you type item name',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: semantic.subtleText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (hasVisual)
                    IconButton(
                      tooltip: 'Clear visual',
                      icon: Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: semantic.subtleText,
                      ),
                      onPressed: () {
                        setState(() {
                          _selectedVisualUri = null;
                          _userCustomizedVisual = true;
                        });
                      },
                    )
                  else
                    Icon(
                      Icons.chevron_right_rounded,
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

  @override
  Widget build(BuildContext context) {
    return AppBottomSheet.form(
      title: widget.config.title,
      formKey: _formKey,
      onSubmit: _handleSubmit,
      formFields: [
        TextFormField(
          controller: _nameController,
          autofocus: !widget.config.isEditMode,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'Name',
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter an item name';
            }
            return null;
          },
        ),
        TextFormField(
          controller: _unitController,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'Default Unit (Optional)',
            border: OutlineInputBorder(),
            hintText: 'e.g., kg, liter, piece',
          ),
        ),
        TextFormField(
          controller: _barcodeController,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(
            labelText: 'Barcode (Optional)',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
        ),
        _buildVisualSelector(context),
        BlocBuilder<CategoryBloc, CategoryState>(
          builder: (context, state) {
            if (state is CategoryLoaded) {
              return CategoryPickerField(
                categories: state.allCategories,
                selectedCategory: _selectedCategory,
                onChanged: (value) {
                  setState(() => _selectedCategory = value);
                },
              );
            } else if (state is CategoryLoading) {
              return const Padding(
                padding: AppEdgeInsets.verticalSm,
                child: Center(child: CircularProgressIndicator()),
              );
            } else {
              return const Text('Failed to load categories');
            }
          },
        ),
      ],
    );
  }
}
