import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:grocery_planner_app/features/settings/presentation/pages/settings_page.dart';

/// Shared AppBar icon button that pushes the [SettingsPage] on the root navigator.
class SettingsActionButton extends StatelessWidget {
  const SettingsActionButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.settings_outlined),
      tooltip: 'Settings',
      onPressed: () => context.push(SettingsPage.routePath),
    );
  }
}
