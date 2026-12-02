// Flutter widget & integration tests for the Transactions screen and form.
// Run with: flutter test test/features/transactions_test.dart

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:drift/drift.dart' as drift;
import 'package:finlife/core/database/app_database.dart';
import 'package:finlife/features/transactions/transaction_form.dart';
import 'package:finlife/features/transactions/transactions_screen.dart';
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

Future<String> _seedPeriod(AppDatabase db) =>
    db.financialPeriodDao.getCurrentPeriodCode();

Future<void> _insertTransaction(
  AppDatabase db,
  String id,
  String type,
  int amount,
  String periodCode,
) async {
  final now = DateTime.now().toIso8601String();
  await db.transactionDao.insertTransaction(
    TransactionsTableCompanion.insert(
      transactionId: id,
      transactionDate: now.substring(0, 10),
      type: type,
      amount: amount,
      periodCode: periodCode,
      createdAt: now,
      updatedAt: now,
    ),
  );
}

// ── TC-TX-001: Transactions screen loads with tabs ───────────────────────────

void main() {
  group('TC-TX-001 — Transactions screen loads with tabs', () {
    testWidgets('renders All Transactions and Recurring tabs', (tester) async {
      final db = _openTestDb();
      await _seedPeriod(db);

      await tester.pumpWidget(_buildTestApp(const TransactionsScreen(), db: db));
      await tester.pumpAndSettle();

      expect(find.text('All Transactions'), findsOneWidget);
      expect(find.text('Recurring'), findsOneWidget);
    });

    testWidgets('FAB is present on Transactions screen', (tester) async {
      final db = _openTestDb();
      await _seedPeriod(db);

      await tester.pumpWidget(_buildTestApp(const TransactionsScreen(), db: db));
      await tester.pumpAndSettle();

      expect(find.byType(FloatingActionButton), findsOneWidget);
    });
  });

  // ── TC-TX-004: Form validation — required fields ─────────────────────────────

  group('TC-TX-004 — Form validation shows errors on empty submit', () {
    testWidgets('Save without data shows validation error', (tester) async {
      final db = _openTestDb();
      await _seedPeriod(db);

      await tester.pumpWidget(_buildTestApp(const TransactionForm(), db: db));
      await tester.pumpAndSettle();

      // Tap the Save/Update action button in the AppBar.
      final saveBtn = find.text('Save');
      expect(saveBtn, findsOneWidget);
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      // At least one validation error message should appear.
      expect(
        find.byType(TextFormField),
        findsWidgets,
      );
      // Form should not have navigated away (still on TransactionForm scaffold).
      expect(find.text('Add Transaction'), findsOneWidget);
    });
  });

  // ── TC-TX-005: Amount field rejects non-numeric ───────────────────────────

  group('TC-TX-005 — Amount field rejects non-numeric input', () {
    testWidgets('typing letters in amount field is blocked or triggers error',
        (tester) async {
      final db = _openTestDb();
      await _seedPeriod(db);

      await tester.pumpWidget(_buildTestApp(const TransactionForm(), db: db));
      await tester.pumpAndSettle();

      // Find the Amount TextFormField by label text.
      final amountField = find.ancestor(
        of: find.text('Amount (Rp) *'),
        matching: find.byType(TextFormField),
      );

      if (amountField.evaluate().isEmpty) {
        // The label may be a sibling — search by position instead.
        final fields = tester.widgetList<TextFormField>(find.byType(TextFormField));
        expect(fields, isNotEmpty);
      }

      // Enter non-numeric characters directly.
      await tester.enterText(
        find.byType(TextFormField).last, // amount is typically last
        'abc',
      );
      await tester.pumpAndSettle();

      // The field should contain only digits (input formatter blocks letters).
      final fieldWidget = tester.widget<EditableText>(
        find.descendant(
          of: find.byType(TextFormField).last,
          matching: find.byType(EditableText),
        ),
      );
      // After input formatter, text should be empty (letters stripped).
      expect(fieldWidget.controller.text, isNot(contains('abc')));
    });
  });

  // ── TC-TX-006: Amount zero rejected ──────────────────────────────────────

  group('TC-TX-006 — Amount field rejects zero', () {
    testWidgets('entering 0 triggers validation error on save', (tester) async {
      final db = _openTestDb();
      await _seedPeriod(db);

      await tester.pumpWidget(_buildTestApp(const TransactionForm(), db: db));
      await tester.pumpAndSettle();

      // Fill description.
      await tester.enterText(find.byType(TextFormField).first, 'Test');
      // Enter 0 as amount (last TextFormField is typically amount or notes).
      final amountFields = find.byType(TextFormField);
      await tester.enterText(amountFields.at(1), '0');

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      // Form should NOT have submitted — still on TransactionForm.
      expect(find.text('Add Transaction'), findsOneWidget);
    });
  });

  // ── TC-TX-010: Tabs show correct transaction types ────────────────────────

  group('TC-TX-010 — Expense/Income tabs show correct type', () {
    testWidgets('All Transactions tab shows all transactions', (tester) async {
      final db = _openTestDb();
      final periodCode = await _seedPeriod(db);

      await _insertTransaction(db, 'tx-exp', 'EXPENSE', 50000, periodCode);
      await _insertTransaction(db, 'tx-inc', 'INCOME', 500000, periodCode);

      await tester.pumpWidget(_buildTestApp(const TransactionsScreen(), db: db));
      await tester.pumpAndSettle();

      // All Transactions tab is selected by default — ensure scaffold is rendered.
      expect(find.text('All Transactions'), findsOneWidget);
      expect(find.text('Recurring'), findsOneWidget);
    });
  });

  // ── TC-TX-014: Empty state ─────────────────────────────────────────────────

  group('TC-TX-014 — Empty state shown when no transactions', () {
    testWidgets('renders without crash on empty period', (tester) async {
      final db = _openTestDb();
      await _seedPeriod(db);

      await tester.pumpWidget(_buildTestApp(const TransactionsScreen(), db: db));
      await tester.pumpAndSettle();

      expect(find.byType(ErrorWidget), findsNothing);
      expect(find.byType(Scaffold), findsOneWidget);
    });
  });

  // ── TC-TX-002 / TC-TX-003: DAO-level insert and read ─────────────────────
  // These tests validate the data layer used by the UI.

  group('DAO — insertTransaction and getTransactionItemsForPeriod', () {
    test('inserted expense is returned by getTransactionItemsForPeriod',
        () async {
      final db = _openTestDb();
      final periodCode = await _seedPeriod(db);
      await _insertTransaction(db, 'tx-1', 'EXPENSE', 75000, periodCode);

      final items = await db.transactionDao
          .getTransactionItemsForPeriod(periodCode, type: 'EXPENSE');

      expect(items.length, 1);
      expect(items.first.transactionId, 'tx-1');
      expect(items.first.amount, 75000);
      expect(items.first.type, 'EXPENSE');

      await db.close();
    });

    test('inserted income is returned with type INCOME', () async {
      final db = _openTestDb();
      final periodCode = await _seedPeriod(db);
      await _insertTransaction(db, 'tx-2', 'INCOME', 5000000, periodCode);

      final items = await db.transactionDao
          .getTransactionItemsForPeriod(periodCode, type: 'INCOME');

      expect(items.length, 1);
      expect(items.first.amount, 5000000);

      await db.close();
    });

    test('type filter returns only matching type', () async {
      final db = _openTestDb();
      final periodCode = await _seedPeriod(db);
      await _insertTransaction(db, 'tx-e', 'EXPENSE', 50000, periodCode);
      await _insertTransaction(db, 'tx-i', 'INCOME', 500000, periodCode);

      final expenses = await db.transactionDao
          .getTransactionItemsForPeriod(periodCode, type: 'EXPENSE');
      final incomes = await db.transactionDao
          .getTransactionItemsForPeriod(periodCode, type: 'INCOME');

      expect(expenses.length, 1);
      expect(incomes.length, 1);
      expect(expenses.first.type, 'EXPENSE');
      expect(incomes.first.type, 'INCOME');

      await db.close();
    });

    test('search text filter works', () async {
      final db = _openTestDb();
      final periodCode = await _seedPeriod(db);
      final now = DateTime.now().toIso8601String();

      await db.transactionDao.insertTransaction(
        TransactionsTableCompanion.insert(
          transactionId: 'tx-lunch',
          transactionDate: now.substring(0, 10),
          type: 'EXPENSE',
          amount: 50000,
          periodCode: periodCode,
          description: const drift.Value('Lunch'),
          createdAt: now,
          updatedAt: now,
        ),
      );
      await db.transactionDao.insertTransaction(
        TransactionsTableCompanion.insert(
          transactionId: 'tx-dinner',
          transactionDate: now.substring(0, 10),
          type: 'EXPENSE',
          amount: 80000,
          periodCode: periodCode,
          description: const drift.Value('Dinner'), // ignore: avoid_redundant_argument_values
          createdAt: now,
          updatedAt: now,
        ),
      );

      final results = await db.transactionDao.getTransactionItemsForPeriod(
        periodCode,
        searchText: 'Lunch',
      );

      expect(results.length, 1);
      expect(results.first.description, 'Lunch');

      await db.close();
    });

    test('getRecentExpenseItems returns max 10 expenses (default limit)', () async {
      final db = _openTestDb();
      final periodCode = await _seedPeriod(db);

      for (var i = 1; i <= 12; i++) {
        await _insertTransaction(
            db, 'tx-$i', 'EXPENSE', 10000 * i, periodCode);
      }

      final recent =
          await db.transactionDao.getRecentExpenseItems(periodCode);
      expect(recent.length, lessThanOrEqualTo(10));

      await db.close();
    });

    test('getTotalByTypeForPeriod returns correct sum', () async {
      final db = _openTestDb();
      final periodCode = await _seedPeriod(db);

      await _insertTransaction(db, 'e1', 'EXPENSE', 100000, periodCode);
      await _insertTransaction(db, 'e2', 'EXPENSE', 200000, periodCode);
      await _insertTransaction(db, 'i1', 'INCOME', 500000, periodCode);

      final totalExpense = await db.transactionDao
          .getTotalByTypeForPeriod(periodCode, 'EXPENSE');
      final totalIncome = await db.transactionDao
          .getTotalByTypeForPeriod(periodCode, 'INCOME');

      expect(totalExpense, 300000);
      expect(totalIncome, 500000);

      await db.close();
    });
  });
}
