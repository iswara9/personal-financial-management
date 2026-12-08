// Flutter widget & integration tests for the Dashboard screen.
// Run with: flutter test test/features/dashboard_test.dart
//
// Uses an in-memory Drift database so no real storage is touched.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finlife/core/database/app_database.dart';
import 'package:finlife/features/dashboard/dashboard_screen.dart';
import 'package:finlife/providers/database_provider.dart';

// ── Helpers ──────────────────────────────────────────────────────────────────

AppDatabase _openTestDb() =>
    AppDatabase.forTesting(NativeDatabase.memory());

Widget _buildTestApp(Widget child, {AppDatabase? db}) {
  final database = db ?? _openTestDb();
  return ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(database),
    ],
    child: MaterialApp(home: child),
  );
}

// Seeds minimal settings row (the app needs at least cutoff_day in settings).
Future<void> _seedSettings(AppDatabase db) async {
  // AppDatabase.onCreate already seeds settings — just ensure the period exists.
  await db.financialPeriodDao.getCurrentPeriodCode();
}

// ── TC-DB-001: Dashboard loads on first launch ───────────────────────────────

void main() {
  group('TC-DB-001 — Dashboard loads successfully on first launch', () {
    testWidgets('renders the page header', (tester) async {
      final db = _openTestDb();
      await _seedSettings(db);

      await tester.pumpWidget(_buildTestApp(const DashboardScreen(), db: db));
      await tester.pumpAndSettle();

      // The wordmark lives in the app shell's sidebar now, not on the
      // page; the page opens with a greeting and its standing subtitle.
      expect(
        find.text('Small steps today. A more confident tomorrow.'),
        findsOneWidget,
      );
    });

    testWidgets('renders Monthly / Yearly toggle', (tester) async {
      final db = _openTestDb();
      await tester.pumpWidget(_buildTestApp(const DashboardScreen(), db: db));
      await tester.pumpAndSettle();

      expect(find.text('Monthly'), findsOneWidget);
      expect(find.text('Yearly'), findsOneWidget);
    });

    testWidgets('shows no-crash empty state when database is empty',
        (tester) async {
      final db = _openTestDb();
      await tester.pumpWidget(_buildTestApp(const DashboardScreen(), db: db));
      await tester.pumpAndSettle();

      // Should not throw; just check the widget tree rendered.
      expect(find.byType(Scaffold), findsOneWidget);
    });
  });

  // ── TC-DB-002: Monthly / Yearly toggle ──────────────────────────────────────

  group('TC-DB-002 — Monthly / Yearly toggle switches view', () {
    testWidgets('tapping Yearly does not crash', (tester) async {
      final db = _openTestDb();
      await tester.pumpWidget(_buildTestApp(const DashboardScreen(), db: db));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Yearly'));
      await tester.pumpAndSettle();

      // No crash — Scaffold still present.
      expect(find.byType(Scaffold), findsOneWidget);
      // Toggle reflects new selection.
      // Scoped to the toggle that owns the "Yearly" label: the Trend card
      // carries a SegmentedButton<bool> of its own.
      final segmentedBtn = tester.widget<SegmentedButton<bool>>(
        find
            .ancestor(
              of: find.text('Yearly'),
              matching: find.byType(SegmentedButton<bool>),
            )
            .first,
      );
      expect(segmentedBtn.selected, contains(true));
    });

    testWidgets('tapping Monthly after Yearly reverts toggle', (tester) async {
      final db = _openTestDb();
      await tester.pumpWidget(_buildTestApp(const DashboardScreen(), db: db));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Yearly'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Monthly'));
      await tester.pumpAndSettle();

      final segmentedBtn = tester.widget<SegmentedButton<bool>>(
        find
            .ancestor(
              of: find.text('Yearly'),
              matching: find.byType(SegmentedButton<bool>),
            )
            .first,
      );
      expect(segmentedBtn.selected, contains(false));
    });
  });

  // ── TC-DB-004: KPI tiles update after transactions ──────────────────────────

  group('TC-DB-004 — KPI tiles display correct values after transactions', () {
    testWidgets('income and expense are reflected in the period KPIs',
        (tester) async {
      final db = _openTestDb();

      // Seed the current period.
      final periodCode = await db.financialPeriodDao.getCurrentPeriodCode();

      final now = DateTime.now().toIso8601String();
      final today = now.substring(0, 10);

      // Insert income and expense transactions directly via the DAO.
      await db.transactionDao.insertTransaction(
        TransactionsTableCompanion.insert(
          transactionId: 'tx-income-1',
          transactionDate: today,
          type: 'INCOME',
          amount: 5000000,
          periodCode: periodCode,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await db.transactionDao.insertTransaction(
        TransactionsTableCompanion.insert(
          transactionId: 'tx-expense-1',
          transactionDate: today,
          type: 'EXPENSE',
          amount: 1500000,
          periodCode: periodCode,
          createdAt: now,
          updatedAt: now,
        ),
      );

      await tester.pumpWidget(_buildTestApp(const DashboardScreen(), db: db));
      await tester.pumpAndSettle();

      // KPI tiles should contain formatted amounts.
      expect(find.textContaining('5.000.000'), findsWidgets);
      expect(find.textContaining('1.500.000'), findsWidgets);
    });
  });

  // ── TC-DB-012: Empty state — no crash ────────────────────────────────────────

  group('TC-DB-012 — Dashboard handles empty state gracefully', () {
    testWidgets('no NPE or blank screen on fresh database', (tester) async {
      final db = _openTestDb();
      await tester.pumpWidget(_buildTestApp(const DashboardScreen(), db: db));
      await tester.pumpAndSettle();

      // No ErrorWidget should be in the tree.
      expect(find.byType(ErrorWidget), findsNothing);
    });
  });

  // ── TC-DB-011 — Savings rate when income is 0 (edge case) ───────────────────

  group('TC-DB-011 — Savings rate shows 0% when income is 0', () {
    testWidgets('expense-only period renders without NaN or crash',
        (tester) async {
      final db = _openTestDb();
      final periodCode = await db.financialPeriodDao.getCurrentPeriodCode();
      final now = DateTime.now().toIso8601String();

      await db.transactionDao.insertTransaction(
        TransactionsTableCompanion.insert(
          transactionId: 'tx-exp-only',
          transactionDate: now.substring(0, 10),
          type: 'EXPENSE',
          amount: 200000,
          periodCode: periodCode,
          createdAt: now,
          updatedAt: now,
        ),
      );

      await tester.pumpWidget(_buildTestApp(const DashboardScreen(), db: db));
      await tester.pumpAndSettle();

      // No crash.
      expect(find.byType(Scaffold), findsOneWidget);
      // NaN must not appear in the UI.
      expect(find.textContaining('NaN'), findsNothing);
    });
  });
}
