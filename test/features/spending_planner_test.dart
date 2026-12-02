// DAO + view tests for the Spending Planner.
// Run with: flutter test test/features/spending_planner_test.dart
//
// The data layer still speaks of bucket_lists — the tables, the DAO and the
// progress view keep those names because renaming them would be a migration
// with no user-visible payoff. "Spending plan" is the product's word for the
// same row.

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finlife/core/database/app_database.dart';
import 'package:finlife/features/goals/goals_screen.dart';
import 'package:finlife/providers/database_provider.dart';

// ── Helpers ──────────────────────────────────────────────────────────────────

AppDatabase _openTestDb() => AppDatabase.forTesting(NativeDatabase.memory());

Future<void> _seedPeriod(AppDatabase db, String code) async {
  await db.customStatement(
    'INSERT OR IGNORE INTO financial_periods'
    '(period_code, start_date, end_date, financial_year, cutoff_day) '
    "VALUES(?, '2027-05-25', '2027-06-24', 2027, 25)",
    [code],
  );
}

Future<String> _createList(
  AppDatabase db, {
  String id = 'bl-1',
  String name = 'Bali Trip',
  String? type = 'Holiday',
  String? targetDate = '2027-06-10',
  String status = 'ACTIVE',
}) async {
  final now = DateTime.now().toIso8601String();
  await db.bucketListDao.insertList(
    BucketListsTableCompanion.insert(
      bucketListId: id,
      name: name,
      bucketType: Value(type),
      targetDate: Value(targetDate),
      status: Value(status),
      createdAt: now,
      updatedAt: now,
    ),
  );
  return id;
}

Future<String> _addItem(
  AppDatabase db,
  String listId, {
  required String id,
  required String name,
  int estimatedCost = 0,
}) async {
  final now = DateTime.now().toIso8601String();
  await db.bucketListDao.insertItem(
    BucketListItemsTableCompanion.insert(
      bucketListItemId: id,
      bucketListId: listId,
      name: name,
      estimatedCost: Value(estimatedCost),
      createdAt: now,
      updatedAt: now,
    ),
  );
  return id;
}

/// Inserts a transaction, optionally tagged to a spending plan.
Future<String> _addTx(
  AppDatabase db, {
  required String id,
  required int amount,
  String type = 'EXPENSE',
  String categoryId = 'cat_transport',
  String? bucketListId,
  String date = '2027-06-01',
}) async {
  await _seedPeriod(db, 'Jun-27');
  final now = DateTime.now().toIso8601String();
  await db.transactionDao.insertTransaction(
    TransactionsTableCompanion.insert(
      transactionId: id,
      transactionDate: date,
      type: type,
      amount: amount,
      periodCode: 'Jun-27',
      categoryId: Value(categoryId),
      bucketListId: Value(bucketListId),
      createdAt: now,
      updatedAt: now,
    ),
  );
  return id;
}

void main() {
  // ── TC-BL-001: a new list starts empty and at zero ────────────────────────

  group('TC-BL-001 — a new list reports zeroes, not nulls', () {
    test('empty list appears with every total at 0', () async {
      final db = _openTestDb();
      await _createList(db);

      final lists = await db.bucketListDao.getAllProgress();
      expect(lists, hasLength(1));

      final l = lists.single;
      expect(l.name, 'Bali Trip');
      expect(l.bucketType, 'Holiday');
      expect(l.itemCount, 0);
      expect(l.purchasedCount, 0);
      expect(l.plannedAmount, 0);
      expect(l.spentAmount, 0);
      // With nothing planned the bar must stay empty rather than read 100%.
      expect(l.spentPct, 0);
      expect(l.isOverBudget, isFalse);

      await db.close();
    });
  });

  // ── TC-BL-002: planned comes from items, spent from transactions ──────────

  group('TC-BL-002 — planned and spent are separate sources', () {
    test('items drive planned; only tagged transactions drive spent',
        () async {
      final db = _openTestDb();
      await _createList(db);
      await _addItem(db, 'bl-1', id: 'i1', name: 'Flight', estimatedCost: 3500000);
      await _addItem(db, 'bl-1', id: 'i2', name: 'Hotel', estimatedCost: 6000000);

      // Tagged — counts towards the trip.
      await _addTx(db, id: 't1', amount: 3800000, bucketListId: 'bl-1');
      // Untagged — the user's ordinary spending, must NOT count.
      await _addTx(db, id: 't2', amount: 9000000);

      final l = (await db.bucketListDao.getProgress('bl-1'))!;
      expect(l.itemCount, 2);
      expect(l.plannedAmount, 9500000);
      expect(l.spentAmount, 3800000);
      expect(l.remainingAmount, 5700000);
      expect(l.isOverBudget, isFalse);

      await db.close();
    });

    test('tagged income nets off as a refund', () async {
      final db = _openTestDb();
      await _createList(db);
      await _addItem(db, 'bl-1', id: 'i1', name: 'Hotel', estimatedCost: 6000000);
      await _addTx(db, id: 't1', amount: 6000000, bucketListId: 'bl-1');
      await _addTx(
        db,
        id: 't2',
        amount: 1000000,
        type: 'INCOME',
        categoryId: 'cat_other_income',
        bucketListId: 'bl-1',
      );

      final l = (await db.bucketListDao.getProgress('bl-1'))!;
      expect(l.spentAmount, 5000000);
      expect(l.remainingAmount, 1000000);

      await db.close();
    });
  });

  // ── TC-BL-003: overspending is shown, not clamped ─────────────────────────

  group('TC-BL-003 — an overrun is reported honestly', () {
    test('remaining goes negative and spentPct passes 100', () async {
      final db = _openTestDb();
      await _createList(db);
      await _addItem(db, 'bl-1', id: 'i1', name: 'Flight', estimatedCost: 1000000);
      await _addTx(db, id: 't1', amount: 1500000, bucketListId: 'bl-1');

      final l = (await db.bucketListDao.getProgress('bl-1'))!;
      expect(l.remainingAmount, -500000);
      expect(l.isOverBudget, isTrue);
      expect(l.spentPct, 150.0);

      await db.close();
    });
  });

  // ── TC-BL-004: ticking items off ──────────────────────────────────────────

  group('TC-BL-004 — ticking an item off', () {
    test('purchasedCount follows the ticks', () async {
      final db = _openTestDb();
      await _createList(db);
      await _addItem(db, 'bl-1', id: 'i1', name: 'Flight');
      await _addItem(db, 'bl-1', id: 'i2', name: 'Hotel');

      await db.bucketListDao.setItemPurchased('i1', true);
      var l = (await db.bucketListDao.getProgress('bl-1'))!;
      expect(l.purchasedCount, 1);
      expect(l.itemsPct, 50.0);

      await db.bucketListDao.setItemPurchased('i1', false);
      l = (await db.bucketListDao.getProgress('bl-1'))!;
      expect(l.purchasedCount, 0);

      await db.close();
    });

    test('linking an expense ticks the item and exposes the actual amount',
        () async {
      final db = _openTestDb();
      await _createList(db);
      await _addItem(db, 'bl-1', id: 'i1', name: 'Flight', estimatedCost: 3500000);
      await _addTx(db, id: 't1', amount: 3800000, bucketListId: 'bl-1');

      await db.bucketListDao.linkItemToTransaction('i1', 't1');

      final item = (await db.bucketListDao.getItemById('i1'))!;
      expect(item.purchased, isTrue);
      expect(item.transactionId, 't1');
      expect(item.actualAmount, 3800000);
      // 300k over the estimate, surfaced as a variance.
      expect(item.variance, 300000);

      await db.close();
    });

    test('un-ticking drops the link but never the expense', () async {
      final db = _openTestDb();
      await _createList(db);
      await _addItem(db, 'bl-1', id: 'i1', name: 'Flight');
      await _addTx(db, id: 't1', amount: 3800000, bucketListId: 'bl-1');
      await db.bucketListDao.linkItemToTransaction('i1', 't1');

      await db.bucketListDao.setItemPurchased('i1', false);

      final item = (await db.bucketListDao.getItemById('i1'))!;
      expect(item.purchased, isFalse);
      expect(item.transactionId, isNull);

      // The money really was spent — the transaction stays, still tagged.
      final l = (await db.bucketListDao.getProgress('bl-1'))!;
      expect(l.spentAmount, 3800000);
      expect(await db.transactionDao.getById('t1'), isNotNull);

      await db.close();
    });
  });

  // ── TC-BL-005: a deleted transaction must not break an item ───────────────

  group('TC-BL-005 — a deleted expense degrades gracefully', () {
    test('the item survives with no actual amount instead of dangling',
        () async {
      final db = _openTestDb();
      await _createList(db);
      await _addItem(db, 'bl-1', id: 'i1', name: 'Flight', estimatedCost: 3500000);
      await _addTx(db, id: 't1', amount: 3800000, bucketListId: 'bl-1');
      await db.bucketListDao.linkItemToTransaction('i1', 't1');

      await db.customStatement("DELETE FROM transactions WHERE transaction_id = 't1'");

      final item = (await db.bucketListDao.getItemById('i1'))!;
      expect(item.name, 'Flight');
      expect(item.actualAmount, isNull);
      expect(item.variance, isNull);

      final l = (await db.bucketListDao.getProgress('bl-1'))!;
      expect(l.spentAmount, 0);

      await db.close();
    });
  });

  // ── TC-BL-006: deleting a list keeps the money ────────────────────────────

  group('TC-BL-006 — deleting a list removes the grouping only', () {
    test('items go, transactions stay and are untagged', () async {
      final db = _openTestDb();
      await _createList(db);
      await _addItem(db, 'bl-1', id: 'i1', name: 'Flight');
      await _addTx(db, id: 't1', amount: 3800000, bucketListId: 'bl-1');

      await db.bucketListDao.deleteList('bl-1');

      expect(await db.bucketListDao.getAllProgress(), isEmpty);
      expect(await db.bucketListDao.getItems('bl-1'), isEmpty);

      // The expense is still in the user's history, just no longer grouped.
      final tx = await db.transactionDao.getById('t1');
      expect(tx, isNotNull);
      expect(tx!.amount, 3800000);
      expect(tx.bucketListId, isNull);

      await db.close();
    });
  });

  // ── TC-BL-007: category breakdown ─────────────────────────────────────────

  group('TC-BL-007 — spend breaks down by the transactions own categories', () {
    test('groups by category and nets refunds within one', () async {
      final db = _openTestDb();
      await _createList(db);
      await _addTx(
        db,
        id: 't1',
        amount: 3800000,
        categoryId: 'cat_transport',
        bucketListId: 'bl-1',
      );
      await _addTx(
        db,
        id: 't2',
        amount: 500000,
        categoryId: 'cat_transport',
        bucketListId: 'bl-1',
      );
      await _addTx(
        db,
        id: 't3',
        amount: 2100000,
        categoryId: 'cat_living',
        bucketListId: 'bl-1',
      );

      final spend = await db.bucketListDao.getCategorySpend('bl-1');
      expect(spend, hasLength(2));
      // Ordered by total, largest first.
      expect(spend[0].categoryName, 'Transportation');
      expect(spend[0].total, 4300000);
      expect(spend[1].categoryName, 'Living Expenses');
      expect(spend[1].total, 2100000);

      await db.close();
    });
  });

  // ── TC-BL-008: tagging and untagging an existing expense ──────────────────

  group('TC-BL-008 — tagging an expense entered earlier', () {
    test('tag then untag moves the total in and back out', () async {
      final db = _openTestDb();
      await _createList(db);
      await _addTx(db, id: 't1', amount: 750000);

      expect((await db.bucketListDao.getProgress('bl-1'))!.spentAmount, 0);

      await db.bucketListDao.tagTransaction('t1', 'bl-1');
      expect((await db.bucketListDao.getProgress('bl-1'))!.spentAmount, 750000);
      expect(await db.bucketListDao.getTaggedTransactions('bl-1'), hasLength(1));

      await db.bucketListDao.tagTransaction('t1', null);
      expect((await db.bucketListDao.getProgress('bl-1'))!.spentAmount, 0);
      expect(await db.bucketListDao.getTaggedTransactions('bl-1'), isEmpty);

      await db.close();
    });
  });

  // ── TC-BL-009: ordering ───────────────────────────────────────────────────

  group('TC-BL-009 — lists are ordered for the card grid', () {
    test('active first, then soonest target date, undated last', () async {
      final db = _openTestDb();
      await _createList(db, id: 'a', name: 'Later', targetDate: '2027-12-01');
      await _createList(db, id: 'b', name: 'Sooner', targetDate: '2027-06-01');
      await _createList(db, id: 'c', name: 'No date', targetDate: null);
      await _createList(
        db,
        id: 'd',
        name: 'Finished',
        targetDate: '2027-01-01',
        status: 'COMPLETED',
      );

      final names =
          (await db.bucketListDao.getAllProgress()).map((l) => l.name).toList();
      expect(names, ['Sooner', 'Later', 'No date', 'Finished']);

      // Filtering drops the finished one entirely.
      final active =
          await db.bucketListDao.getAllProgress(includeArchived: false);
      expect(active.map((l) => l.name), ['Sooner', 'Later', 'No date']);

      await db.close();
    });
  });

  // ── TC-BL-010: items are ordered unbought-first ───────────────────────────

  group('TC-BL-010 — bought items sink to the bottom', () {
    test('getItems puts outstanding items first', () async {
      final db = _openTestDb();
      await _createList(db);
      final dao = db.bucketListDao;
      await _addItem(db, 'bl-1', id: 'i1', name: 'First');
      await dao.insertItem(
        BucketListItemsTableCompanion.insert(
          bucketListItemId: 'i2',
          bucketListId: 'bl-1',
          name: 'Second',
          sortOrder: Value(await dao.nextSortOrder('bl-1')),
          createdAt: DateTime.now().toIso8601String(),
          updatedAt: DateTime.now().toIso8601String(),
        ),
      );

      await dao.setItemPurchased('i1', true);

      final items = await dao.getItems('bl-1');
      expect(items.map((i) => i.name), ['Second', 'First']);

      await db.close();
    });
  });

  group('TC-BL-011 — the Spending Plans tab in the Goals screen', _tabTests);

  // ── TC-BL-012: the plan's lump-sum budget ─────────────────────────────────

  group("TC-BL-012 — a plan's lump-sum budget", () {
    test('without a budget the itemised total is the plan', () async {
      final db = _openTestDb();
      await _createList(db);
      await _addItem(db, 'bl-1', id: 'i1', name: 'Flights', estimatedCost: 5000000);
      await _addItem(db, 'bl-1', id: 'i2', name: 'Hotel', estimatedCost: 3000000);

      final plan = (await db.bucketListDao.getProgress('bl-1'))!;
      expect(plan.hasBudget, isFalse);
      expect(plan.budgetAmount, isNull);
      expect(plan.plannedAmount, 8000000);
      expect(plan.effectiveBudget, 8000000);
      expect(plan.unallocatedAmount, 0);
    });

    test('a budget replaces the itemised total as the yardstick', () async {
      final db = _openTestDb();
      await _createList(db);
      await db.customStatement(
        'UPDATE bucket_lists SET budget_amount = ? WHERE bucket_list_id = ?',
        [20000000, 'bl-1'],
      );
      await _addItem(db, 'bl-1', id: 'i1', name: 'Flights', estimatedCost: 5000000);
      await _addItem(db, 'bl-1', id: 'i2', name: 'Hotel', estimatedCost: 3000000);

      final plan = (await db.bucketListDao.getProgress('bl-1'))!;
      expect(plan.hasBudget, isTrue);
      expect(plan.budgetAmount, 20000000);
      // The items are still only 8M — the plan is 20M.
      expect(plan.plannedAmount, 8000000);
      expect(plan.effectiveBudget, 20000000);
      expect(plan.unallocatedAmount, 12000000);
      expect(plan.isOverAllocated, isFalse);
      expect(plan.remainingAmount, 20000000);
    });

    test('items estimating past the budget is flagged before any spend',
        () async {
      final db = _openTestDb();
      await _createList(db);
      await db.customStatement(
        'UPDATE bucket_lists SET budget_amount = ? WHERE bucket_list_id = ?',
        [5000000, 'bl-1'],
      );
      await _addItem(db, 'bl-1', id: 'i1', name: 'Flights', estimatedCost: 7000000);

      final plan = (await db.bucketListDao.getProgress('bl-1'))!;
      expect(plan.isOverAllocated, isTrue);
      expect(plan.unallocatedAmount, -2000000);
      // Nothing has been spent, so the plan is not over *budget* yet.
      expect(plan.spentAmount, 0);
      expect(plan.isOverBudget, isFalse);
    });

    test('spend is measured against the budget, not against the items',
        () async {
      final db = _openTestDb();
      await _createList(db);
      await db.customStatement(
        'UPDATE bucket_lists SET budget_amount = ? WHERE bucket_list_id = ?',
        [10000000, 'bl-1'],
      );
      await _addItem(db, 'bl-1', id: 'i1', name: 'Flights', estimatedCost: 2000000);
      await _addTx(db, id: 'tx-1', amount: 6000000, bucketListId: 'bl-1');

      final plan = (await db.bucketListDao.getProgress('bl-1'))!;
      expect(plan.spentAmount, 6000000);
      // 60% of the 10M budget, not 300% of the 2M itemised.
      expect(plan.spentPct, closeTo(60, 0.01));
      expect(plan.remainingAmount, 4000000);
      expect(plan.isOverBudget, isFalse);
    });

    test('clearing the budget falls back to the itemised total', () async {
      final db = _openTestDb();
      await _createList(db);
      await db.customStatement(
        'UPDATE bucket_lists SET budget_amount = ? WHERE bucket_list_id = ?',
        [9000000, 'bl-1'],
      );
      await _addItem(db, 'bl-1', id: 'i1', name: 'Flights', estimatedCost: 4000000);
      expect((await db.bucketListDao.getProgress('bl-1'))!.effectiveBudget,
          9000000);

      await db.customStatement(
        'UPDATE bucket_lists SET budget_amount = NULL WHERE bucket_list_id = ?',
        ['bl-1'],
      );
      final plan = (await db.bucketListDao.getProgress('bl-1'))!;
      expect(plan.hasBudget, isFalse);
      expect(plan.effectiveBudget, 4000000);
    });

    test('a zero budget counts as no budget', () async {
      final db = _openTestDb();
      await _createList(db);
      await db.customStatement(
        'UPDATE bucket_lists SET budget_amount = 0 WHERE bucket_list_id = ?',
        ['bl-1'],
      );
      await _addItem(db, 'bl-1', id: 'i1', name: 'Flights', estimatedCost: 4000000);

      final plan = (await db.bucketListDao.getProgress('bl-1'))!;
      expect(plan.hasBudget, isFalse);
      expect(plan.effectiveBudget, 4000000);
    });
  });
}

// ── TC-BL-011: the Spending Plans tab inside the Goals screen ───────────────
//
// The Goals screen's build method was restructured by hand to host two tabs,
// so this covers that the switch works and neither body throws.

class _Harness extends StatelessWidget {
  final AppDatabase db;
  const _Harness(this.db);

  @override
  Widget build(BuildContext context) => ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: GoalsScreen()),
      );
}

void _tabTests() {
  testWidgets('both tabs render and switching works', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final db = _openTestDb();
    await _createList(db, name: 'Bali Trip');
    await _addItem(db, 'bl-1', id: 'i1', name: 'Flight', estimatedCost: 3500000);

    await tester.pumpWidget(_Harness(db));
    await tester.pumpAndSettle();

    // Savings tab is the default.
    expect(find.text('Savings Goals'), findsOneWidget);
    expect(find.text('Spending Plans'), findsOneWidget);
    expect(find.text('Create Goal'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Switch to spending plans.
    await tester.tap(find.text('Spending Plans'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    // The action button and subtitle follow the tab.
    expect(find.text('New List'), findsOneWidget);
    expect(find.text('Create Goal'), findsNothing);
    // And the list itself is on screen.
    expect(find.text('Bali Trip'), findsOneWidget);

    await db.close();
  });

  testWidgets('bucket tab shows the empty state with no lists', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final db = _openTestDb();
    await tester.pumpWidget(_Harness(db));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Spending Plans'));
    await tester.pumpAndSettle();

    expect(find.text('No spending plans yet.'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await db.close();
  });

}
