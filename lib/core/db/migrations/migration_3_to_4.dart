import 'package:floor_community/floor.dart';

/// Migrates [AppDatabase] from version 3 to version 4.
///
/// Adds nullable `unit` to `purchase_list_items` to persist per-item unit
/// conversions (falling back to `catalog_items.default_unit` when null).
final migration3to4 = Migration(3, 4, (database) async {
  await database.execute(
    'ALTER TABLE `purchase_list_items` ADD COLUMN `unit` TEXT',
  );
});
