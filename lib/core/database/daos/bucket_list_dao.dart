import 'package:drift/drift.dart';

import '../app_database.dart';
import '../views/bucket_list_progress_view.dart';
import '../../models/provider_types.dart';

class BucketListDao extends DatabaseAccessor<AppDatabase> {
  BucketListDao(super.db);

  Future<void>? _schemaReady;

  /// Guarantees the bucket-list schema exists before the first query of a
  /// session.
  ///
  /// On web the database lives in the browser, where an upgrade can be cut
  /// short and leave user_version already at the current schema while a table,
  /// a column or the view is missing — a state no onUpgrade step will ever
  /// revisit, and that beforeOpen cannot repair on a connection opened before
  /// this code shipped. Every statement here is idempotent, so on a healthy
  /// database this is one cheap no-op per session.
  Future<void> _ensureSchema() => _schemaReady ??= _buildSchema();

  Future<void> _buildSchema() async {
    // createMigrator is drift-internal, but it is the only way to emit the
    // CREATE TABLE IF NOT EXISTS this repair needs; see the doc above.
    // ignore: invalid_use_of_visible_for_testing_member, invalid_use_of_protected_member
    final migrator = db.createMigrator(); // emits IF NOT EXISTS
    await migrator.createTable(db.bucketListsTable);
    await migrator.createTable(db.bucketListItemsTable);

    // SQLite has no ADD COLUMN IF NOT EXISTS, so read the column list first.
    final columns =
        await db.customSelect('PRAGMA table_info(transactions)').get();
    final tagged =
        columns.any((row) => row.read<String>('name') == 'bucket_list_id');
    if (!tagged) {
      await db.customStatement(
        'ALTER TABLE transactions ADD COLUMN bucket_list_id TEXT '
        'REFERENCES bucket_lists(bucket_list_id)',
      );
    }

    // The plan's lump sum. Added after the table shipped, so a database that
    // predates it needs the ALTER; a fresh one got it from createTable above.
    final listColumns =
        await db.customSelect('PRAGMA table_info(bucket_lists)').get();
    final hasBudget =
        listColumns.any((row) => row.read<String>('name') == 'budget_amount');
    if (!hasBudget) {
      await db.customStatement(
        'ALTER TABLE bucket_lists ADD COLUMN budget_amount INTEGER',
      );
    }

    // Drop first: the view's SELECT changed when budget_amount arrived, and
    // CREATE VIEW IF NOT EXISTS would keep the stale definition forever.
    await db.customStatement(kBucketListProgressViewDropSql);
    await db.customStatement(kBucketListProgressViewSql);
  }

  // ── Mapping ───────────────────────────────────────────────────────────────

  BucketListProgress _toProgress(QueryRow r) => BucketListProgress(
        bucketListId: r.read<String>('bucket_list_id'),
        name: r.read<String>('name'),
        bucketType: r.read<String?>('bucket_type'),
        targetDate: r.read<String?>('target_date'),
        goalId: r.read<String?>('goal_id'),
        status: r.read<String>('status'),
        notes: r.read<String?>('notes'),
        budgetAmount: r.read<int?>('budget_amount'),
        itemCount: r.read<int>('item_count'),
        purchasedCount: r.read<int>('purchased_count'),
        plannedAmount: r.read<int>('planned_amount'),
        spentAmount: r.read<int>('spent_amount'),
      );

  BucketListItem _toItem(QueryRow r) => BucketListItem(
        bucketListItemId: r.read<String>('bucket_list_item_id'),
        bucketListId: r.read<String>('bucket_list_id'),
        name: r.read<String>('name'),
        estimatedCost: r.read<int>('estimated_cost'),
        isPurchased: r.read<int>('is_purchased'),
        transactionId: r.read<String?>('transaction_id'),
        notes: r.read<String?>('notes'),
        sortOrder: r.read<int>('sort_order'),
        createdAt: r.read<String>('created_at'),
        updatedAt: r.read<String>('updated_at'),
        actualAmount: r.read<int?>('actual_amount'),
        actualDate: r.read<String?>('actual_date'),
      );

  // ── Lists ─────────────────────────────────────────────────────────────────

  /// Active lists first, then by soonest target date, then by name.
  /// A list with no target date sorts after those that have one.
  Future<List<BucketListProgress>> getAllProgress({
    bool includeArchived = true,
  }) async {
    await _ensureSchema();
    final where = includeArchived ? '' : "WHERE status = 'ACTIVE'";
    final rows = await db.customSelect('''
      SELECT * FROM v_bucket_list_progress
      $where
      ORDER BY
        CASE status WHEN 'ACTIVE' THEN 0 WHEN 'COMPLETED' THEN 1 ELSE 2 END,
        CASE WHEN target_date IS NULL THEN 1 ELSE 0 END,
        target_date,
        name
    ''').get();
    return rows.map(_toProgress).toList();
  }

  Future<BucketListProgress?> getProgress(String id) async {
    await _ensureSchema();
    final row = await db.customSelect(
      'SELECT * FROM v_bucket_list_progress WHERE bucket_list_id = ?',
      variables: [Variable(id)],
    ).getSingleOrNull();
    return row == null ? null : _toProgress(row);
  }

  /// Distinct types already in use, for the form's suggestion chips.
  Future<List<String>> getTypes() async {
    await _ensureSchema();
    final rows = await db.customSelect(
      'SELECT DISTINCT bucket_type FROM bucket_lists '
      "WHERE bucket_type IS NOT NULL AND bucket_type != '' ORDER BY bucket_type",
    ).get();
    return rows.map((r) => r.read<String>('bucket_type')).toList();
  }

  Future<void> insertList(BucketListsTableCompanion list) async {
    await _ensureSchema();
    await into(db.bucketListsTable).insert(list);
  }

  /// Writes only the columns present in [changes].
  ///
  /// A partial write rather than replace(): replace() rewrites every column,
  /// so the caller would have to read back and re-supply created_at just to
  /// avoid wiping it.
  Future<void> updateList(
    String id,
    BucketListsTableCompanion changes,
  ) async {
    await _ensureSchema();
    await (update(db.bucketListsTable)..where((t) => t.bucketListId.equals(id)))
        .write(changes);
  }

  Future<void> setListStatus(String id, String status) async {
    await _ensureSchema();
    await (update(db.bucketListsTable)..where((t) => t.bucketListId.equals(id)))
        .write(
      BucketListsTableCompanion(
        status: Value(status),
        updatedAt: Value(DateTime.now().toIso8601String()),
      ),
    );
  }

  /// Deletes a list, its items, and the tag on any transaction that pointed at
  /// it.
  ///
  /// The transactions themselves are deliberately kept: the user really did
  /// spend that money, and it still belongs in their monthly reports. Only the
  /// grouping disappears. Untagging comes first so no row is left referencing
  /// a list that no longer exists.
  Future<void> deleteList(String id) async {
    await _ensureSchema();
    await db.transaction(() async {
      await db.customStatement(
        'UPDATE transactions SET bucket_list_id = NULL WHERE bucket_list_id = ?',
        [id],
      );
      await (delete(db.bucketListItemsTable)
            ..where((t) => t.bucketListId.equals(id)))
          .go();
      await (delete(db.bucketListsTable)
            ..where((t) => t.bucketListId.equals(id)))
          .go();
    });
  }

  // ── Items ─────────────────────────────────────────────────────────────────

  /// Items in display order, each with the actual amount of its linked
  /// expense.
  ///
  /// The LEFT JOIN is what makes a deleted transaction harmless: the item
  /// simply shows no actual amount instead of pointing at a missing row.
  Future<List<BucketListItem>> getItems(String listId) async {
    await _ensureSchema();
    final rows = await db.customSelect(
      '''
      SELECT i.*, t.amount AS actual_amount, t.transaction_date AS actual_date
      FROM bucket_list_items i
      LEFT JOIN transactions t ON t.transaction_id = i.transaction_id
      WHERE i.bucket_list_id = ?
      ORDER BY i.is_purchased, i.sort_order, i.created_at
      ''',
      variables: [Variable(listId)],
    ).get();
    return rows.map(_toItem).toList();
  }

  Future<BucketListItem?> getItemById(String itemId) async {
    await _ensureSchema();
    final row = await db.customSelect(
      '''
      SELECT i.*, t.amount AS actual_amount, t.transaction_date AS actual_date
      FROM bucket_list_items i
      LEFT JOIN transactions t ON t.transaction_id = i.transaction_id
      WHERE i.bucket_list_item_id = ?
      ''',
      variables: [Variable(itemId)],
    ).getSingleOrNull();
    return row == null ? null : _toItem(row);
  }

  Future<void> insertItem(BucketListItemsTableCompanion item) async {
    await _ensureSchema();
    await into(db.bucketListItemsTable).insert(item);
  }

  /// Writes only the columns present in [changes] — see [updateList].
  Future<void> updateItem(
    String itemId,
    BucketListItemsTableCompanion changes,
  ) async {
    await _ensureSchema();
    await (update(db.bucketListItemsTable)
          ..where((t) => t.bucketListItemId.equals(itemId)))
        .write(changes);
  }

  Future<int> deleteItem(String itemId) async {
    await _ensureSchema();
    return (delete(db.bucketListItemsTable)
          ..where((t) => t.bucketListItemId.equals(itemId)))
        .go();
  }

  /// Ticks or un-ticks an item.
  ///
  /// Un-ticking also drops the link to the expense, but never the expense
  /// itself — undoing a checkbox must not silently delete a transaction the
  /// user entered.
  Future<void> setItemPurchased(String itemId, bool purchased) async {
    await _ensureSchema();
    await (update(db.bucketListItemsTable)
          ..where((t) => t.bucketListItemId.equals(itemId)))
        .write(
      BucketListItemsTableCompanion(
        isPurchased: Value(purchased ? 1 : 0),
        transactionId: purchased ? const Value.absent() : const Value(null),
        updatedAt: Value(DateTime.now().toIso8601String()),
      ),
    );
  }

  /// Attaches the expense that fulfilled an item, and ticks it off.
  Future<void> linkItemToTransaction(String itemId, String transactionId) async {
    await _ensureSchema();
    await (update(db.bucketListItemsTable)
          ..where((t) => t.bucketListItemId.equals(itemId)))
        .write(
      BucketListItemsTableCompanion(
        transactionId: Value(transactionId),
        isPurchased: const Value(1),
        updatedAt: Value(DateTime.now().toIso8601String()),
      ),
    );
  }

  /// Highest sort_order in use, so a new item lands at the bottom.
  Future<int> nextSortOrder(String listId) async {
    await _ensureSchema();
    final row = await db.customSelect(
      'SELECT COALESCE(MAX(sort_order), 0) AS m FROM bucket_list_items '
      'WHERE bucket_list_id = ?',
      variables: [Variable(listId)],
    ).getSingle();
    return row.read<int>('m') + 1;
  }

  // ── Tagged transactions ───────────────────────────────────────────────────

  /// Spend on this list grouped by the transactions' own categories.
  /// Income tagged to the list (a refund) nets off its category.
  Future<List<BucketListCategorySpend>> getCategorySpend(String listId) async {
    await _ensureSchema();
    final rows = await db.customSelect(
      '''
      SELECT
        t.category_id AS category_id,
        COALESCE(c.name, 'Uncategorised') AS category_name,
        SUM(CASE t.type
              WHEN 'EXPENSE' THEN  t.amount
              WHEN 'INCOME'  THEN -t.amount
              ELSE 0
            END) AS total
      FROM transactions t
      LEFT JOIN categories c ON c.category_id = t.category_id
      WHERE t.bucket_list_id = ?
        AND t.type IN ('EXPENSE', 'INCOME')
      GROUP BY t.category_id
      HAVING total != 0
      ORDER BY total DESC
      ''',
      variables: [Variable(listId)],
    ).get();
    return rows
        .map(
          (r) => BucketListCategorySpend(
            categoryId: r.read<String?>('category_id') ?? '',
            categoryName: r.read<String>('category_name'),
            total: r.read<int>('total'),
          ),
        )
        .toList();
  }

  Future<List<TransactionItem>> getTaggedTransactions(String listId) async {
    await _ensureSchema();
    final rows = await db.customSelect(
      'SELECT * FROM transactions WHERE bucket_list_id = ? '
      'ORDER BY transaction_date DESC, created_at DESC',
      variables: [Variable(listId)],
    ).get();
    return rows
        .map(
          (r) => TransactionItem(
            transactionId: r.read<String>('transaction_id'),
            transactionDate: r.read<String>('transaction_date'),
            type: r.read<String>('type'),
            categoryId: r.read<String?>('category_id'),
            subcategoryId: r.read<String?>('subcategory_id'),
            description: r.read<String?>('description'),
            amount: r.read<int>('amount'),
            periodCode: r.read<String>('period_code'),
            recurringId: r.read<String?>('recurring_id'),
            notes: r.read<String?>('notes'),
            createdAt: r.read<String>('created_at'),
            updatedAt: r.read<String>('updated_at'),
          ),
        )
        .toList();
  }

  /// Tags or untags an existing transaction. Used by the transaction form and
  /// by "add existing expense" on the detail screen.
  Future<void> tagTransaction(String transactionId, String? listId) async {
    await _ensureSchema();
    await db.customStatement(
      'UPDATE transactions SET bucket_list_id = ?, updated_at = ? '
      'WHERE transaction_id = ?',
      [listId, DateTime.now().toIso8601String(), transactionId],
    );
  }
}
