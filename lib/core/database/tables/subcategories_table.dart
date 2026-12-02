import 'package:drift/drift.dart';

import 'categories_table.dart';

class SubcategoriesTable extends Table {
  @override
  String get tableName => 'subcategories';

  TextColumn get subcategoryId => text()();
  TextColumn get categoryId =>
      text().references(CategoriesTable, #categoryId)();
  TextColumn get name => text()();
  IntColumn get isActive => integer().withDefault(const Constant(1))();

  /// Spending bucket: 'NEEDS' | 'WANTS', or null to inherit the category's.
  /// This is where the real classification lives — see
  /// [CategoriesTable.spendingBucket].
  TextColumn get spendingBucket => text().nullable()();

  @override
  Set<Column> get primaryKey => {subcategoryId};

  @override
  List<Set<Column>> get uniqueColumns => [
        {categoryId, name},
      ];
}
