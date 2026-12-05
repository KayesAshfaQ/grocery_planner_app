import 'package:material_ui/material_ui.dart';

/// Reusable delete confirmation dialog for any entity
class DeleteConfirmationDialog {
  static Future<bool?> show(
    BuildContext context, {
    required String title,
    required String content,
    String cancelText = 'Cancel',
    String deleteText = 'Delete',
    Color? deleteColor,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        final resolvedDeleteColor =
            deleteColor ?? Theme.of(dialogContext).colorScheme.error;
        return AlertDialog(
          title: Text(title),
          content: Text(content),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(cancelText),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(foregroundColor: resolvedDeleteColor),
              child: Text(deleteText),
            ),
          ],
        );
      },
    );
  }
}
