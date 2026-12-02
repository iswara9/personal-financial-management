import 'package:drift/drift.dart';

// investment_type: 'Mutual Fund'|'Gold'|'Deposit'|'Stock'|'Bond'|'Other'
// enforced in domain layer
class InvestmentsTable extends Table {
  @override
  String get tableName => 'investments';

  TextColumn get investmentId => text()();
  TextColumn get investmentName => text()();
  TextColumn get investmentType => text()();
  TextColumn get notes => text().nullable()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {investmentId};
}
