import 'package:drift/drift.dart';

class PeriodConfigHistoryTable extends Table {
  @override
  String get tableName => 'period_config_history';

  IntColumn get id => integer().autoIncrement()();

  // CHECK(cutoff_day BETWEEN 1 AND 28) enforced in domain layer; stored as plain int
  IntColumn get cutoffDay => integer()();
  TextColumn get effectiveFrom => text()();
}
