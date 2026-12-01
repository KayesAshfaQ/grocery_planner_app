import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grocery_planner_app/core/extensions/datetime_extension.dart';
import 'package:grocery_planner_app/core/services/notification_service.dart';
import 'package:grocery_planner_app/core/services/user_settings_service.dart';
import 'package:grocery_planner_app/features/schedule/domain/repositories/schedule_repository.dart';
import 'package:grocery_planner_app/features/settings/domain/entities/user_settings.dart';
import 'package:grocery_planner_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:grocery_planner_app/features/settings/domain/usecases/get_user_settings_usecase.dart';
import 'package:grocery_planner_app/features/settings/domain/usecases/update_default_currency_usecase.dart';
import 'package:grocery_planner_app/features/settings/domain/usecases/update_user_settings_usecase.dart';
import 'package:grocery_planner_app/features/settings/presentation/blocs/settings_event.dart';
import 'package:grocery_planner_app/features/settings/presentation/blocs/settings_state.dart';

/// BLoC for managing user settings, theme reactivity, currency, and reminders.
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final GetUserSettingsUsecase getUserSettingsUsecase;
  final UpdateUserSettingsUsecase updateUserSettingsUsecase;
  final UpdateDefaultCurrencyUsecase updateDefaultCurrencyUsecase;
  final SettingsRepository? settingsRepository;
  final UserSettingsService? userSettingsService;
  final NotificationService? notificationService;
  final ScheduleRepository? scheduleRepository;

  SettingsBloc({
    required this.getUserSettingsUsecase,
    required this.updateUserSettingsUsecase,
    required this.updateDefaultCurrencyUsecase,
    this.settingsRepository,
    this.userSettingsService,
    this.notificationService,
    this.scheduleRepository,
  }) : super(SettingsInitialState()) {
    on<LoadUserSettingsEvent>(_onLoadUserSettings);
    on<UpdateUserSettingsEvent>(_onUpdateUserSettings);
    on<UpdateDefaultCurrencyEvent>(_onUpdateDefaultCurrency);
    on<UpdateThemeModeEvent>(_onUpdateThemeMode);
    on<UpdateNotificationsEnabledEvent>(_onUpdateNotificationsEnabled);
  }

  UserSettings? _currentCachedSettings() {
    final current = state;
    if (current is SettingsLoadedState) return current.settings;
    if (current is SettingsUpdatedState) return current.settings;
    return null;
  }

  Future<UserSettings?> _resolveCurrentSettings(
    Emitter<SettingsState> emit,
  ) async {
    final cached = _currentCachedSettings();
    if (cached != null) return cached;

    final result = await getUserSettingsUsecase();
    if (result.isLeft()) {
      final failure = result.fold((l) => l, (_) => null);
      emit(SettingsErrorState(message: failure?.message ?? 'Failed to load'));
      return null;
    }
    return result.getOrElse(() => UserSettings.defaults());
  }

  Future<void> _onLoadUserSettings(
    LoadUserSettingsEvent event,
    Emitter<SettingsState> emit,
  ) async {
    emit(SettingsLoadingState());

    final result = await getUserSettingsUsecase();
    if (result.isLeft()) {
      final failure = result.fold((l) => l, (_) => null);
      emit(SettingsErrorState(message: failure?.message ?? 'Failed to load'));
      return;
    }

    final settings = result.getOrElse(() => UserSettings.defaults());
    userSettingsService?.syncFromSettings(settings);
    emit(SettingsLoadedState(settings: settings));
  }

  Future<void> _onUpdateUserSettings(
    UpdateUserSettingsEvent event,
    Emitter<SettingsState> emit,
  ) async {
    emit(SettingsLoadingState());

    final result = await updateUserSettingsUsecase(event.settings);
    if (result.isLeft()) {
      final failure = result.fold((l) => l, (_) => null);
      emit(SettingsErrorState(message: failure?.message ?? 'Failed to update'));
      return;
    }

    final updated = result.getOrElse(() => event.settings);
    userSettingsService?.syncFromSettings(updated);
    emit(SettingsUpdatedState(settings: updated));
  }

  Future<void> _onUpdateDefaultCurrency(
    UpdateDefaultCurrencyEvent event,
    Emitter<SettingsState> emit,
  ) async {
    final currentSettings = await _resolveCurrentSettings(emit);
    if (currentSettings == null) return;

    final result = await updateDefaultCurrencyUsecase(event.currency);
    if (result.isLeft()) {
      final failure = result.fold((l) => l, (_) => null);
      emit(SettingsErrorState(message: failure?.message ?? 'Failed to update'));
      return;
    }

    final currency = result.getOrElse(() => event.currency);
    final updatedSettings = currentSettings.copyWith(defaultCurrency: currency);
    userSettingsService?.syncFromSettings(updatedSettings);
    emit(SettingsUpdatedState(settings: updatedSettings));
  }

  Future<void> _onUpdateThemeMode(
    UpdateThemeModeEvent event,
    Emitter<SettingsState> emit,
  ) async {
    final currentSettings = await _resolveCurrentSettings(emit);
    if (currentSettings == null) return;

    final updatedSettings = currentSettings.copyWith(
      themeMode: event.themeMode,
    );

    final repo = settingsRepository;
    if (repo != null) {
      final result = await repo.updateThemeMode(event.themeMode);
      if (result.isLeft()) {
        final failure = result.fold((l) => l, (_) => null);
        emit(
          SettingsErrorState(message: failure?.message ?? 'Failed to update'),
        );
        return;
      }
    } else {
      final result = await updateUserSettingsUsecase(updatedSettings);
      if (result.isLeft()) {
        final failure = result.fold((l) => l, (_) => null);
        emit(
          SettingsErrorState(message: failure?.message ?? 'Failed to update'),
        );
        return;
      }
    }

    userSettingsService?.syncFromSettings(updatedSettings);
    emit(SettingsUpdatedState(settings: updatedSettings));
  }

  Future<void> _onUpdateNotificationsEnabled(
    UpdateNotificationsEnabledEvent event,
    Emitter<SettingsState> emit,
  ) async {
    final currentSettings = await _resolveCurrentSettings(emit);
    if (currentSettings == null) return;

    final updatedSettings = currentSettings.copyWith(
      notificationsEnabled: event.enabled,
    );

    final repo = settingsRepository;
    if (repo != null) {
      final result = await repo.updateNotificationsEnabled(event.enabled);
      if (result.isLeft()) {
        final failure = result.fold((l) => l, (_) => null);
        emit(
          SettingsErrorState(message: failure?.message ?? 'Failed to update'),
        );
        return;
      }
    } else {
      final result = await updateUserSettingsUsecase(updatedSettings);
      if (result.isLeft()) {
        final failure = result.fold((l) => l, (_) => null);
        emit(
          SettingsErrorState(message: failure?.message ?? 'Failed to update'),
        );
        return;
      }
    }

    userSettingsService?.syncFromSettings(updatedSettings);

    final notifier = notificationService;
    if (notifier != null) {
      if (!event.enabled) {
        await notifier.cancelAllReminders();
      } else if (scheduleRepository != null) {
        final upcomingResult = await scheduleRepository!.getUpcomingSchedules();
        final schedules = upcomingResult.getOrElse(() => const []);
        final now = DateTime.now();
        for (final schedule in schedules) {
          final id = schedule.id;
          final notifyAt = schedule.notifyAt;
          if (id != null &&
              !schedule.isCompleted &&
              notifyAt != null &&
              notifyAt.isAfter(now)) {
            final listName = schedule.purchaseList?.name?.trim();
            final title = (listName != null && listName.isNotEmpty)
                ? 'Shopping Reminder: $listName'
                : 'Grocery Shopping Reminder';
            final address = schedule.storeAddress?.trim();
            final suffix = (address != null && address.isNotEmpty)
                ? ' at $address'
                : '';
            await notifier.scheduleShoppingReminder(
              id: id,
              title: title,
              body:
                  'Scheduled for ${schedule.marketDate.displayDateTime}$suffix',
              scheduledAt: notifyAt,
              payload: '/schedule-list/$id',
            );
          }
        }
      }
    }

    emit(SettingsUpdatedState(settings: updatedSettings));
  }
}
