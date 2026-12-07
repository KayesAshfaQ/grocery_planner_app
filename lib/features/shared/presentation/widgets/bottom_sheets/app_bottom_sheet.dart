import 'package:material_ui/material_ui.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/config/theme/app_spacing.dart';

/// Unified bottom sheet with consistent styling and layout
///
/// This widget provides a standardized bottom sheet design for the app,
/// handling padding, title styling, and basic layout structure.
/// Supports both regular content and form layouts with built-in validation.
class AppBottomSheet extends StatefulWidget {
  /// Title of the bottom sheet
  final String title;

  /// Optional leading widget shown beside the title (e.g., category avatar)
  final Widget? titleLeading;

  /// Optional muted subtitle shown beneath the title
  final String? subtitle;

  /// Optional trailing action widget shown at the right edge of the header
  final Widget? headerTrailing;

  /// Main content area of the bottom sheet
  /// If [formFields] is provided, this will be ignored
  final Widget? content;

  /// Form fields to be displayed in the bottom sheet
  /// If provided, will automatically wrap in Form widget
  final List<Widget>? formFields;

  /// Global key for the form (required if using formFields)
  final GlobalKey<FormState>? formKey;

  /// Optional footer actions (typically buttons)
  /// If null, no footer will be displayed
  final Widget? actions;

  /// Callback when form is submitted (only for form mode)
  final VoidCallback? onSubmit;

  /// Text to display on the submit button (form mode only)
  final String submitButtonText;

  /// Text to display on the cancel button (form mode only)
  final String cancelButtonText;

  /// Whether the form is currently in a loading state (form mode only)
  final bool isLoading;

  /// Controls if bottom sheet should size to fit content
  final bool isScrollControlled;

  /// Callback when user attempts to dismiss the sheet
  final VoidCallback? onDismiss;

  const AppBottomSheet({
    Key? key,
    required this.title,
    this.titleLeading,
    this.subtitle,
    this.headerTrailing,
    this.content,
    this.actions,
    this.isScrollControlled = true,
    this.onDismiss,
  }) : formFields = null,
       formKey = null,
       onSubmit = null,
       submitButtonText = 'SAVE',
       cancelButtonText = 'CANCEL',
       isLoading = false,
       super(key: key);

  /// Constructor for form mode
  const AppBottomSheet.form({
    Key? key,
    required this.title,
    this.titleLeading,
    this.subtitle,
    this.headerTrailing,
    required this.formFields,
    required this.formKey,
    required this.onSubmit,
    this.submitButtonText = 'SAVE',
    this.cancelButtonText = 'CANCEL',
    this.isLoading = false,
    this.isScrollControlled = true,
    this.onDismiss,
  }) : content = null,
       actions = null,
       super(key: key);

  @override
  State<AppBottomSheet> createState() => _AppBottomSheetState();

  /// Static method to show the bottom sheet with proper configuration
  static Future<T?> show<T>({
    required BuildContext context,
    required Widget child,
    bool isScrollControlled = true,
    bool isDismissible = true,
    bool enableDrag = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      useSafeArea: true,
      showDragHandle: enableDrag,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => child,
    );
  }
}

class _AppBottomSheetState extends State<AppBottomSheet> {
  void _handleCancel() {
    if (widget.onDismiss != null) {
      widget.onDismiss!();
    }
    Navigator.of(context).pop();
  }

  void _handleSubmit() {
    if (widget.formKey?.currentState?.validate() == true) {
      widget.onSubmit?.call();
    }
  }

  Widget _buildContent() {
    // Form mode
    if (widget.formFields != null) {
      return Form(
        key: widget.formKey!,
        child: SingleChildScrollView(
          padding: AppEdgeInsets.sheetScrollTop,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ...widget.formFields!.map((field) {
                return Padding(
                  padding: const EdgeInsets.only(
                    bottom: AppSpacing.formFieldGap,
                  ),
                  child: field,
                );
              }),
            ],
          ),
        ),
      );
    }

    // Regular content mode
    return widget.content ?? const SizedBox.shrink();
  }

  Widget? _buildActions() {
    // Form mode - build default form actions
    if (widget.formFields != null) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: widget.isLoading ? null : _handleCancel,
            child: Text(widget.cancelButtonText),
          ),
          AppGap.wLg,
          ElevatedButton(
            onPressed: widget.isLoading ? null : _handleSubmit,
            child: widget.isLoading
                ? const SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(widget.submitButtonText),
          ),
        ],
      );
    }

    // Regular mode - use provided actions
    return widget.actions;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: PopScope(
        canPop: true,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop && widget.onDismiss != null) {
            widget.onDismiss!();
          }
        },
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height,
          ),
          padding: EdgeInsets.only(
            top: 0,
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            // Add padding to avoid keyboard overlap
            bottom: widget.isScrollControlled
                ? MediaQuery.of(context).viewInsets.bottom + AppSpacing.sm
                : AppSpacing.sm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              if (widget.titleLeading != null ||
                  widget.subtitle != null ||
                  widget.headerTrailing != null)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (widget.titleLeading != null) ...[
                      widget.titleLeading!,
                      AppGap.wMd,
                    ],
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: Theme.of(context).textTheme.titleLarge,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (widget.subtitle != null) ...[
                            AppGap.hXxs,
                            Text(
                              widget.subtitle!,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: context.semanticColors.subtleText,
                                  ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (widget.headerTrailing != null) ...[
                      AppGap.wSm,
                      widget.headerTrailing!,
                    ],
                  ],
                )
              else
                Text(
                  widget.title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              widget.formFields != null ? AppGap.hSm : AppGap.hLg,
              // Content - Make it flexible and scrollable
              Flexible(
                child: ClipRect(
                  child: Material(
                    type: MaterialType.transparency,
                    child: _buildContent(),
                  ),
                ),
              ),
              // Actions footer
              if (_buildActions() != null) ...[AppGap.hMd, _buildActions()!],
            ],
          ),
        ),
      ),
    );
  }
}
