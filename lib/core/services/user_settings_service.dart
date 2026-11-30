import 'package:flutter/material.dart';
import 'package:grocery_planner_app/features/settings/domain/entities/user_settings.dart';
import 'package:grocery_planner_app/features/settings/domain/usecases/get_user_settings_usecase.dart';
import 'package:grocery_planner_app/features/settings/domain/usecases/update_default_currency_usecase.dart';

import '../di/service_locator.dart';

/// Simple service to provide reactive & synchronous access to user settings
/// across the app.
class UserSettingsService {
  final GetUserSettingsUsecase _getUserSettingsUsecase;
  final UpdateDefaultCurrencyUsecase _updateDefaultCurrencyUsecase;

  UserSettings? _userSettings;

  /// Reactive notifier driving `MaterialApp.router(themeMode: ...)`.
  final ValueNotifier<ThemeMode> themeModeNotifier =
      ValueNotifier<ThemeMode>(ThemeMode.system);

  /// Reactive notifier for currency symbol changes across active screens.
  final ValueNotifier<String> currencyNotifier = ValueNotifier<String>('\$');

  static UserSettingsService get instance => sl<UserSettingsService>();

  UserSettingsService({
    required GetUserSettingsUsecase getUserSettingsUsecase,
    required UpdateDefaultCurrencyUsecase updateDefaultCurrencyUsecase,
  })  : _getUserSettingsUsecase = getUserSettingsUsecase,
        _updateDefaultCurrencyUsecase = updateDefaultCurrencyUsecase;

  /// Parses persisted theme string ('light', 'dark', 'system') to [ThemeMode].
  static ThemeMode parseThemeMode(String? value) {
    switch (value?.trim().toLowerCase()) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  /// Synchronizes cached settings and reactive notifiers from [settings].
  void syncFromSettings(UserSettings settings) {
    _userSettings = settings;
    themeModeNotifier.value = parseThemeMode(settings.themeMode);
    currencyNotifier.value = settings.defaultCurrency;
  }

  /// Get current default currency synchronously (uses cache or defaults)
  String get defaultCurrency {
    return _userSettings?.defaultCurrency ?? '\$';
  }

  /// Get current theme mode synchronously (uses cache or defaults)
  String get themeMode {
    return _userSettings?.themeMode ?? 'system';
  }

  /// Get current notifications enabled synchronously (uses cache or defaults)
  bool get notificationsEnabled {
    return _userSettings?.notificationsEnabled ?? true;
  }

  /// Initialize the service by loading settings
  Future<void> initialize() async {
    final result = await _getUserSettingsUsecase();
    result.fold(
      (exception) {
        syncFromSettings(UserSettings.defaults());
      },
      (settings) {
        syncFromSettings(settings);
      },
    );
  }

  /// Update default currency
  Future<bool> updateDefaultCurrency(String currency) async {
    final result = await _updateDefaultCurrencyUsecase(currency);
    return result.fold(
      (exception) => false,
      (updatedCurrency) {
        final current = _userSettings ?? UserSettings.defaults();
        syncFromSettings(current.copyWith(defaultCurrency: updatedCurrency));
        return true;
      },
    );
  }

  /// Get full settings asynchronously
  Future<UserSettings> getSettings() async {
    final result = await _getUserSettingsUsecase();
    return result.fold(
      (exception) => UserSettings.defaults(),
      (settings) {
        syncFromSettings(settings);
        return settings;
      },
    );
  }
}
