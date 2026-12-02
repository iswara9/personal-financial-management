import 'package:drift/drift.dart';

// status: 'IN_PROGRESS' | 'COMPLETED' | 'CANCELLED' – enforced in domain layer
// auto_complete_suspended: 0 or 1
class GoalsTable extends Table {
  @override
  String get tableName => 'goals';

  TextColumn get goalId => text()();
  TextColumn get goalName => text()();
  TextColumn get goalCategory => text().nullable()();
  IntColumn get targetAmount => integer()(); // rupiah, must be > 0
  TextColumn get startDate => text()(); // ISO-8601 date
  TextColumn get targetDate => text().nullable()(); // ISO-8601 date
  TextColumn get status =>
      text().withDefault(const Constant('IN_PROGRESS'))();
  TextColumn get completedAt => text().nullable()(); // ISO-8601 datetime
  IntColumn get autoCompleteSuspended =>
      integer().withDefault(const Constant(0))();
  TextColumn get notes => text().nullable()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {goalId};
}
