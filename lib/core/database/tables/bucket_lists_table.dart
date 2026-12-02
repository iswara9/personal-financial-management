import 'package:drift/drift.dart';

import 'goals_table.dart';

/// A spending plan — one purpose with one pot of money behind it: a holiday,
/// a wedding, a home-office setup.
///
/// Deliberately separate from [GoalsTable]: a goal tracks money being *put
/// aside* (via investment_records.goal_id), while a bucket list tracks money
/// being *spent*. A list may name the goal that funds it, but neither owns the
/// other, and deleting a goal must never take a spending history with it.
///
/// status: 'ACTIVE' | 'COMPLETED' | 'CANCELLED' — enforced in the domain layer.
class BucketListsTable extends Table {
  @override
  String get tableName => 'bucket_lists';

  TextColumn get bucketListId => text()();
  TextColumn get name => text()();

  /// Free text, e.g. 'Holiday', 'Wedding', 'Home'. Drives the card icon and
  /// the suggestion chips on the form; existing values are offered back.
  TextColumn get bucketType => text().nullable()();

  TextColumn get targetDate => text().nullable()(); // ISO-8601 date

  /// The lump sum set for the whole purpose, in rupiah.
  ///
  /// Null (or 0) means the plan has no ceiling of its own and the sum of its
  /// items' estimates stands in as the plan — which is how every list behaved
  /// before this column existed. When it IS set, it is the number the plan is
  /// judged against, and the gap between it and the itemised total is money
  /// deliberately not spoken for yet.
  IntColumn get budgetAmount => integer().nullable()();

  /// Optional link to the savings goal funding this list.
  TextColumn get goalId => text().nullable().references(GoalsTable, #goalId)();

  TextColumn get status => text().withDefault(const Constant('ACTIVE'))();
  TextColumn get notes => text().nullable()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {bucketListId};
}
