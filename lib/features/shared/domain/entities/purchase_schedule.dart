import 'package:equatable/equatable.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_list.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/schedule_recurrence.dart';

/// Domain entity representing a scheduled shopping trip linked to a [PurchaseList].
class PurchaseSchedule extends Equatable {
  /// Unique identifier for the schedule
  final int? id;

  /// Foreign key reference to the linked purchase list
  final int listId;

  /// Planned shopping date and time
  final DateTime marketDate;

  /// Optional reminder notification timestamp
  final DateTime? notifyAt;

  /// Optional store name or address
  final String? storeAddress;

  /// Optional planning note for this shopping trip
  final String? note;

  /// Whether this scheduled trip has been completed
  final bool isCompleted;

  /// Recurrence cadence for repeating shopping trips
  final ScheduleRecurrence recurrence;

  /// Optional hydrated purchase list associated with [listId]
  final PurchaseList? purchaseList;

  const PurchaseSchedule({
    this.id,
    required this.listId,
    required this.marketDate,
    this.notifyAt,
    this.storeAddress,
    this.note,
    this.isCompleted = false,
    this.recurrence = ScheduleRecurrence.none,
    this.purchaseList,
  });

  PurchaseSchedule copyWith({
    int? id,
    int? listId,
    DateTime? marketDate,
    DateTime? notifyAt,
    bool clearNotifyAt = false,
    String? storeAddress,
    bool clearStoreAddress = false,
    String? note,
    bool clearNote = false,
    bool? isCompleted,
    ScheduleRecurrence? recurrence,
    PurchaseList? purchaseList,
  }) {
    return PurchaseSchedule(
      id: id ?? this.id,
      listId: listId ?? this.listId,
      marketDate: marketDate ?? this.marketDate,
      notifyAt: clearNotifyAt ? null : (notifyAt ?? this.notifyAt),
      storeAddress:
          clearStoreAddress ? null : (storeAddress ?? this.storeAddress),
      note: clearNote ? null : (note ?? this.note),
      isCompleted: isCompleted ?? this.isCompleted,
      recurrence: recurrence ?? this.recurrence,
      purchaseList: purchaseList ?? this.purchaseList,
    );
  }

  @override
  List<Object?> get props => [
        id,
        listId,
        marketDate,
        notifyAt,
        storeAddress,
        note,
        isCompleted,
        recurrence,
        purchaseList,
      ];
}
