import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/core/services/notification_service.dart';
import 'package:grocery_planner_app/core/services/user_settings_service.dart';
import 'package:grocery_planner_app/features/schedule/domain/repositories/schedule_repository.dart';
import 'package:grocery_planner_app/features/settings/domain/entities/user_settings.dart';
import 'package:grocery_planner_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:grocery_planner_app/features/settings/domain/usecases/get_user_settings_usecase.dart';
import 'package:grocery_planner_app/features/settings/domain/usecases/update_default_currency_usecase.dart';
import 'package:grocery_planner_app/features/settings/domain/usecases/update_user_settings_usecase.dart';
import 'package:grocery_planner_app/features/settings/presentation/blocs/settings_bloc.dart';
import 'package:grocery_planner_app/features/settings/presentation/blocs/settings_event.dart';
import 'package:grocery_planner_app/features/settings/presentation/blocs/settings_state.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_list.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_schedule.dart';
import 'package:mocktail/mocktail.dart';

class MockGetUserSettingsUsecase extends Mock
    implements GetUserSettingsUsecase {}

class MockUpdateUserSettingsUsecase extends Mock
    implements UpdateUserSettingsUsecase {}

class MockUpdateDefaultCurrencyUsecase extends Mock
    implements UpdateDefaultCurrencyUsecase {}

class MockSettingsRepository extends Mock implements SettingsRepository {}

class MockNotificationService extends Mock implements NotificationService {}

class MockScheduleRepository extends Mock implements ScheduleRepository {}

void main() {
  late MockGetUserSettingsUsecase mockGetSettings;
  late MockUpdateUserSettingsUsecase mockUpdateSettings;
  late MockUpdateDefaultCurrencyUsecase mockUpdateCurrency;
  late MockSettingsRepository mockSettingsRepo;
  late MockNotificationService mockNotificationService;
  late MockScheduleRepository mockScheduleRepo;
  late UserSettingsService settingsService;

  const defaultSettings = UserSettings(
    defaultCurrency: '\$',
    language: 'en',
    notificationsEnabled: true,
    themeMode: 'system',
  );

  setUp(() {
    mockGetSettings = MockGetUserSettingsUsecase();
    mockUpdateSettings = MockUpdateUserSettingsUsecase();
    mockUpdateCurrency = MockUpdateDefaultCurrencyUsecase();
    mockSettingsRepo = MockSettingsRepository();
    mockNotificationService = MockNotificationService();
    mockScheduleRepo = MockScheduleRepository();

    when(() => mockGetSettings())
        .thenAnswer((_) async => const Right(defaultSettings));
    settingsService = UserSettingsService(
      getUserSettingsUsecase: mockGetSettings,
      updateDefaultCurrencyUsecase: mockUpdateCurrency,
    );
  });

  SettingsBloc buildBloc() => SettingsBloc(
        getUserSettingsUsecase: mockGetSettings,
        updateUserSettingsUsecase: mockUpdateSettings,
        updateDefaultCurrencyUsecase: mockUpdateCurrency,
        settingsRepository: mockSettingsRepo,
        userSettingsService: settingsService,
        notificationService: mockNotificationService,
        scheduleRepository: mockScheduleRepo,
      );

  group('SettingsBloc', () {
    blocTest<SettingsBloc, SettingsState>(
      'UpdateThemeModeEvent persists and updates themeModeNotifier',
      seed: () => const SettingsLoadedState(settings: defaultSettings),
      build: () {
        when(() => mockSettingsRepo.updateThemeMode('dark'))
            .thenAnswer((_) async => const Right('dark'));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const UpdateThemeModeEvent(themeMode: 'dark')),
      expect: () => [
        SettingsUpdatedState(
          settings: defaultSettings.copyWith(themeMode: 'dark'),
        ),
      ],
      verify: (_) {
        expect(settingsService.themeModeNotifier.value, ThemeMode.dark);
      },
    );

    blocTest<SettingsBloc, SettingsState>(
      'UpdateDefaultCurrencyEvent persists BDT symbol and updates currencyNotifier',
      seed: () => const SettingsLoadedState(settings: defaultSettings),
      build: () {
        when(() => mockUpdateCurrency('৳'))
            .thenAnswer((_) async => const Right('৳'));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const UpdateDefaultCurrencyEvent(currency: '৳')),
      expect: () => [
        SettingsUpdatedState(
          settings: defaultSettings.copyWith(defaultCurrency: '৳'),
        ),
      ],
      verify: (_) {
        expect(settingsService.currencyNotifier.value, '৳');
      },
    );

    blocTest<SettingsBloc, SettingsState>(
      'UpdateNotificationsEnabledEvent(false) cancels all reminders',
      seed: () => const SettingsLoadedState(settings: defaultSettings),
      build: () {
        when(() => mockSettingsRepo.updateNotificationsEnabled(false))
            .thenAnswer((_) async => const Right(false));
        when(() => mockNotificationService.cancelAllReminders())
            .thenAnswer((_) async {});
        return buildBloc();
      },
      act: (bloc) =>
          bloc.add(const UpdateNotificationsEnabledEvent(enabled: false)),
      expect: () => [
        SettingsUpdatedState(
          settings: defaultSettings.copyWith(notificationsEnabled: false),
        ),
      ],
      verify: (_) {
        verify(() => mockNotificationService.cancelAllReminders()).called(1);
      },
    );

    blocTest<SettingsBloc, SettingsState>(
      'UpdateNotificationsEnabledEvent(true) reschedules upcoming trips',
      seed: () => SettingsLoadedState(
        settings: defaultSettings.copyWith(notificationsEnabled: false),
      ),
      build: () {
        final futureTrip = PurchaseSchedule(
          id: 42,
          listId: 7,
          marketDate: DateTime(2028, 3, 15, 10, 0),
          notifyAt: DateTime(2028, 3, 15, 9, 0),
          isCompleted: false,
          purchaseList: const PurchaseList(id: 7, name: 'Bazar'),
        );
        when(() => mockSettingsRepo.updateNotificationsEnabled(true))
            .thenAnswer((_) async => const Right(true));
        when(() => mockScheduleRepo.getUpcomingSchedules())
            .thenAnswer((_) async => Right([futureTrip]));
        when(
          () => mockNotificationService.scheduleShoppingReminder(
            id: 42,
            title: any(named: 'title'),
            body: any(named: 'body'),
            scheduledAt: any(named: 'scheduledAt'),
            payload: any(named: 'payload'),
          ),
        ).thenAnswer((_) async {});
        return buildBloc();
      },
      act: (bloc) =>
          bloc.add(const UpdateNotificationsEnabledEvent(enabled: true)),
      verify: (_) {
        verify(
          () => mockNotificationService.scheduleShoppingReminder(
            id: 42,
            title: 'Shopping Reminder: Bazar',
            body: any(named: 'body'),
            scheduledAt: any(named: 'scheduledAt'),
            payload: '/schedule-list/42',
          ),
        ).called(1);
      },
    );
  });
}
