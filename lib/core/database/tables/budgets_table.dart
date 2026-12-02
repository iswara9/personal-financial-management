import 'package:drift/drift.dart';

// period_type: 'MONTHLY' | 'QUARTERLY' | 'YEARLY'
// start_date : ISO-8601 anchor date.
//   MONTHLY  → only the day-of-month matters (period resets every month on that day)
//   QUARTERLY → period restarts every 3 months from start_date
//   YEARLY   → period restarts every 12 months from start_date
class BudgetsTable extends Table {
  @override
  String get tableName => 'budgets';

  TextColumn get budgetId => text().named('budget_id')();
  TextColumn get name => text()();
  TextColumn get categoryId => text().named('category_id').nullable()();
  TextColumn get subcategoryId => text().named('subcategory_id').nullable()();
  IntColumn get targetAmount => integer().named('target_amount')();
  TextColumn get periodType => text().named('period_type')();
  TextColumn get startDate => text().named('start_date')();
  IntColumn get isActive =>
      integer().named('is_active').withDefault(const Constant(1))();
  TextColumn get notes => text().nullable()();
  TextColumn get createdAt => text().named('created_at')();
  TextColumn get updatedAt => text().named('updated_at')();

  @override
  Set<Column> get primaryKey => {budgetId};
}
