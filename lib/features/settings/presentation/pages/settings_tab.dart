import 'package:material_ui/material_ui.dart';
import 'package:grocery_planner_app/config/theme/app_spacing.dart';
import 'package:grocery_planner_app/features/settings/presentation/widgets/settings_bottom_sheet.dart';

class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key});

  /// Route path for this page
  static const String routePath = '/settings';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings'), elevation: 0),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.settings,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
            AppGap.hXl,
            Text(
              'App Settings',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            AppGap.hLg,
            Text(
              'Configure your preferences and app settings',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            AppGap.hXxl,
            ElevatedButton.icon(
              onPressed: () => SettingsBottomSheet.show(context),
              icon: const Icon(Icons.tune),
              label: const Text('Open Settings'),
            ),
          ],
        ),
      ),
    );
  }
}
