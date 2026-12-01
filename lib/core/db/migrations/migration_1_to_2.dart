import 'package:floor_community/floor.dart';

/// Migrates [AppDatabase] from version 1 to version 2.
///
/// Updates `purchase_schedules` so `notify_at` is nullable and adds
/// `store_address`, `note`, and `is_completed` columns using SQLite's
/// table-rebuild strategy to preserve existing rows safely.
final migration1to2 = Migration(1, 2, (database) async {
  await database.execute('''
    CREATE TABLE IF NOT EXISTS `purchase_schedules_new` (
      `id` INTEGER PRIMARY KEY AUTOINCREMENT,
      `list_id` INTEGER NOT NULL,
      `market_date` INTEGER NOT NULL,
      `notify_at` INTEGER,
      `store_address` TEXT,
      `note` TEXT,
      `is_completed` INTEGER NOT NULL DEFAULT 0
    )
  ''');

  await database.execute('''
    INSERT INTO `purchase_schedules_new` (
      `id`,
      `list_id`,
      `market_date`,
      `notify_at`,
      `store_address`,
      `note`,
      `is_completed`
    )
    SELECT
      `id`,
      `list_id`,
      `market_date`,
      `notify_at`,
      NULL,
      NULL,
      0
    FROM `purchase_schedules`
  ''');

  await database.execute('DROP TABLE `purchase_schedules`');
  await database.execute(
    'ALTER TABLE `purchase_schedules_new` RENAME TO `purchase_schedules`',
  );
});
