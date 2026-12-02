import 'package:drift/drift.dart';

// type must be 'INCOME' or 'EXPENSE' – enforced in domain layer
class CategoriesTable extends Table {
  @override
  String get tableName => 'categories';

  TextColumn get categoryId => text()();
  TextColumn get name => text()();
  TextColumn get type => text()(); // 'INCOME' | 'EXPENSE'
  IntColumn get isActive => integer().withDefault(const Constant(1))();

  /// Spending bucket: 'NEEDS' | 'WANTS', or null for unclassified.
  ///
  /// Only meaningful on EXPENSE categories. Income is never bucketed, and the
  /// investment portion is derived from the transaction type rather than from
  /// any category.
  ///
  /// This is the *fallback*: a transaction's subcategory bucket wins when it
  /// has one, because a single category routinely spans both buckets
  /// (Groceries vs Dining Out both sit under Food & Beverages).
  TextColumn get spendingBucket => text().nullable()();

  @override
  Set<Column> get primaryKey => {categoryId};

  // Uniqueness of (LOWER(name), type) is enforced by the
  // ux_categories_name_type index in AppDatabase._createIndexes, not here.
  // Drift's table-level hook is `uniqueKeys`; this class previously declared
  // `uniqueColumns`, which drift never reads, so the constraint was silently
  // absent from the generated schema. The index also applies to databases
  // created before it existed, which a table constraint would not.
}
