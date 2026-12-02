import 'package:drift/drift.dart';

import 'categories_table.dart';
import 'goals_table.dart';
import 'investments_table.dart';
import 'subcategories_table.dart';

// type: 'INCOME' | 'EXPENSE' | 'INVESTMENT_CONTRIBUTION'
// frequency: 'WEEKLY' | 'MONTHLY' | 'YEARLY'
//
// Cross-column CHECK (enforced in domain layer):
//   INCOME/EXPENSE   → category_id NOT NULL, investment_id NULL, goal_id NULL
//   INVESTMENT_CONTRIBUTION → investment_id NOT NULL, category_id NULL, subcategory_id NULL
class RecurringTransactionsTable extends Table {
  @override
  String get tableName => 'recurring_transactions';

  TextColumn get recurringId => text()();
  TextColumn get description => text()();
  TextColumn get type => text()();
  TextColumn get categoryId =>
      text().nullable().references(CategoriesTable, #categoryId)();
  TextColumn get subcategoryId =>
      text().nullable().references(SubcategoriesTable, #subcategoryId)();
  TextColumn get investmentId =>
      text().nullable().references(InvestmentsTable, #investmentId)();

  // ON DELETE RESTRICT is handled in domain layer before delete
  TextColumn get goalId =>
      text().nullable().references(GoalsTable, #goalId)();

  IntColumn get amount => integer()(); // rupiah, must be > 0
  TextColumn get frequency => text()(); // 'WEEKLY'|'MONTHLY'|'YEARLY'
  TextColumn get startDate => text()();
  TextColumn get endDate => text().nullable()();
  TextColumn get nextRunDate => text()();
  IntColumn get isActive => integer().withDefault(const Constant(1))();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {recurringId};
}
