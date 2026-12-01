import 'package:floor_community/floor.dart';
import 'package:grocery_planner_app/features/shared/data/models/purchase_schedule.dart';

/// Data Access Object for shopping schedule operations
@dao
abstract class ScheduleDao {
  /// Get all schedules ordered with incomplete upcoming trips first
  @Query(
    'SELECT * FROM purchase_schedules ORDER BY is_completed ASC, market_date ASC',
  )
  Future<List<PurchaseScheduleModel>> getAllSchedules();

  /// Get a specific schedule by ID
  @Query('SELECT * FROM purchase_schedules WHERE id = :id')
  Future<PurchaseScheduleModel?> getScheduleById(int id);

  /// Get all schedules linked to a specific purchase list
  @Query(
    'SELECT * FROM purchase_schedules WHERE list_id = :listId ORDER BY market_date ASC',
  )
  Future<List<PurchaseScheduleModel>> getSchedulesByListId(int listId);

  /// Get incomplete schedules from a given epoch millisecond timestamp onwards
  @Query(
    'SELECT * FROM purchase_schedules WHERE is_completed = 0 AND market_date >= :fromMillis ORDER BY market_date ASC',
  )
  Future<List<PurchaseScheduleModel>> getUpcomingSchedules(int fromMillis);

  /// Insert a new schedule and return its generated row ID
  @insert
  Future<int> insertSchedule(PurchaseScheduleModel schedule);

  /// Update an existing schedule
  @update
  Future<void> updateSchedule(PurchaseScheduleModel schedule);

  /// Delete a schedule by ID
  @Query('DELETE FROM purchase_schedules WHERE id = :id')
  Future<void> deleteScheduleById(int id);

  /// Delete all schedules linked to a purchase list
  @Query('DELETE FROM purchase_schedules WHERE list_id = :listId')
  Future<void> deleteSchedulesByListId(int listId);
}
