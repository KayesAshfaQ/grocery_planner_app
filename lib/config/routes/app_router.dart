import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:grocery_planner_app/features/catalog/presentation/pages/catalog_page.dart';
import 'package:grocery_planner_app/features/category/presentation/pages/category_page.dart';
import 'package:grocery_planner_app/features/dashboard/presentation/pages/dashboard.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/pages/purchase_list_editor_page.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/pages/purchase_list_page.dart';
import 'package:grocery_planner_app/features/reports/presentation/pages/reports_page.dart';
import 'package:grocery_planner_app/features/schedule/presentation/pages/schedule_detail_page.dart';
import 'package:grocery_planner_app/features/schedule/presentation/pages/schedule_page.dart';
import 'package:grocery_planner_app/features/settings/presentation/pages/settings_page.dart';

// Create keys for `root` & `section` navigator avoiding unnecessary rebuilds
final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _sectionNavigatorKey = GlobalKey<NavigatorState>();

/// Application router configuration using go_router
///
/// This class defines all the routes available in the application
/// and provides navigation-related utilities.
class AppRouter {
  /// Creates the router configuration
  static GoRouter get router => _router;

  /// Private router instance
  static final _router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: PurchaseListPage.routePath,
    debugLogDiagnostics: true,
    routes: [
      // Main stateful shell route for the bottom navigation
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          // Return the widget that implements the custom shell (e.g a BottomNavigationBar).
          // The [StatefulNavigationShell] is passed to be able to navigate to other branches in a stateful way.
          return Dashboard(navigationShell: navigationShell);
        },
        branches: [
          // Purchase List Branch
          StatefulShellBranch(
            navigatorKey: _sectionNavigatorKey,
            routes: [
              // Main route for the Purchase List
              GoRoute(
                path: PurchaseListPage.routePath,
                builder: (context, state) => const PurchaseListShell(),
                routes: [
                  // Route for Purchase List Editor
                  GoRoute(
                    path: '${PurchaseListEditorPage.routePath}/:purchaseListId',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) {
                      // Parse the ID as int for efficiency and type safety
                      final purchaseListId = int.tryParse(
                          state.pathParameters['purchaseListId'] ?? '');
                      if (purchaseListId == null) {
                        throw Exception(
                            'Invalid Purchase List ID: $purchaseListId');
                      }

                      // log the purchaseListId for debugging
                      log('Purchase List ID: $purchaseListId');

                      return PurchaseListEditorPage.create(id: purchaseListId);
                    },
                  ),
                ],
              ),
            ],
          ),

          // Catalog Branch
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: CatalogPage.routePath,
                builder: (context, state) {
                  return CatalogPage.create();
                },
              ),
            ],
          ),

          // Category Branch
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: CategoryPage.routePath,
                builder: (context, state) {
                  return CategoryPage.create();
                },
              ),
            ],
          ),

          // Schedule Branch
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: SchedulePage.routePath,
                pageBuilder: (context, state) => NoTransitionPage(
                  child: SchedulePage.create(),
                ),
                routes: [
                  GoRoute(
                    path: ScheduleDetailPage.routePath,
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) {
                      final scheduleId =
                          int.tryParse(state.pathParameters['id'] ?? '');
                      if (scheduleId == null) {
                        return const Scaffold(
                          body: Center(
                            child: Text('Invalid Schedule ID'),
                          ),
                        );
                      }
                      return ScheduleDetailPage.create(id: scheduleId);
                    },
                  ),
                ],
              ),
            ],
          ),

          // Reports & Analytics Branch
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: ReportsPage.routePath,
                pageBuilder: (context, state) => NoTransitionPage(
                  child: ReportsPage.create(),
                ),
              ),
            ],
          ),
        ],
      ),

      // Top-level Settings route (opened via AppBar settings icon)
      GoRoute(
        path: SettingsPage.routePath,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SettingsPage(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Error: ${state.error}'),
      ),
    ),
  );
}

/// A simple wrapper for the PurchaseListPage with BlocProvider
class PurchaseListShell extends StatelessWidget {
  const PurchaseListShell({super.key});

  @override
  Widget build(BuildContext context) {
    return PurchaseListPage.create();
  }
}
