import 'package:drift/drift.dart';

// One row per grocery item currently in stock.
// quantity is a double so fractional units (0.5 kg) work; unit_price is
// rupiah as an integer, matching the rest of the schema.
class GroceryItemsTable extends Table {
  @override
  String get tableName => 'grocery_items';

  TextColumn get groceryItemId => text()();
  TextColumn get name => text()();
  TextColumn get category => text().nullable()();
  RealColumn get quantity => real()();
  TextColumn get unit => text()(); // pcs | kg | g | liter | ml | pack
  IntColumn get unitPrice => integer().nullable()(); // rupiah
  TextColumn get purchaseDate => text().nullable()(); // ISO-8601 date
  TextColumn get expiryDate => text().nullable()(); // ISO-8601 date
  TextColumn get notes => text().nullable()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {groceryItemId};
}
