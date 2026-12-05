import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/core/db/dao/purchase_dao.dart';
import 'package:grocery_planner_app/core/db/dao/schedule_dao.dart';
import 'package:grocery_planner_app/core/error/exceptions.dart';
import 'package:grocery_planner_app/core/services/notification_service.dart';
import 'package:grocery_planner_app/features/schedule/data/datasources/schedule_data_source.dart';
import 'package:grocery_planner_app/features/schedule/data/repositories/schedule_repository_impl.dart';
import 'package:grocery_planner_app/features/shared/data/models/purchase_item_model.dart';
import 'package:grocery_planner_app/features/shared/data/models/purchase_list_model.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_list.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_schedule.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/schedule_recurrence.dart';
import 'package:mocktail/mocktail.dart';

class MockScheduleDataSource extends Mock implements ScheduleDataSource {}

class MockNotificationService extends Mock implements NotificationService {}

class MockScheduleDao extends Mock implements ScheduleDao {}

class MockPurchaseDao extends Mock implements PurchaseDao {}

class FakePurchaseSchedule extends Fake implements PurchaseSchedule {}

class FakePurchaseListModel extends Fake implements PurchaseListModel {}

void main() {
  late MockScheduleDataSource mockDataSource;
  late MockNotificationService mockNotificationService;
  late ScheduleRepositoryImpl repository;

  final marketDate = DateTime(2027, 5, 10, 14, 30);
  final notifyAt = DateTime(2027, 5, 10, 13, 30);

  final sampleList = PurchaseList(
    id: 10,
    name: 'Weekly Groceries',
    isCompleted: false,
  );

  final upcomingWithReminder = PurchaseSchedule(
    id: 1,
    listId: 10,
    marketDate: marketDate,
    notifyAt: notifyAt,
    storeAddress: 'Green Market',
    note: 'Bring reusable bags',
    isCompleted: false,
    purchaseList: sampleList,
  );

  final upcomingWithoutReminder = PurchaseSchedule(
    id: 2,
    listId: 10,
    marketDate: marketDate,
    notifyAt: null,
    isCompleted: false,
    purchaseList: sampleList,
  );

  final completedWithReminder = PurchaseSchedule(
    id: 3,
    listId: 10,
    marketDate: marketDate,
    notifyAt: notifyAt,
    isCompleted: true,
    purchaseList: sampleList,
  );

  setUpAll(() {
    registerFallbackValue(FakePurchaseSchedule());
    registerFallbackValue(FakePurchaseListModel());
    registerFallbackValue(DateTime(2027));
  });

  setUp(() {
    mockDataSource = MockScheduleDataSource();
    mockNotificationService = MockNotificationService();
    repository = ScheduleRepositoryImpl(
      dataSource: mockDataSource,
      notificationService: mockNotificationService,
    );

    when(
      () => mockNotificationService.scheduleShoppingReminder(
        id: any(named: 'id'),
        title: any(named: 'title'),
        body: any(named: 'body'),
        scheduledAt: any(named: 'scheduledAt'),
        payload: any(named: 'payload'),
      ),
    ).thenAnswer((_) async {});

    when(() => mockNotificationService.cancelReminder(any()))
        .thenAnswer((_) async {});
  });

  group('ScheduleRepositoryImpl', () {
    group('getSchedules / getScheduleById / getUpcomingSchedules', () {
      test(
        'getSchedules returns Right(list) when dataSource succeeds',
        () async {
          when(() => mockDataSource.getSchedules())
              .thenAnswer((_) async => [upcomingWithReminder]);

          final result = await repository.getSchedules();

          expect(result.isRight(), isTrue);
          result.fold(
            (_) => fail('Expected Right'),
            (schedules) => expect(schedules, [upcomingWithReminder]),
          );
          verify(() => mockDataSource.getSchedules()).called(1);
        },
      );

      test(
        'getSchedules returns Left(AppException) when dataSource throws',
        () async {
          when(() => mockDataSource.getSchedules())
              .thenThrow(Exception('DB failure'));

          final result = await repository.getSchedules();

          expect(result.isLeft(), isTrue);
          result.fold((failure) {
            expect(failure, isA<AppException>());
            expect(failure.message, contains('DB failure'));
          }, (_) => fail('Expected Left'));
        },
      );

      test('getScheduleById returns Right(schedule) when found', () async {
        when(() => mockDataSource.getScheduleById(1))
            .thenAnswer((_) async => upcomingWithReminder);

        final result = await repository.getScheduleById(1);

        expect(result.isRight(), isTrue);
        result.fold(
          (_) => fail('Expected Right'),
          (schedule) => expect(schedule, upcomingWithReminder),
        );
      });

      test(
        'getScheduleById returns Left(AppException) when dataSource throws',
        () async {
          when(() => mockDataSource.getScheduleById(99))
              .thenThrow(Exception('Not found'));

          final result = await repository.getScheduleById(99);

          expect(result.isLeft(), isTrue);
          result.fold(
            (failure) => expect(failure.message, contains('Not found')),
            (_) => fail('Expected Left'),
          );
        },
      );

      test(
        'getUpcomingSchedules returns Right(list) when dataSource succeeds',
        () async {
          when(() => mockDataSource.getUpcomingSchedules())
              .thenAnswer((_) async => [upcomingWithReminder]);

          final result = await repository.getUpcomingSchedules();

          expect(result.isRight(), isTrue);
          result.fold(
            (_) => fail('Expected Right'),
            (schedules) => expect(schedules, [upcomingWithReminder]),
          );
        },
      );

      test('getUpcomingSchedules returns Left(AppException) when dataSource throws', () async {
        when(() => mockDataSource.getUpcomingSchedules())
            .thenThrow(Exception('Query error'));

        final result = await repository.getUpcomingSchedules();

        expect(result.isLeft(), isTrue);
        result.fold(
          (failure) => expect(failure.message, contains('Query error')),
          (_) => fail('Expected Left'),
        );
      });
    });

    group('addSchedule', () {
      test('inserts schedule and schedules reminder when !isCompleted && notifyAt != null', () async {
        final input = upcomingWithReminder.copyWith(id: null);
        when(() => mockDataSource.addSchedule(input))
            .thenAnswer((_) async => upcomingWithReminder);

        final result = await repository.addSchedule(input);

        expect(result.isRight(), isTrue);
        result.fold(
          (_) => fail('Expected Right'),
          (created) => expect(created, upcomingWithReminder),
        );

        verify(() => mockDataSource.addSchedule(input)).called(1);
        verify(
          () => mockNotificationService.scheduleShoppingReminder(
            id: 1,
            title: 'Shopping Reminder: Weekly Groceries',
            body: any(named: 'body', that: contains('Green Market')),
            scheduledAt: notifyAt,
            payload: '/schedule-list/1',
          ),
        ).called(1);
        verifyNever(() => mockNotificationService.cancelReminder(any()));
      });

      test('uses fallback title when purchaseList name is absent', () async {
        final scheduleNoList = PurchaseSchedule(
          id: 4,
          listId: 99,
          marketDate: marketDate,
          notifyAt: notifyAt,
          isCompleted: false,
        );
        when(() => mockDataSource.addSchedule(scheduleNoList))
            .thenAnswer((_) async => scheduleNoList);

        final result = await repository.addSchedule(scheduleNoList);

        expect(result.isRight(), isTrue);
        verify(
          () => mockNotificationService.scheduleShoppingReminder(
            id: 4,
            title: 'Grocery Shopping Reminder',
            body: any(named: 'body'),
            scheduledAt: notifyAt,
            payload: '/schedule-list/4',
          ),
        ).called(1);
      });

      test('does NOT schedule reminder when notifyAt is null', () async {
        when(() => mockDataSource.addSchedule(upcomingWithoutReminder))
            .thenAnswer((_) async => upcomingWithoutReminder);

        final result = await repository.addSchedule(upcomingWithoutReminder);

        expect(result.isRight(), isTrue);
        verifyNever(
          () => mockNotificationService.scheduleShoppingReminder(
            id: any(named: 'id'),
            title: any(named: 'title'),
            body: any(named: 'body'),
            scheduledAt: any(named: 'scheduledAt'),
            payload: any(named: 'payload'),
          ),
        );
        verify(() => mockNotificationService.cancelReminder(2)).called(1);
      });

      test('does NOT schedule reminder when isCompleted is true', () async {
        when(() => mockDataSource.addSchedule(completedWithReminder))
            .thenAnswer((_) async => completedWithReminder);

        final result = await repository.addSchedule(completedWithReminder);

        expect(result.isRight(), isTrue);
        verifyNever(
          () => mockNotificationService.scheduleShoppingReminder(
            id: any(named: 'id'),
            title: any(named: 'title'),
            body: any(named: 'body'),
            scheduledAt: any(named: 'scheduledAt'),
            payload: any(named: 'payload'),
          ),
        );
        verify(() => mockNotificationService.cancelReminder(3)).called(1);
      });

      test('returns Left(AppException) when dataSource throws', () async {
        when(() => mockDataSource.addSchedule(any()))
            .thenThrow(Exception('Insert failed'));

        final result = await repository.addSchedule(upcomingWithReminder);

        expect(result.isLeft(), isTrue);
        result.fold((failure) {
          expect(failure, isA<AppException>());
          expect(failure.message, contains('Insert failed'));
        }, (_) => fail('Expected Left'));
        verifyNever(
          () => mockNotificationService.scheduleShoppingReminder(
            id: any(named: 'id'),
            title: any(named: 'title'),
            body: any(named: 'body'),
            scheduledAt: any(named: 'scheduledAt'),
            payload: any(named: 'payload'),
          ),
        );
      });
    });

    group('updateSchedule', () {
      test(
        'reschedules reminder when !isCompleted && notifyAt != null',
        () async {
          final updatedNotifyAt = DateTime(2027, 5, 10, 14, 0);
          final updated = upcomingWithReminder.copyWith(
            notifyAt: updatedNotifyAt,
          );
          when(() => mockDataSource.updateSchedule(updated))
              .thenAnswer((_) async => updated);

          final result = await repository.updateSchedule(updated);

          expect(result.isRight(), isTrue);
          verify(() => mockDataSource.updateSchedule(updated)).called(1);
          verify(
            () => mockNotificationService.scheduleShoppingReminder(
              id: 1,
              title: 'Shopping Reminder: Weekly Groceries',
              body: any(named: 'body'),
              scheduledAt: updatedNotifyAt,
              payload: '/schedule-list/1',
            ),
          ).called(1);
          verifyNever(() => mockNotificationService.cancelReminder(any()));
        },
      );

      test('cancels reminder when isCompleted is true', () async {
        final completed = upcomingWithReminder.copyWith(isCompleted: true);
        when(() => mockDataSource.updateSchedule(completed))
            .thenAnswer((_) async => completed);

        final result = await repository.updateSchedule(completed);

        expect(result.isRight(), isTrue);
        verify(() => mockNotificationService.cancelReminder(1)).called(1);
        verifyNever(
          () => mockNotificationService.scheduleShoppingReminder(
            id: any(named: 'id'),
            title: any(named: 'title'),
            body: any(named: 'body'),
            scheduledAt: any(named: 'scheduledAt'),
            payload: any(named: 'payload'),
          ),
        );
      });

      test('cancels reminder when notifyAt is cleared (null)', () async {
        final cleared = upcomingWithReminder.copyWith(clearNotifyAt: true);
        when(() => mockDataSource.updateSchedule(cleared))
            .thenAnswer((_) async => cleared);

        final result = await repository.updateSchedule(cleared);

        expect(result.isRight(), isTrue);
        verify(() => mockNotificationService.cancelReminder(1)).called(1);
        verifyNever(
          () => mockNotificationService.scheduleShoppingReminder(
            id: any(named: 'id'),
            title: any(named: 'title'),
            body: any(named: 'body'),
            scheduledAt: any(named: 'scheduledAt'),
            payload: any(named: 'payload'),
          ),
        );
      });

      test('returns Left(AppException) when dataSource throws', () async {
        when(() => mockDataSource.updateSchedule(any()))
            .thenThrow(Exception('Update failed'));

        final result = await repository.updateSchedule(upcomingWithReminder);

        expect(result.isLeft(), isTrue);
        result.fold((failure) {
          expect(failure, isA<AppException>());
          expect(failure.message, contains('Update failed'));
        }, (_) => fail('Expected Left'));
      });
    });

    group('deleteSchedule', () {
      test('deletes schedule and cancels reminder', () async {
        when(() => mockDataSource.deleteSchedule(1)).thenAnswer((_) async {});

        final result = await repository.deleteSchedule(1);

        expect(result.isRight(), isTrue);
        verify(() => mockDataSource.deleteSchedule(1)).called(1);
        verify(() => mockNotificationService.cancelReminder(1)).called(1);
      });

      test('returns Left(AppException) and does not cancel reminder when dataSource throws', () async {
        when(() => mockDataSource.deleteSchedule(1))
            .thenThrow(Exception('Delete failed'));

        final result = await repository.deleteSchedule(1);

        expect(result.isLeft(), isTrue);
        result.fold((failure) {
          expect(failure, isA<AppException>());
          expect(failure.message, contains('Delete failed'));
        }, (_) => fail('Expected Left'));
        verifyNever(() => mockNotificationService.cancelReminder(any()));
      });
    });

    group('completeAndRecurSchedule', () {
      test('marks recurring trip completed, clones list, creates next trip, and schedules reminder', () async {
        final recurringTrip = PurchaseSchedule(
          id: 5,
          listId: 10,
          marketDate: DateTime(2027, 6, 1, 10, 0),
          notifyAt: DateTime(2027, 6, 1, 9, 0),
          storeAddress: 'Green Market',
          note: 'Weekly staples',
          isCompleted: false,
          recurrence: ScheduleRecurrence.weekly,
          purchaseList: sampleList,
        );
        final completedTrip = recurringTrip.copyWith(isCompleted: true);
        final nextTrip = PurchaseSchedule(
          id: 6,
          listId: 99,
          marketDate: DateTime(2027, 6, 8, 10, 0),
          notifyAt: DateTime(2027, 6, 8, 9, 0),
          storeAddress: 'Green Market',
          note: 'Weekly staples',
          isCompleted: false,
          recurrence: ScheduleRecurrence.weekly,
          purchaseList: const PurchaseList(id: 99, name: 'Weekly Groceries'),
        );

        when(() => mockDataSource.updateSchedule(completedTrip))
            .thenAnswer((_) async => completedTrip);
        when(() => mockNotificationService.cancelReminder(5))
            .thenAnswer((_) async {});
        when(() => mockDataSource.clonePurchaseListForNextTrip(10))
            .thenAnswer((_) async => 99);
        when(() => mockDataSource.addSchedule(any()))
            .thenAnswer((_) async => nextTrip);
        when(
          () => mockNotificationService.scheduleShoppingReminder(
            id: 6,
            title: any(named: 'title'),
            body: any(named: 'body'),
            scheduledAt: DateTime(2027, 6, 8, 9, 0),
            payload: '/schedule-list/6',
          ),
        ).thenAnswer((_) async {});

        final result = await repository.completeAndRecurSchedule(recurringTrip);

        expect(result.isRight(), isTrue);
        result.fold((_) => fail('Expected Right'), (outcome) {
          expect(outcome.updated.isCompleted, isTrue);
          expect(outcome.nextOccurrence, isNotNull);
          expect(outcome.nextOccurrence!.listId, 99);
          expect(
            outcome.nextOccurrence!.marketDate,
            DateTime(2027, 6, 8, 10, 0),
          );
        });
        verify(() => mockNotificationService.cancelReminder(5)).called(1);
        verify(() => mockDataSource.clonePurchaseListForNextTrip(10)).called(1);
        verify(
          () => mockNotificationService.scheduleShoppingReminder(
            id: 6,
            title: any(named: 'title'),
            body: any(named: 'body'),
            scheduledAt: DateTime(2027, 6, 8, 9, 0),
            payload: '/schedule-list/6',
          ),
        ).called(1);
      });
    });

    group('ScheduleLocalDataSourceImpl.clonePurchaseListForNextTrip', () {
      test(
        'preserves per-item unit when cloning items for recurring trip',
        () async {
          final mockScheduleDao = MockScheduleDao();
          final mockPurchaseDao = MockPurchaseDao();
          final ds = ScheduleLocalDataSourceImpl(
            scheduleDao: mockScheduleDao,
            purchaseDao: mockPurchaseDao,
          );

          when(() => mockPurchaseDao.getListById(10)).thenAnswer(
            (_) async => PurchaseListModel(
              id: 10,
              name: 'Weekly',
              currencySymbol: '৳',
              isCompleted: true,
            ),
          );
          when(() => mockPurchaseDao.insertList(any()))
              .thenAnswer((_) async => 25);
          when(() => mockPurchaseDao.getAllItemsByListId(10)).thenAnswer(
            (_) async => [
              PurchaseItemModel(
                id: 1,
                listId: 10,
                catalogId: 9,
                customName: 'Rice',
                quantity: 500,
                unitPrice: 0.12,
                unit: 'g',
                isPurchased: true,
                purchasedAt: '2026-12-01T10:00:00',
              ),
            ],
          );
          when(() => mockPurchaseDao.insertItems(any()))
              .thenAnswer((_) async => [101]);

          final clonedListId = await ds.clonePurchaseListForNextTrip(10);
          expect(clonedListId, 25);

          final clonedItems =
              verify(() => mockPurchaseDao.insertItems(captureAny()))
                      .captured
                      .single
                  as List<PurchaseItemModel>;
          expect(clonedItems, hasLength(1));
          expect(clonedItems.first.unit, 'g');
          expect(clonedItems.first.quantity, 500);
          expect(clonedItems.first.isPurchased, isFalse);
        },
      );
    });
  });
}
