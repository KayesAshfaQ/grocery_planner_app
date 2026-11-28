import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/core/error/exceptions.dart';
import 'package:grocery_planner_app/core/event/app_event_bus.dart';
import 'package:grocery_planner_app/core/services/calendar_export_service.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/get_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/schedule/domain/usecases/get_schedules_usecase.dart';
import 'package:grocery_planner_app/features/schedule/domain/usecases/manage_schedule_usecase.dart';
import 'package:grocery_planner_app/features/schedule/presentation/blocs/schedule_bloc.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_list.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_schedule.dart';
import 'package:mocktail/mocktail.dart';

class MockGetSchedulesUsecase extends Mock implements GetSchedulesUsecase {}

class MockManageScheduleUsecase extends Mock implements ManageScheduleUsecase {}

class MockGetPurchaseListUsecase extends Mock
    implements GetPurchaseListUsecase {}

class MockCalendarExportService extends Mock implements CalendarExportService {}

class MockAppEventBus extends Mock implements AppEventBus {}

class FakePurchaseSchedule extends Fake implements PurchaseSchedule {}

class FakeAppEvent extends Fake implements AppEvent {}

void main() {
  late MockGetSchedulesUsecase mockGetSchedulesUsecase;
  late MockManageScheduleUsecase mockManageScheduleUsecase;
  late MockGetPurchaseListUsecase mockGetPurchaseListUsecase;
  late MockCalendarExportService mockCalendarExportService;
  late MockAppEventBus mockEventBus;
  late StreamController<AppEvent> eventStreamController;

  final list1 = PurchaseList(id: 10, name: 'Weekly Groceries');
  final list2 = PurchaseList(id: 20, name: 'Party Supplies');

  final schedule1 = PurchaseSchedule(
    id: 1,
    listId: 10,
    marketDate: DateTime(2027, 6, 1, 10, 0),
    notifyAt: DateTime(2027, 6, 1, 9, 0),
    storeAddress: 'Fresh Mart',
    note: 'Buy organic fruit',
    isCompleted: false,
    purchaseList: list1,
  );

  final schedule2 = PurchaseSchedule(
    id: 2,
    listId: 20,
    marketDate: DateTime(2027, 6, 3, 15, 0),
    isCompleted: false,
    purchaseList: list2,
  );

  ScheduleBloc buildBloc() {
    return ScheduleBloc(
      getSchedulesUsecase: mockGetSchedulesUsecase,
      manageScheduleUsecase: mockManageScheduleUsecase,
      getPurchaseListUsecase: mockGetPurchaseListUsecase,
      calendarExportService: mockCalendarExportService,
      eventBus: mockEventBus,
    );
  }

  setUpAll(() {
    registerFallbackValue(FakePurchaseSchedule());
    registerFallbackValue(FakeAppEvent());
  });

  setUp(() {
    mockGetSchedulesUsecase = MockGetSchedulesUsecase();
    mockManageScheduleUsecase = MockManageScheduleUsecase();
    mockGetPurchaseListUsecase = MockGetPurchaseListUsecase();
    mockCalendarExportService = MockCalendarExportService();
    mockEventBus = MockAppEventBus();
    eventStreamController = StreamController<AppEvent>.broadcast();

    when(() => mockEventBus.stream)
        .thenAnswer((_) => eventStreamController.stream);
    when(() => mockEventBus.fire(any())).thenReturn(null);
  });

  tearDown(() async {
    await eventStreamController.close();
  });

  group('ScheduleBloc', () {
    test('initial state is ScheduleInitialState', () {
      final bloc = buildBloc();
      expect(bloc.state, const ScheduleInitialState());
      bloc.close();
    });

    group('LoadSchedulesEvent', () {
      blocTest<ScheduleBloc, ScheduleState>(
        'emits [ScheduleLoadingState, ScheduleLoadedState] with schedules and availableLists',
        build: () {
          when(() => mockGetSchedulesUsecase())
              .thenAnswer((_) async => Right([schedule2, schedule1]));
          when(() => mockGetPurchaseListUsecase())
              .thenAnswer((_) async => Right([list1, list2]));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const LoadSchedulesEvent()),
        expect: () => [
          const ScheduleLoadingState(),
          ScheduleLoadedState(
            schedules: [schedule1, schedule2],
            availableLists: [list1, list2],
          ),
        ],
        verify: (_) {
          verify(() => mockGetSchedulesUsecase()).called(1);
          verify(() => mockGetPurchaseListUsecase()).called(1);
        },
      );

      blocTest<ScheduleBloc, ScheduleState>(
        'emits [ScheduleLoadingState, ScheduleErrorState] when getSchedulesUsecase fails',
        build: () {
          when(() => mockGetSchedulesUsecase()).thenAnswer(
            (_) async => const Left(AppException(message: 'Failed to load')),
          );
          when(() => mockGetPurchaseListUsecase())
              .thenAnswer((_) async => Right([list1]));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const LoadSchedulesEvent()),
        expect: () => const [
          ScheduleLoadingState(),
          ScheduleErrorState(message: 'Failed to load'),
        ],
      );

      blocTest<ScheduleBloc, ScheduleState>(
        'degrades gracefully with empty availableLists when getPurchaseListUsecase fails',
        build: () {
          when(() => mockGetSchedulesUsecase())
              .thenAnswer((_) async => Right([schedule1]));
          when(() => mockGetPurchaseListUsecase()).thenAnswer(
            (_) async => const Left(AppException(message: 'Lists unavailable')),
          );
          return buildBloc();
        },
        act: (bloc) => bloc.add(const LoadSchedulesEvent()),
        expect: () => [
          const ScheduleLoadingState(),
          ScheduleLoadedState(
            schedules: [schedule1],
            availableLists: const [],
          ),
        ],
      );
    });

    group('AddScheduleEvent', () {
      final newScheduleInput = PurchaseSchedule(
        listId: 20,
        marketDate: schedule2.marketDate,
      );

      blocTest<ScheduleBloc, ScheduleState>(
        'directly appends created schedule to loaded state without emitting ScheduleLoadingState',
        seed: () => ScheduleLoadedState(
          schedules: [schedule1],
          availableLists: [list1, list2],
        ),
        build: () {
          when(() => mockManageScheduleUsecase.add(newScheduleInput))
              .thenAnswer((_) async => Right(schedule2));
          return buildBloc();
        },
        act: (bloc) => bloc.add(AddScheduleEvent(schedule: newScheduleInput)),
        expect: () => [
          ScheduleLoadedState(
            schedules: [schedule1, schedule2],
            availableLists: [list1, list2],
            feedbackMessage: 'Shopping trip scheduled',
            isErrorFeedback: false,
          ),
        ],
        verify: (_) {
          verify(() => mockManageScheduleUsecase.add(newScheduleInput))
              .called(1);
          verify(() => mockEventBus.fire(any(that: isA<ScheduleChangedAppEvent>())))
              .called(1);
        },
      );

      blocTest<ScheduleBloc, ScheduleState>(
        'emits error feedback in loaded state when add fails',
        seed: () => ScheduleLoadedState(
          schedules: [schedule1],
          availableLists: [list1, list2],
        ),
        build: () {
          when(() => mockManageScheduleUsecase.add(newScheduleInput))
              .thenAnswer(
            (_) async => const Left(AppException(message: 'Insert failed')),
          );
          return buildBloc();
        },
        act: (bloc) => bloc.add(AddScheduleEvent(schedule: newScheduleInput)),
        expect: () => [
          ScheduleLoadedState(
            schedules: [schedule1],
            availableLists: [list1, list2],
            feedbackMessage: 'Insert failed',
            isErrorFeedback: true,
          ),
        ],
      );
    });

    group('UpdateScheduleEvent', () {
      final updatedSchedule1 = schedule1.copyWith(
        storeAddress: 'Organic Corner',
        note: 'Updated note',
      );

      blocTest<ScheduleBloc, ScheduleState>(
        'directly replaces updated schedule in loaded state without loading flicker',
        seed: () => ScheduleLoadedState(
          schedules: [schedule1, schedule2],
          availableLists: [list1, list2],
        ),
        build: () {
          when(() => mockManageScheduleUsecase.update(updatedSchedule1))
              .thenAnswer((_) async => Right(updatedSchedule1));
          return buildBloc();
        },
        act: (bloc) =>
            bloc.add(UpdateScheduleEvent(schedule: updatedSchedule1)),
        expect: () => [
          ScheduleLoadedState(
            schedules: [updatedSchedule1, schedule2],
            availableLists: [list1, list2],
            feedbackMessage: 'Schedule updated',
            isErrorFeedback: false,
          ),
        ],
        verify: (_) {
          verify(() => mockManageScheduleUsecase.update(updatedSchedule1))
              .called(1);
          verify(() => mockEventBus.fire(any(that: isA<ScheduleChangedAppEvent>())))
              .called(1);
        },
      );

      blocTest<ScheduleBloc, ScheduleState>(
        'emits error feedback when update fails',
        seed: () => ScheduleLoadedState(
          schedules: [schedule1],
          availableLists: [list1],
        ),
        build: () {
          when(() => mockManageScheduleUsecase.update(updatedSchedule1))
              .thenAnswer(
            (_) async => const Left(AppException(message: 'Update error')),
          );
          return buildBloc();
        },
        act: (bloc) =>
            bloc.add(UpdateScheduleEvent(schedule: updatedSchedule1)),
        expect: () => [
          ScheduleLoadedState(
            schedules: [schedule1],
            availableLists: [list1],
            feedbackMessage: 'Update error',
            isErrorFeedback: true,
          ),
        ],
      );
    });

    group('ToggleScheduleCompletionEvent', () {
      final completedSchedule1 = schedule1.copyWith(isCompleted: true);

      blocTest<ScheduleBloc, ScheduleState>(
        'directly updates isCompleted and re-sorts completed schedules after upcoming ones',
        seed: () => ScheduleLoadedState(
          schedules: [schedule1, schedule2],
          availableLists: [list1, list2],
        ),
        build: () {
          when(() => mockManageScheduleUsecase.toggleCompleted(schedule1))
              .thenAnswer((_) async => Right(completedSchedule1));
          return buildBloc();
        },
        act: (bloc) =>
            bloc.add(ToggleScheduleCompletionEvent(schedule: schedule1)),
        expect: () => [
          ScheduleLoadedState(
            schedules: [schedule2, completedSchedule1],
            availableLists: [list1, list2],
            feedbackMessage: 'Trip marked as completed',
            isErrorFeedback: false,
          ),
        ],
        verify: (_) {
          verify(() => mockManageScheduleUsecase.toggleCompleted(schedule1))
              .called(1);
        },
      );

      blocTest<ScheduleBloc, ScheduleState>(
        'emits error feedback when toggleCompleted fails',
        seed: () => ScheduleLoadedState(
          schedules: [schedule1],
          availableLists: [list1],
        ),
        build: () {
          when(() => mockManageScheduleUsecase.toggleCompleted(schedule1))
              .thenAnswer(
            (_) async => const Left(AppException(message: 'Toggle failed')),
          );
          return buildBloc();
        },
        act: (bloc) =>
            bloc.add(ToggleScheduleCompletionEvent(schedule: schedule1)),
        expect: () => [
          ScheduleLoadedState(
            schedules: [schedule1],
            availableLists: [list1],
            feedbackMessage: 'Toggle failed',
            isErrorFeedback: true,
          ),
        ],
      );
    });

    group('DeleteScheduleEvent', () {
      blocTest<ScheduleBloc, ScheduleState>(
        'directly removes schedule from loaded state without loading flicker',
        seed: () => ScheduleLoadedState(
          schedules: [schedule1, schedule2],
          availableLists: [list1, list2],
        ),
        build: () {
          when(() => mockManageScheduleUsecase.delete(1))
              .thenAnswer((_) async => const Right(null));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const DeleteScheduleEvent(id: 1)),
        expect: () => [
          ScheduleLoadedState(
            schedules: [schedule2],
            availableLists: [list1, list2],
            feedbackMessage: 'Schedule deleted',
            isErrorFeedback: false,
          ),
        ],
        verify: (_) {
          verify(() => mockManageScheduleUsecase.delete(1)).called(1);
          verify(() => mockEventBus.fire(any(that: isA<ScheduleChangedAppEvent>())))
              .called(1);
        },
      );

      blocTest<ScheduleBloc, ScheduleState>(
        'emits error feedback when delete fails',
        seed: () => ScheduleLoadedState(
          schedules: [schedule1],
          availableLists: [list1],
        ),
        build: () {
          when(() => mockManageScheduleUsecase.delete(1)).thenAnswer(
            (_) async => const Left(AppException(message: 'Delete error')),
          );
          return buildBloc();
        },
        act: (bloc) => bloc.add(const DeleteScheduleEvent(id: 1)),
        expect: () => [
          ScheduleLoadedState(
            schedules: [schedule1],
            availableLists: [list1],
            feedbackMessage: 'Delete error',
            isErrorFeedback: true,
          ),
        ],
      );
    });

    group('ExportScheduleToCalendarEvent', () {
      blocTest<ScheduleBloc, ScheduleState>(
        'calls calendarExportService.exportSchedule and emits success feedback on true',
        seed: () => ScheduleLoadedState(
          schedules: [schedule1],
          availableLists: [list1],
        ),
        build: () {
          when(() => mockCalendarExportService.exportSchedule(schedule1))
              .thenAnswer((_) async => true);
          return buildBloc();
        },
        act: (bloc) =>
            bloc.add(ExportScheduleToCalendarEvent(schedule: schedule1)),
        expect: () => [
          ScheduleLoadedState(
            schedules: [schedule1],
            availableLists: [list1],
            feedbackMessage: 'Opened device calendar',
            isErrorFeedback: false,
          ),
        ],
        verify: (_) {
          verify(() => mockCalendarExportService.exportSchedule(schedule1))
              .called(1);
        },
      );

      blocTest<ScheduleBloc, ScheduleState>(
        'calls calendarExportService.exportSchedule and emits error feedback on false',
        seed: () => ScheduleLoadedState(
          schedules: [schedule1],
          availableLists: [list1],
        ),
        build: () {
          when(() => mockCalendarExportService.exportSchedule(schedule1))
              .thenAnswer((_) async => false);
          return buildBloc();
        },
        act: (bloc) =>
            bloc.add(ExportScheduleToCalendarEvent(schedule: schedule1)),
        expect: () => [
          ScheduleLoadedState(
            schedules: [schedule1],
            availableLists: [list1],
            feedbackMessage: 'Could not open device calendar',
            isErrorFeedback: true,
          ),
        ],
        verify: (_) {
          verify(() => mockCalendarExportService.exportSchedule(schedule1))
              .called(1);
        },
      );
    });

    group('AppEventBus synchronization', () {
      blocTest<ScheduleBloc, ScheduleState>(
        'reloads schedules when another ScheduleBloc fires ScheduleChangedAppEvent',
        build: () {
          when(() => mockGetSchedulesUsecase())
              .thenAnswer((_) async => Right([schedule1]));
          when(() => mockGetPurchaseListUsecase())
              .thenAnswer((_) async => Right([list1]));
          return buildBloc();
        },
        act: (_) {
          eventStreamController.add(
            const ScheduleChangedAppEvent(sourceHashCode: -1),
          );
        },
        expect: () => [
          const ScheduleLoadingState(),
          ScheduleLoadedState(
            schedules: [schedule1],
            availableLists: [list1],
          ),
        ],
      );
    });
  });
}
