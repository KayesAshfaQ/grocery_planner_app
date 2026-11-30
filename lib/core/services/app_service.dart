import 'package:grocery_planner_app/core/di/service_locator.dart';
import 'package:grocery_planner_app/core/services/catalog_seed_service.dart';
import 'package:grocery_planner_app/core/services/notification_service.dart';
import 'package:grocery_planner_app/core/services/user_settings_service.dart';

Future<void> initAppServices() async {
  await UserSettingsService.instance.initialize();
  await sl<NotificationService>().initialize();
  await sl<CatalogSeedService>().seedIfNeeded();
}
