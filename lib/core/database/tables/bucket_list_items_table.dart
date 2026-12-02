import 'package:drift/drift.dart';

import 'bucket_lists_table.dart';
import 'transactions_table.dart';

/// One planned purchase on a bucket list.
///
/// [isPurchased] and [transactionId] are independent on purpose: an item can be
/// ticked off without any money moving (a gift, something already owned), and a
/// receipt can be attached later. The list's *spent* total always comes from
/// tagged transactions, never from this table — [estimatedCost] is only ever
/// the plan.
class BucketListItemsTable extends Table {
  @override
  String get tableName => 'bucket_list_items';

  TextColumn get bucketListItemId => text()();
  TextColumn get bucketListId =>
      text().references(BucketListsTable, #bucketListId)();
  TextColumn get name => text()();

  /// Rupiah. 0 means "not estimated yet" rather than "free".
  IntColumn get estimatedCost => integer().withDefault(const Constant(0))();

  IntColumn get isPurchased => integer().withDefault(const Constant(0))();

  /// The expense that fulfilled this item, once one has been recorded.
  TextColumn get transactionId =>
      text().nullable().references(TransactionsTable, #transactionId)();

  TextColumn get notes => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {bucketListItemId};
}
