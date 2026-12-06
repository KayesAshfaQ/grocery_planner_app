import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:grocery_planner_app/config/theme/app_color_palette.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/config/theme/app_spacing.dart';
import 'package:grocery_planner_app/features/category/presentation/blocs/category_bloc.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/category.dart';
import 'package:grocery_planner_app/features/shared/presentation/utils/product_visual_utils.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_visual_avatar.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/bottom_sheets/app_bottom_sheet.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/product_visual_picker_bottom_sheet.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/toast/app_toast.dart';
import 'package:material_ui/material_ui.dart';

/// Configuration class for category form behavior
class CategoryFormConfig {
  final String title;
  final Category? initialCategory;
  final bool isEditMode;
  final String successMessage;

  const CategoryFormConfig._({
    required this.title,
    required this.isEditMode,
    required this.successMessage,
    this.initialCategory,
  });

  /// Factory constructor for add mode
  factory CategoryFormConfig.forAdd() {
    return const CategoryFormConfig._(
      title: 'Add New Category',
      isEditMode: false,
      successMessage: 'Category added successfully',
    );
  }

  /// Factory constructor for edit mode
  factory CategoryFormConfig.forEdit(Category category) {
    return CategoryFormConfig._(
      title: 'Edit Category',
      isEditMode: true,
      successMessage: 'Category updated successfully',
      initialCategory: category,
    );
  }
}

/// Unified category form widget supporting both add and edit modes
class CategoryFormBottomSheet extends StatefulWidget {
  final CategoryFormConfig config;

  const CategoryFormBottomSheet._({super.key, required this.config});

  @override
  State<CategoryFormBottomSheet> createState() =>
      _CategoryFormBottomSheetState();

  /// Factory constructor for add mode
  factory CategoryFormBottomSheet.forAdd() {
    return CategoryFormBottomSheet._(config: CategoryFormConfig.forAdd());
  }

  /// Factory constructor for edit mode
  factory CategoryFormBottomSheet.forEdit(Category category) {
    return CategoryFormBottomSheet._(
      config: CategoryFormConfig.forEdit(category),
    );
  }

  /// Show add category bottom sheet
  static Future<void> showAdd(BuildContext context) {
    return AppBottomSheet.show(
      context: context,
      child: BlocProvider.value(
        value: context.read<CategoryBloc>(),
        child: CategoryFormBottomSheet.forAdd(),
      ),
    );
  }

  /// Show edit category bottom sheet
  static Future<void> showEdit(BuildContext context, Category category) {
    return AppBottomSheet.show(
      context: context,
      child: BlocProvider.value(
        value: context.read<CategoryBloc>(),
        child: CategoryFormBottomSheet.forEdit(category),
      ),
    );
  }
}

class _CategoryFormBottomSheetState extends State<CategoryFormBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  String? _selectedVisualUri;
  bool _userCustomizedVisual = false;

  @override
  void initState() {
    super.initState();
    final category = widget.config.initialCategory;
    _nameController = TextEditingController(text: category?.name ?? '');
    _descriptionController = TextEditingController(
      text: category?.description ?? '',
    );
    final initialVisual = category?.imageUri?.trim();
    _selectedVisualUri = (initialVisual != null && initialVisual.isNotEmpty)
        ? initialVisual
        : null;
    _userCustomizedVisual = _selectedVisualUri != null;
    _nameController.addListener(_onNameChanged);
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
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickVisual(Color tintColor) async {
    final result = await ProductVisualPickerBottomSheet.show(
      context,
      initialUri: _selectedVisualUri,
      itemNameHint: _nameController.text,
      allowImageUrl: false,
      tintColor: tintColor,
    );
    if (result != null && mounted) {
      setState(() {
        _selectedVisualUri = result.imageUri;
        _userCustomizedVisual = true;
      });
    }
  }

  /// Handle form submission for both add and edit modes
  void _handleSubmit() {
    final categoryName = _nameController.text.trim();
    final category = Category(
      id: widget.config.isEditMode ? widget.config.initialCategory?.id : null,
      name: categoryName,
      description: _descriptionController.text.trim(),
      imageUri: _selectedVisualUri?.trim().isEmpty == true
          ? null
          : _selectedVisualUri?.trim(),
    );

    if (widget.config.isEditMode) {
      context.read<CategoryBloc>().add(UpdateCategoryEvent(category));
    } else {
      context.read<CategoryBloc>().add(AddCategoryEvent(category));
    }

    if (GoRouter.maybeOf(context) != null) {
      context.pop();
    } else {
      Navigator.of(context).pop();
    }

    AppToast.showSuccess(context, widget.config.successMessage);
  }

  /// Build visual selection widget
  Widget _buildVisualSelector(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final tintColor = AppColorPalette.forCategory(
      theme.brightness,
      categoryId: widget.config.initialCategory?.id,
      categoryName: _nameController.text.trim().isNotEmpty
          ? _nameController.text.trim()
          : widget.config.initialCategory?.name,
    );
    final hasVisual = _selectedVisualUri?.trim().isNotEmpty == true;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Category Icon (Optional)', style: theme.textTheme.titleSmall),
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
                    defaultIcon: Icons.category_outlined,
                    tintColor: tintColor,
                    size: 44,
                    borderRadius: 10,
                  ),
                  AppGap.wMd,
                  Expanded(
                    child: Text(
                      hasVisual ? 'Visual Selected' : 'Select Icon',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (hasVisual)
                    IconButton(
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
                      tooltip: 'Remove icon',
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
          decoration: const InputDecoration(
            labelText: 'Name',
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter a category name';
            }
            return null;
          },
        ),
        TextFormField(
          controller: _descriptionController,
          decoration: const InputDecoration(
            labelText: 'Description (Optional)',
            border: OutlineInputBorder(),
            hintText: 'Enter a description...',
          ),
          maxLines: 2,
        ),
        _buildVisualSelector(context),
      ],
    );
  }
}
