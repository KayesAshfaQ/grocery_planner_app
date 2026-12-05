import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'package:grocery_planner_app/config/routes/app_router.dart';
import 'package:grocery_planner_app/config/theme/app_theme.dart';
import 'package:grocery_planner_app/core/db/app_database.dart';
import 'package:grocery_planner_app/core/db/migrations/migration_1_to_2.dart';
import 'package:grocery_planner_app/core/db/migrations/migration_2_to_3.dart';
import 'package:grocery_planner_app/core/db/migrations/migration_3_to_4.dart';
import 'package:grocery_planner_app/core/di/service_locator.dart';

import 'package:grocery_planner_app/core/services/app_service.dart';
import 'package:grocery_planner_app/core/services/user_settings_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Initialize database
  final database = await $FloorAppDatabase
      .databaseBuilder('grocery_app.db')
      .addMigrations([migration1to2, migration2to3, migration3to4])
      .build();

  // Initialize service locator
  await initServiceLocator(database);

  // Initialize user settings service
  await initAppServices();

  runApp(const GroceryPlannerApp());
}

class GroceryPlannerApp extends StatelessWidget {
  const GroceryPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: UserSettingsService.instance.themeModeNotifier,
      builder: (context, themeMode, _) {
        return MaterialApp.router(
          title: 'Grocery Planner',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeMode,
          routerConfig: AppRouter.router,
          builder: (context, child) {
            // Temporary Flutter 3.50 bridge for unmigrated third-party UI
            // packages (table_calendar, flutter_iconpicker) that still look up
            // legacy Theme and MaterialLocalizations from
            // package:flutter/material.dart.
            // ignore: deprecated_member_use
            return MaterialUiCompatibilityBridge(
              child: child ?? const SizedBox.shrink(),
            );
          },
        );
      },
    );
  }
}
