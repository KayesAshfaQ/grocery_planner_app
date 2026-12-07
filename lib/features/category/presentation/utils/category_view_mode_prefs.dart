import 'package:grocery_planner_app/core/di/service_locator.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Display layout options for the Categories view.
enum CategoryViewMode { grid, list }

/// Persists the user's preferred [CategoryViewMode] in [SharedPreferences].
class CategoryViewModePrefs {
  CategoryViewModePrefs._();

  static const String _key = 'category_view_mode';

  /// Loads the persisted [CategoryViewMode], defaulting to [CategoryViewMode.grid].
  static CategoryViewMode load() {
    if (!sl.isRegistered<SharedPreferences>()) {
      return CategoryViewMode.grid;
    }
    final raw = sl<SharedPreferences>().getString(_key);
    return raw == 'list' ? CategoryViewMode.list : CategoryViewMode.grid;
  }

  /// Saves [mode] to [SharedPreferences] when registered.
  static Future<void> save(CategoryViewMode mode) async {
    if (!sl.isRegistered<SharedPreferences>()) return;
    await sl<SharedPreferences>().setString(
      _key,
      mode == CategoryViewMode.list ? 'list' : 'grid',
    );
  }
}
