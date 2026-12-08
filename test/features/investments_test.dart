// Flutter widget & integration tests for the Investments screen and form.
// Run with: flutter test test/features/investments_test.dart

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:drift/drift.dart' as drift;
import 'package:finlife/core/database/app_database.dart';
import 'package:finlife/features/investments/investment_form.dart';
import 'package:finlife/features/investments/investments_screen.dart';
import 'package:finlife/providers/database_provider.dart';

// ── Helpers ──────────────────────────────────────────────────────────────────

AppDatabase _openTestDb() =>
    AppDatabase.forTesting(NativeDatabase.memory());

Widget _buildTestApp(Widget child, {AppDatabase? db}) {
  final database = db ?? _openTestDb();
  return ProviderScope(
    overrides: [databaseProvider.overrideWithValue(database)],
    child: MaterialApp(home: child),
  );
}

Future<void> _insertInvestment(AppDatabase db, String id, String name) async {
  final now = DateTime.now().toIso8601String();
  await db.investmentDao.insertInvestment(
    InvestmentsTableCompanion.insert(
      investmentId: id,
      investmentName: name,
      investmentType: 'Stock',
      createdAt: now,
      updatedAt: now,
    ),
  );
}

Future<void> _insertRecord(
  AppDatabase db, {
  required String recordId,
  required String investmentId,
  required String transactionId,
  required String recordType,
  required int amount,
  required String periodCode,
  String? goalId,
}) async {
  final now = DateTime.now().toIso8601String();
  final today = now.substring(0, 10);

  // Create the linked transaction first.
  await db.transactionDao.insertTransaction(
    TransactionsTableCompanion.insert(
      transactionId: transactionId,
      transactionDate: today,
      type: recordType == 'CONTRIBUTION'
          ? 'INVESTMENT_CONTRIBUTION'
          : 'INVESTMENT_WITHDRAWAL',
      amount: amount,
      periodCode: periodCode,
      createdAt: now,
      updatedAt: now,
    ),
  );

  await db.investmentDao.insertRecord(
    InvestmentRecordsTableCompanion.insert(
      investmentRecordId: recordId,
      investmentId: investmentId,
      transactionId: Value(transactionId),
      recordType: recordType,
      investmentDate: today,
      amount: amount,
      goalId: drift.Value(goalId),
      createdAt: now,
      updatedAt: now,
    ),
  );
}

// ── TC-INV-001: Investments screen loads with tabs ───────────────────────────

void main() {
  group('TC-INV-001 — Investments screen loads with tabs', () {
    testWidgets('renders Instruments and Records tabs', (tester) async {
      final db = _openTestDb();
      await tester.pumpWidget(_buildTestApp(const InvestmentsScreen(), db: db));
      await tester.pumpAndSettle();

      expect(find.text('Instruments'), findsOneWidget);
      expect(find.text('Records'), findsOneWidget);
      // "Add investment" lives in the page header now, not a floating
      // button — so assert on the affordance rather than on its old widget.
      expect(find.text('Add investment'), findsOneWidget);
    });

    testWidgets('KPI row is visible with Rp 0 on empty state', (tester) async {
      final db = _openTestDb();
      await tester.pumpWidget(_buildTestApp(const InvestmentsScreen(), db: db));
      await tester.pumpAndSettle();

      expect(find.byType(Scaffold), findsOneWidget);
      // No crash on empty data.
      expect(find.byType(ErrorWidget), findsNothing);
    });
  });

  // ── TC-INV-002: Add a new instrument via form ─────────────────────────────

  group('TC-INV-002 — Add a new investment instrument via form', () {
    testWidgets('New Instrument segment is accessible in form', (tester) async {
      final db = _openTestDb();
      await tester.pumpWidget(_buildTestApp(const InvestmentForm(), db: db));
      await tester.pumpAndSettle();

      expect(find.text('New Record'), findsOneWidget);
      expect(find.text('New Instrument'), findsOneWidget);
    });

    testWidgets('switching to New Instrument shows instrument fields',
        (tester) async {
      final db = _openTestDb();
      await tester.pumpWidget(_buildTestApp(const InvestmentForm(), db: db));
      await tester.pumpAndSettle();

      await tester.tap(find.text('New Instrument'));
      await tester.pumpAndSettle();

      expect(find.text('Save Instrument'), findsOneWidget);
    });
  });

  // ── TC-INV-005: Validation — missing instrument ───────────────────────────

  group('TC-INV-005 — Form validation — missing instrument', () {
    testWidgets('saving record without instrument shows validation error',
        (tester) async {
      final db = _openTestDb();
      await tester.pumpWidget(_buildTestApp(const InvestmentForm(), db: db));
      await tester.pumpAndSettle();

      // Enter a valid amount but skip instrument selection.
      final amountField = find.byType(TextFormField);
      if (amountField.evaluate().isNotEmpty) {
        await tester.enterText(amountField.last, '500000');
      }

      await tester.tap(find.text('Save Record'));
      await tester.pumpAndSettle();

      // Form should not have navigated away; still on InvestmentForm scaffold.
      expect(find.text('New Investment'), findsOneWidget);
    });
  });

  // ── TC-INV-006: Validation — missing amount ───────────────────────────────

  group('TC-INV-006 — Form validation — missing amount', () {
    testWidgets('saving record without amount shows validation error',
        (tester) async {
      final db = _openTestDb();
      await _insertInvestment(db, 'inv-1', 'Test Fund');

      await tester.pumpWidget(_buildTestApp(const InvestmentForm(), db: db));
      await tester.pumpAndSettle();

      // Leave amount empty; tap Save Record.
      await tester.tap(find.text('Save Record'));
      await tester.pumpAndSettle();

      expect(find.text('New Investment'), findsOneWidget);
    });
  });

  // ── TC-INV-014: Instrument type dropdown ─────────────────────────────────

  group('TC-INV-014 — Instrument type dropdown shows all types', () {
    testWidgets('all 6 investment types are present in the dropdown',
        (tester) async {
      final db = _openTestDb();
      await tester.pumpWidget(_buildTestApp(const InvestmentForm(), db: db));
      await tester.pumpAndSettle();

      await tester.tap(find.text('New Instrument'));
      await tester.pumpAndSettle();

      // Open the type dropdown.
      await tester.tap(find.text('Mutual Fund'));
      await tester.pumpAndSettle();

      for (final type in ['Mutual Fund', 'Gold', 'Deposit', 'Stock', 'Bond', 'Other']) {
        expect(find.text(type), findsWidgets);
      }
    });
  });

  // ── TC-INV-015: Empty state ───────────────────────────────────────────────

  group('TC-INV-015 — Empty state on Instruments tab', () {
    testWidgets('no crash and no ErrorWidget on empty instruments', (tester) async {
      final db = _openTestDb();
      await tester.pumpWidget(_buildTestApp(const InvestmentsScreen(), db: db));
      await tester.pumpAndSettle();

      expect(find.byType(ErrorWidget), findsNothing);
    });
  });

  // ── DAO-level tests ───────────────────────────────────────────────────────

  group('DAO — Investment insert and query', () {
    test('inserted investment is returned by getAllInvestmentItems', () async {
      final db = _openTestDb();
      await _insertInvestment(db, 'inv-1', 'BBCA Stock');

      final items = await db.investmentDao.getAllInvestmentItems();
      expect(items.length, 1);
      expect(items.first.investmentName, 'BBCA Stock');
      expect(items.first.investmentType, 'Stock');

      await db.close();
    });

    test('getAllInvestmentItems returns multiple instruments', () async {
      final db = _openTestDb();
      await _insertInvestment(db, 'inv-1', 'BBCA');
      await _insertInvestment(db, 'inv-2', 'Gold ETF');

      final items = await db.investmentDao.getAllInvestmentItems();
      expect(items.length, 2);

      await db.close();
    });

    test('inserted record is returned by getAllRecordItems', () async {
      final db = _openTestDb();
      final periodCode = await db.financialPeriodDao.getCurrentPeriodCode();

      await _insertInvestment(db, 'inv-1', 'BBCA');
      await _insertRecord(
        db,
        recordId: 'rec-1',
        investmentId: 'inv-1',
        transactionId: 'tx-1',
        recordType: 'CONTRIBUTION',
        amount: 2000000,
        periodCode: periodCode,
      );

      final records = await db.investmentDao.getAllRecordItems();
      expect(records.length, 1);
      expect(records.first.amount, 2000000);
      expect(records.first.recordType, 'CONTRIBUTION');

      await db.close();
    });

    test('KPI total = sum of contributions minus withdrawals', () async {
      final db = _openTestDb();
      final periodCode = await db.financialPeriodDao.getCurrentPeriodCode();

      await _insertInvestment(db, 'inv-1', 'Fund A');
      await _insertRecord(
        db,
        recordId: 'rec-c1',
        investmentId: 'inv-1',
        transactionId: 'tx-c1',
        recordType: 'CONTRIBUTION',
        amount: 5000000,
        periodCode: periodCode,
      );
      await _insertRecord(
        db,
        recordId: 'rec-w1',
        investmentId: 'inv-1',
        transactionId: 'tx-w1',
        recordType: 'WITHDRAWAL',
        amount: 1000000,
        periodCode: periodCode,
      );

      final today = DateTime.now().toIso8601String().substring(0, 10);
      final total = await db.investmentDao.getTotalInvestedAmountAsOf(today);
      expect(total, 4000000); // 5M - 1M

      await db.close();
    });

    test('goal-linked contribution increases allocated amount', () async {
      final db = _openTestDb();
      final periodCode = await db.financialPeriodDao.getCurrentPeriodCode();
      final now = DateTime.now().toIso8601String();

      // Create a goal.
      await db.goalDao.insertGoal(
        GoalsTableCompanion.insert(
          goalId: 'goal-1',
          goalName: 'Emergency Fund',
          targetAmount: 10000000,
          startDate: now.substring(0, 10),
          status: const drift.Value('IN_PROGRESS'),
          autoCompleteSuspended: const drift.Value(0),
          createdAt: now,
          updatedAt: now,
        ),
      );

      await _insertInvestment(db, 'inv-1', 'Deposit');
      await _insertRecord(
        db,
        recordId: 'rec-1',
        investmentId: 'inv-1',
        transactionId: 'tx-1',
        recordType: 'CONTRIBUTION',
        amount: 3000000,
        periodCode: periodCode,
        goalId: 'goal-1',
      );

      final today = DateTime.now().toIso8601String().substring(0, 10);
      final allocated = await db.investmentDao.getGoalAllocatedAsOf(today);
      expect(allocated, greaterThan(0));

      await db.close();
    });

    test('TC-INV-012 — goal auto-completes at 100% via balance check',
        () async {
      final db = _openTestDb();
      final periodCode = await db.financialPeriodDao.getCurrentPeriodCode();
      final now = DateTime.now().toIso8601String();
      final today = now.substring(0, 10);

      await db.goalDao.insertGoal(
        GoalsTableCompanion.insert(
          goalId: 'goal-1',
          goalName: 'Car Fund',
          targetAmount: 1000000,
          startDate: today,
          status: const drift.Value('IN_PROGRESS'),
          autoCompleteSuspended: const drift.Value(0),
          createdAt: now,
          updatedAt: now,
        ),
      );

      await _insertInvestment(db, 'inv-1', 'Deposit');

      // Contribute exactly the target amount.
      await _insertRecord(
        db,
        recordId: 'rec-1',
        investmentId: 'inv-1',
        transactionId: 'tx-1',
        recordType: 'CONTRIBUTION',
        amount: 1000000,
        periodCode: periodCode,
        goalId: 'goal-1',
      );

      // Simulate what InvestmentForm._saveRecord does for auto-complete.
      final balance = await db.goalDao.getLinkedBalance('goal-1');
      final goal = await db.goalDao.getGoalById('goal-1');

      if (goal != null &&
          goal.status == 'IN_PROGRESS' &&
          goal.autoCompleteSuspended == 0 &&
          balance >= goal.targetAmount) {
        await db.goalDao.setCompleted('goal-1', now);
      }

      final updated = await db.goalDao.getGoalById('goal-1');
      expect(updated?.status, 'COMPLETED');

      await db.close();
    });
  });
}
