import 'package:floor_community/floor.dart';
import 'package:grocery_planner_app/core/db/converter/date_time_converter.dart';
import 'package:grocery_planner_app/core/db/converter/nullable_date_time_converter.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_list.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_schedule.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/schedule_recurrence.dart';

/// Database model for scheduled purchases (AppDatabase v3)
@Entity(tableName: 'purchase_schedules')
class PurchaseScheduleModel {
  /// Primary key identifier for the schedule
  @PrimaryKey(autoGenerate: true)
  final int? id;

  /// Foreign key reference to the purchase list this schedule is for
  @ColumnInfo(name: 'list_id')
  final int listId;

  /// The planned market date and time
  @ColumnInfo(name: 'market_date')
  @TypeConverters([DateTimeConverter])
  final DateTime marketDate;

  /// Optional notification timestamp
  @ColumnInfo(name: 'notify_at')
  @TypeConverters([NullableDateTimeConverter])
  final DateTime? notifyAt;

  /// Optional store name or address for the shopping trip
  @ColumnInfo(name: 'store_address')
  final String? storeAddress;

  /// Optional planning notes for the shopping trip
  @ColumnInfo(name: 'note')
  final String? note;

  /// Whether this scheduled shopping trip is completed
  @ColumnInfo(name: 'is_completed')
  final bool isCompleted;

  /// Optional recurrence rule ('weekly', 'biweekly', 'monthly')
  @ColumnInfo(name: 'recurrence_rule')
  final String? recurrenceRule;

  PurchaseScheduleModel({
    this.id,
    required this.listId,
    required this.marketDate,
    this.notifyAt,
    this.storeAddress,
    this.note,
    this.isCompleted = false,
    this.recurrenceRule,
  });

  /// Converts the database model to a domain entity
  PurchaseSchedule toEntity({PurchaseList? purchaseList}) {
    return PurchaseSchedule(
      id: id,
      listId: listId,
      marketDate: marketDate,
      notifyAt: notifyAt,
      storeAddress: storeAddress,
      note: note,
      isCompleted: isCompleted,
      recurrence: ScheduleRecurrence.fromStorage(recurrenceRule),
      purchaseList: purchaseList,
    );
  }

  /// Creates a database model from a domain entity
  factory PurchaseScheduleModel.fromEntity(PurchaseSchedule schedule) {
    return PurchaseScheduleModel(
      id: schedule.id,
      listId: schedule.listId,
      marketDate: schedule.marketDate,
      notifyAt: schedule.notifyAt,
      storeAddress: schedule.storeAddress,
      note: schedule.note,
      isCompleted: schedule.isCompleted,
      recurrenceRule: schedule.recurrence == ScheduleRecurrence.none
          ? null
          : schedule.recurrence.storageValue,
    );
  }
}
