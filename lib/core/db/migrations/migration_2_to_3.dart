import 'package:floor_community/floor.dart';

/// Migrates [AppDatabase] from version 2 to version 3.
///
/// Adds `recurrence_rule` to `purchase_schedules` and creates an index on
/// `price_history (catalog_id, recorded_at)` for fast price trend queries.
final migration2to3 = Migration(2, 3, (database) async {
  await database.execute(
    'ALTER TABLE `purchase_schedules` ADD COLUMN `recurrence_rule` TEXT',
  );
  await database.execute(
    'CREATE INDEX IF NOT EXISTS `idx_price_history_catalog_id` '
    'ON `price_history` (`catalog_id`, `recorded_at`)',
  );
});
