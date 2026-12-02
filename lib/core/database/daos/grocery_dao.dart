import 'package:drift/drift.dart';

import '../app_database.dart';
import '../../models/provider_types.dart';

class GroceryDao extends DatabaseAccessor<AppDatabase> {
  GroceryDao(super.db);

  Future<void>? _tableReady;

  /// Guarantees grocery_items exists before the first query of a session.
  ///
  /// On web the database lives in the browser, and an upgrade that is cut
  /// short can leave user_version already at the current schema while the
  /// table is missing — a state no onUpgrade step will ever revisit, and that
  /// beforeOpen cannot repair on a connection opened before this code shipped.
  /// createTable is IF NOT EXISTS, so this is one cheap no-op per session on a
  /// healthy database.
  // createMigrator is drift-internal, but it is the only way to emit the
  // CREATE TABLE IF NOT EXISTS this repair needs; see the doc above.
  Future<void> _ensureTable() => _tableReady ??=
      // ignore: invalid_use_of_visible_for_testing_member, invalid_use_of_protected_member
      db.createMigrator().createTable(db.groceryItemsTable);

  GroceryItem _map(GroceryItemsTableData r) => GroceryItem(
        groceryItemId: r.groceryItemId,
        name: r.name,
        category: r.category,
        quantity: r.quantity,
        unit: r.unit,
        unitPrice: r.unitPrice,
        purchaseDate: r.purchaseDate,
        expiryDate: r.expiryDate,
        notes: r.notes,
        createdAt: r.createdAt,
        updatedAt: r.updatedAt,
      );

  /// All stock, newest first. [searchText] matches name or notes.
  Future<List<GroceryItem>> getAllItems({String? searchText}) async {
    await _ensureTable();
    final q = select(db.groceryItemsTable)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    if (searchText != null && searchText.isNotEmpty) {
      final like = '%$searchText%';
      q.where((t) => t.name.like(like) | t.notes.like(like));
    }
    return (await q.get()).map(_map).toList();
  }

  Future<GroceryItem?> getById(String id) async {
    await _ensureTable();
    final row = await (select(db.groceryItemsTable)
          ..where((t) => t.groceryItemId.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _map(row);
  }

  /// Distinct categories already in use, for the form's suggestions.
  Future<List<String>> getCategories() async {
    await _ensureTable();
    final rows = await db
        .customSelect(
          'SELECT DISTINCT category FROM grocery_items '
          "WHERE category IS NOT NULL AND category != '' ORDER BY category",
        )
        .get();
    return rows.map((r) => r.read<String>('category')).toList();
  }

  Future<void> insertItem(GroceryItemsTableCompanion item) async {
    await _ensureTable();
    await into(db.groceryItemsTable).insert(item);
  }

  /// Inserts many rows in one transaction — used when a scanned receipt is
  /// accepted, so a partial failure cannot leave half a receipt in stock.
  Future<void> insertItems(List<GroceryItemsTableCompanion> items) async {
    await _ensureTable();
    await db.transaction(() async {
      for (final item in items) {
        await into(db.groceryItemsTable).insert(item);
      }
    });
  }

  Future<bool> updateItem(GroceryItemsTableCompanion item) async {
    await _ensureTable();
    return update(db.groceryItemsTable).replace(item);
  }

  Future<int> deleteItem(String id) async {
    await _ensureTable();
    return (delete(db.groceryItemsTable)
          ..where((t) => t.groceryItemId.equals(id)))
        .go();
  }
}
