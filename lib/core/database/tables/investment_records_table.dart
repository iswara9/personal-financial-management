import 'package:drift/drift.dart';

import 'goals_table.dart';
import 'investments_table.dart';
import 'transactions_table.dart';

// record_type: 'CONTRIBUTION' | 'WITHDRAWAL' | 'OPENING_BALANCE'
// CONTRIBUTION and WITHDRAWAL each have exactly one matching row in
// transactions. OPENING_BALANCE represents a holding that already existed
// before tracking began — no cash moved, so transaction_id is null.
// Validation (withdrawal caps) is enforced by domain layer first,
// then by the invariant triggers created in AppDatabase.onCreate.
class InvestmentRecordsTable extends Table {
  @override
  String get tableName => 'investment_records';

  TextColumn get investmentRecordId => text()();
  TextColumn get investmentId =>
      text().references(InvestmentsTable, #investmentId)();

  // UNIQUE enforced by partial index ix_ir_unique_tx in onCreate.
  // Null for OPENING_BALANCE records, which move no cash.
  TextColumn get transactionId =>
      text().nullable().references(TransactionsTable, #transactionId)();

  // 'CONTRIBUTION' | 'WITHDRAWAL' | 'OPENING_BALANCE'
  TextColumn get recordType => text()();
  TextColumn get investmentDate => text()(); // ISO-8601 date
  IntColumn get amount => integer()(); // rupiah, must be > 0
  TextColumn get goalId =>
      text().nullable().references(GoalsTable, #goalId)();
  TextColumn get notes => text().nullable()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {investmentRecordId};
}
