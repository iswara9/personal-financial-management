import 'package:drift/drift.dart';

// period_code format: MMM-YY (e.g. "Feb-26")
// start_date / end_date: ISO-8601 "YYYY-MM-DD"
class FinancialPeriodsTable extends Table {
  @override
  String get tableName => 'financial_periods';

  TextColumn get periodCode => text()();
  TextColumn get startDate => text().unique()();
  TextColumn get endDate => text().unique()();
  IntColumn get financialYear => integer()();
  IntColumn get cutoffDay => integer()();

  @override
  Set<Column> get primaryKey => {periodCode};
}
