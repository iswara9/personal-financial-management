// The income / expense breakdown behind the Transactions KPI cards.
// Run with: flutter test test/features/flow_breakdown_test.dart

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finlife/core/database/app_database.dart';
import 'package:finlife/core/widgets/app_ui.dart';
import 'package:finlife/features/transactions/flow_breakdown_sheet.dart';
import 'package:finlife/features/transactions/transactions_screen.dart';
import 'package:finlife/providers/database_provider.dart';

AppDatabase _openTestDb() => AppDatabase.forTesting(NativeDatabase.memory());

Future<void> _tx(
  AppDatabase db,
  String id,
  String type,
  int amount,
  String periodCode, {
  String? categoryId,
}) async {
  const now = '2026-12-01T00:00:00.000';
  await db.transactionDao.insertTransaction(
    TransactionsTableCompanion.insert(
      transactionId: id,
      transactionDate: '2026-12-01',
      type: type,
      amount: amount,
      periodCode: periodCode,
      categoryId: Value(categoryId),
      createdAt: now,
      updatedAt: now,
    ),
  );
}

void main() {
  late AppDatabase db;
  late String period;

  setUp(() async {
    db = _openTestDb();
    period = await db.financialPeriodDao.getCurrentPeriodCode();
  });

  tearDown(() async => db.close());

  group('getFlowBreakdown', () {
    test('groups by type and category, largest first', () async {
      await _tx(db, 't1', 'INCOME', 5000000, period, categoryId: 'cat_salary');
      await _tx(db, 't2', 'INCOME', 1000000, period, categoryId: 'cat_salary');
      await _tx(db, 't3', 'EXPENSE', 300000, period, categoryId: 'cat_food');

      final rows = await db.transactionDao.getFlowBreakdown(periodCode: period);

      final salary = rows.singleWhere((r) => r.type == 'INCOME');
      expect(salary.categoryName, 'Salary');
      expect(salary.total, 6000000); // the two entries add up
      expect(salary.count, 2);

      final food = rows.singleWhere((r) => r.type == 'EXPENSE');
      expect(food.total, 300000);
      expect(food.count, 1);

      // Largest first.
      expect(rows.first.total, greaterThanOrEqualTo(rows.last.total));
    });

    test('labels an investment move by its instrument', () async {
      await db.customStatement(
        'INSERT INTO investments(investment_id, investment_name, '
        'investment_type, created_at, updated_at) '
        "VALUES('inv-1','Reksa Dana','Mutual Fund','now','now')",
      );
      await _tx(db, 't1', 'INVESTMENT_CONTRIBUTION', 2000000, period);
      await db.investmentDao.insertRecord(
        InvestmentRecordsTableCompanion.insert(
          investmentRecordId: 'rec-1',
          investmentId: 'inv-1',
          transactionId: const Value('t1'),
          recordType: 'CONTRIBUTION',
          investmentDate: '2026-12-01',
          amount: 2000000,
          createdAt: 'now',
          updatedAt: 'now',
        ),
      );

      final rows = await db.transactionDao.getFlowBreakdown(periodCode: period);
      final row = rows.singleWhere(
        (r) => r.type == 'INVESTMENT_CONTRIBUTION',
      );
      expect(row.categoryName, 'Reksa Dana');
      expect(row.total, 2000000);
    });

    test('a transaction with no category is not dropped', () async {
      await _tx(db, 't1', 'EXPENSE', 50000, period);

      final rows = await db.transactionDao.getFlowBreakdown(periodCode: period);
      expect(rows.single.categoryName, '(uncategorised)');
      expect(rows.single.total, 50000);
    });

    test('the breakdown accounts for the whole of each KPI card', () async {
      // This is the mismatch the sheet exists to explain: the income card is
      // INCOME plus investment withdrawals, so a list filtered to "Income"
      // alone totals less than the card does.
      await _tx(db, 't1', 'INCOME', 5000000, period, categoryId: 'cat_salary');
      await _tx(db, 't2', 'INVESTMENT_WITHDRAWAL', 2000000, period);
      await _tx(db, 't3', 'EXPENSE', 800000, period, categoryId: 'cat_food');
      await _tx(db, 't4', 'INVESTMENT_CONTRIBUTION', 1000000, period);

      final rows = await db.transactionDao.getFlowBreakdown(periodCode: period);

      int sumOf(Iterable<String> types) => rows
          .where((r) => types.contains(r.type))
          .fold<int>(0, (sum, r) => sum + r.total);

      final cardIncome =
          await db.transactionDao.getTotalByTypeForPeriod(period, 'INCOME') +
              await db.transactionDao
                  .getTotalByTypeForPeriod(period, 'INVESTMENT_WITHDRAWAL');
      final cardExpense =
          await db.transactionDao.getTotalByTypeForPeriod(period, 'EXPENSE') +
              await db.transactionDao
                  .getTotalByTypeForPeriod(period, 'INVESTMENT_CONTRIBUTION');

      expect(sumOf(FlowDirection.moneyIn.types.keys), cardIncome);
      expect(sumOf(FlowDirection.moneyOut.types.keys), cardExpense);
      // And the part the "Income" filter would show is only some of it.
      expect(sumOf(const ['INCOME']), lessThan(cardIncome));
    });
  });

  group('the sheet', () {
    testWidgets('opens from the income card and names both groups',
        (tester) async {
      tester.view.physicalSize = const Size(1400, 2200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      // Two salary entries, so its count differs from the withdrawal's and
      // the position assertions below can tell the two rows apart.
      await _tx(db, 't1', 'INCOME', 5000000, period, categoryId: 'cat_salary');
      await _tx(db, 't2', 'INCOME', 3000000, period, categoryId: 'cat_salary');
      await _tx(db, 't3', 'INCOME', 1000000, period,
          categoryId: 'cat_other_income');
      await _tx(db, 't4', 'INVESTMENT_WITHDRAWAL', 2000000, period);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: const MaterialApp(home: TransactionsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.ancestor(
          of: find.text('Total income'),
          matching: find.byType(StatTile),
        ),
      );
      await tester.pumpAndSettle();

      // Scoped to the sheet: "Income" also labels the type filter behind it,
      // and "Salary" is on the transaction row underneath.
      final sheet = find.byType(FlowBreakdownSheet);
      Finder inSheet(String text) =>
          find.descendant(of: sheet, matching: find.text(text));

      expect(inSheet('Income'), findsOneWidget);
      expect(inSheet('Investment withdrawals'), findsOneWidget);
      expect(inSheet('Salary'), findsOneWidget);
      // The card's figure, both groups together.
      expect(inSheet('Rp 11.000.000'), findsOneWidget);

      // The entry count belongs to the name, not to the amount: against the
      // figure it reads as a multiplication ("1 × Rp 5.000.000").
      final label = tester.getRect(inSheet('Salary'));
      final count = tester.getRect(inSheet('2×'));
      final amount = tester.getRect(inSheet('Rp 8.000.000'));
      expect(count.left - label.right, lessThan(amount.left - count.right));
    });
  });
}
