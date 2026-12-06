import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/config/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Utility class for showing consistent Material 3 toast messages throughout the app.
class AppToast {
  /// Shows a success message on M3 inverseSurface with a semantic emerald accent icon.
  static void showSuccess(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 3),
    bool showAction = true,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final semantic = context.semanticColors;
    showCustom(
      context,
      message,
      icon: Icons.check_circle_rounded,
      iconColor: semantic.snackBarSuccessAccent,
      actionTextColor: semantic.snackBarSuccessAccent,
      duration: duration,
      showAction: showAction,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  /// Shows an error message on M3 inverseSurface with a semantic error accent icon.
  static void showError(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 4),
    bool showAction = true,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final semantic = context.semanticColors;
    showCustom(
      context,
      message,
      icon: Icons.error_rounded,
      iconColor: semantic.snackBarErrorAccent,
      actionTextColor: semantic.snackBarErrorAccent,
      duration: duration,
      showAction: showAction,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  /// Shows an info message on M3 inverseSurface with a semantic info accent icon.
  static void showInfo(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 3),
    bool showAction = true,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final semantic = context.semanticColors;
    showCustom(
      context,
      message,
      icon: Icons.info_rounded,
      iconColor: semantic.snackBarInfoAccent,
      actionTextColor: semantic.snackBarInfoAccent,
      duration: duration,
      showAction: showAction,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  /// Shows a warning message on M3 inverseSurface with a semantic warning accent icon.
  static void showWarning(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 3),
    bool showAction = true,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final semantic = context.semanticColors;
    showCustom(
      context,
      message,
      icon: Icons.warning_rounded,
      iconColor: semantic.snackBarWarningAccent,
      actionTextColor: semantic.snackBarWarningAccent,
      duration: duration,
      showAction: showAction,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  /// Shows a custom snackbar with specified theme-aware colors, icon, and optional action.
  static void showCustom(
    BuildContext context,
    String message, {
    Color? backgroundColor,
    Color? textColor,
    Color? iconColor,
    Color? actionTextColor,
    IconData? icon,
    Duration duration = const Duration(seconds: 3),
    bool showAction = true,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    if (!context.mounted) return;

    final colorScheme = Theme.of(context).colorScheme;
    final resolvedBackground = backgroundColor ?? colorScheme.inverseSurface;
    final resolvedText = textColor ?? colorScheme.onInverseSurface;
    final resolvedIconColor = iconColor ?? resolvedText;
    final resolvedActionColor =
        actionTextColor ?? textColor ?? colorScheme.inversePrimary;

    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final SnackBarAction? action;
    if (actionLabel != null && onAction != null) {
      action = SnackBarAction(
        label: actionLabel,
        textColor: resolvedActionColor,
        onPressed: onAction,
      );
    } else if (showAction) {
      action = SnackBarAction(
        label: 'Dismiss',
        textColor: resolvedActionColor,
        onPressed: () {
          // Use the cached ScaffoldMessenger to avoid context lookup
          scaffoldMessenger.hideCurrentSnackBar();
        },
      );
    } else {
      action = null;
    }

    scaffoldMessenger.clearSnackBars();
    scaffoldMessenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: resolvedIconColor, size: 20),
              AppGap.wMd,
            ],
            Expanded(
              child: Text(message, style: TextStyle(color: resolvedText)),
            ),
          ],
        ),
        backgroundColor: resolvedBackground,
        duration: duration,
        persist: false,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        action: action,
      ),
    );
  }
}
