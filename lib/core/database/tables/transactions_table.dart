import 'package:drift/drift.dart';

import 'bucket_lists_table.dart';
import 'categories_table.dart';
import 'financial_periods_table.dart';
import 'recurring_transactions_table.dart';
import 'subcategories_table.dart';

// type: 'INCOME'|'EXPENSE'|'INVESTMENT_CONTRIBUTION'|'INVESTMENT_WITHDRAWAL'
//
// Cross-column CHECK (enforced in domain layer):
//   INCOME/EXPENSE       → category_id NOT NULL
//   INVESTMENT_*         → category_id NULL, subcategory_id NULL
//
// Investment transactions are created/edited/deleted ONLY from the Investments menu.
// The Transactions screen shows them read-only.
class TransactionsTable extends Table {
  @override
  String get tableName => 'transactions';

  TextColumn get transactionId => text()();
  TextColumn get transactionDate => text()(); // ISO-8601 date
  TextColumn get type => text()();
  TextColumn get categoryId =>
      text().nullable().references(CategoriesTable, #categoryId)();
  TextColumn get subcategoryId =>
      text().nullable().references(SubcategoriesTable, #subcategoryId)();
  TextColumn get description => text().nullable()();
  IntColumn get amount => integer()(); // rupiah, must be > 0
  TextColumn get periodCode =>
      text().references(FinancialPeriodsTable, #periodCode)();
  TextColumn get recurringId => text()
      .nullable()
      .references(RecurringTransactionsTable, #recurringId)();

  /// Optional tag grouping this transaction under a spending project.
  ///
  /// A tag rather than a category: the flight to Bali stays "Transportation"
  /// in every normal report, and additionally rolls up under "Bali Trip".
  /// Making it a category instead would distort the category breakdown every
  /// time the user travels.
  TextColumn get bucketListId =>
      text().nullable().references(BucketListsTable, #bucketListId)();

  /// Per-transaction needs/wants override, or null to inherit.
  ///
  /// Highest priority in the chain: transaction → subcategory → category.
  /// Only ever set when the category chain resolves to nothing — the form
  /// hides the control otherwise, because a category that needs overriding
  /// row by row has the wrong default and should be fixed in Settings.
  ///
  /// Never 'INVEST': that is a transaction *type*, not a label. Tagging an
  /// expense as an investment would show money in the Invest slice while net
  /// worth fell by the same amount.
  TextColumn get spendingBucket => text().nullable()();

  TextColumn get notes => text().nullable()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {transactionId};
}
