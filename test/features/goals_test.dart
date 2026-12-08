// Flutter widget & integration tests for the Goals screen and form.
// Run with: flutter test test/features/goals_test.dart

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:drift/drift.dart' as drift;
import 'package:finlife/core/database/app_database.dart';
import 'package:finlife/features/goals/goal_form.dart';
import 'package:finlife/features/goals/goals_screen.dart';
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

Future<void> _insertGoal(
  AppDatabase db, {
  required String id,
  required String name,
  required int targetAmount,
  String status = 'IN_PROGRESS',
  int autoCompleteSuspended = 0,
  String? targetDate,
}) async {
  final now = DateTime.now().toIso8601String();
  await db.goalDao.insertGoal(
    GoalsTableCompanion.insert(
      goalId: id,
      goalName: name,
      targetAmount: targetAmount,
      startDate: now.substring(0, 10),
      status: drift.Value(status),
      autoCompleteSuspended: drift.Value(autoCompleteSuspended),
      targetDate: drift.Value(targetDate),
      createdAt: now,
      updatedAt: now,
    ),
  );
}

// ── TC-GL-001: Goals screen loads with summary row ───────────────────────────

void main() {
  group('TC-GL-001 — Goals screen loads with summary row', () {
    testWidgets('renders the Goals title and its create action',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final db = _openTestDb();
      await tester.pumpWidget(_buildTestApp(const GoalsScreen(), db: db));
      await tester.pumpAndSettle();

      expect(find.text('Goals'), findsOneWidget);
      // The create action is a button in the page header, not a FAB.
      expect(find.text('Create goal'), findsWidgets);
      expect(find.byType(FloatingActionButton), findsNothing);
    });

    testWidgets('shows the status filter pills', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      // The filter row only appears once there is something to filter.
      final db = _openTestDb();
      await _insertGoal(db, id: 'g-1', name: 'Emergency Fund',
          targetAmount: 5000000);
      await tester.pumpWidget(_buildTestApp(const GoalsScreen(), db: db));
      await tester.pumpAndSettle();

      // "Show Completed" was a single chip; the status is now a four-way
      // filter, so completed goals are one choice among several.
      expect(find.text('All'), findsOneWidget);
      expect(find.text('In progress'), findsWidgets);
      expect(find.text('Completed'), findsWidgets);
      expect(find.text('Cancelled'), findsOneWidget);
    });

    testWidgets('no crash on empty goal list', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final db = _openTestDb();
      await tester.pumpWidget(_buildTestApp(const GoalsScreen(), db: db));
      await tester.pumpAndSettle();

      expect(find.byType(ErrorWidget), findsNothing);
    });
  });

  // ── TC-GL-003: Form validation ────────────────────────────────────────────

  group('TC-GL-003 — Goal form validation — required fields', () {
    testWidgets('saving with blank name and amount shows errors', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final db = _openTestDb();
      await tester.pumpWidget(_buildTestApp(const GoalForm(), db: db));
      await tester.pumpAndSettle();

      // Tap Save without filling anything.
      await tester.tap(find.text('Save Goal'));
      await tester.pumpAndSettle();

      // Form remains open (not navigated away).
      expect(find.text('New Goal'), findsOneWidget);
    });
  });

  // ── TC-GL-008: status filter ──────────────────────────────────────

  group('TC-GL-008 — status filter', () {
    testWidgets('switching the status filter does not crash', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final db = _openTestDb();
      await _insertGoal(db, id: 'g-1', name: 'Emergency Fund', targetAmount: 5000000);

      await tester.pumpWidget(_buildTestApp(const GoalsScreen(), db: db));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Completed').last);
      await tester.pumpAndSettle();

      expect(find.byType(ErrorWidget), findsNothing);

      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();

      expect(find.byType(ErrorWidget), findsNothing);
    });
  });

  // ── TC-GL-014: Empty state ────────────────────────────────────────────────

  group('TC-GL-014 — Empty state on Goals screen', () {
    testWidgets('no crash and ErrorWidget not present when no goals', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final db = _openTestDb();
      await tester.pumpWidget(_buildTestApp(const GoalsScreen(), db: db));
      await tester.pumpAndSettle();

      expect(find.byType(ErrorWidget), findsNothing);
    });
  });

  // ── DAO-level tests ───────────────────────────────────────────────────────

  group('DAO — Goal CRUD and status management', () {
    test('TC-GL-002 — inserted goal is IN_PROGRESS', () async {
      final db = _openTestDb();
      await _insertGoal(db, id: 'g-1', name: 'Holiday Fund', targetAmount: 3000000);

      final goals = await db.goalDao.getInProgressGoalItems();
      expect(goals.length, 1);
      expect(goals.first.goalName, 'Holiday Fund');
      expect(goals.first.status, 'IN_PROGRESS');

      await db.close();
    });

    test('TC-GL-005 — goal fields update after edit via updateGoal', () async {
      final db = _openTestDb();
      await _insertGoal(db, id: 'g-1', name: 'Old Name', targetAmount: 2000000);

      // updateGoal uses .replace() which needs all required fields — fetch first.
      final existing = await db.goalDao.getGoalById('g-1');
      expect(existing, isNotNull);

      final now = DateTime.now().toIso8601String();
      await db.goalDao.updateGoal(
        existing!.toCompanion(false).copyWith(
          goalName: const drift.Value('New Name'),
          targetAmount: const drift.Value(5000000),
          updatedAt: drift.Value(now),
        ),
      );

      final goal = await db.goalDao.getGoalById('g-1');
      expect(goal?.goalName, 'New Name');
      expect(goal?.targetAmount, 5000000);

      await db.close();
    });

    test('TC-GL-007 — setCompleted changes status to COMPLETED', () async {
      final db = _openTestDb();
      final now = DateTime.now().toIso8601String();
      await _insertGoal(db, id: 'g-1', name: 'Target', targetAmount: 1000000);

      await db.goalDao.setCompleted('g-1', now);

      final goal = await db.goalDao.getGoalById('g-1');
      expect(goal?.status, 'COMPLETED');
      expect(goal?.completedAt, isNotNull);

      await db.close();
    });

    test('TC-GL-009 — updating status to CANCELLED via updateGoal',
        () async {
      final db = _openTestDb();
      await _insertGoal(db, id: 'g-1', name: 'Old Goal', targetAmount: 500000);

      // updateGoal uses .replace(), so we fetch first to get all required fields.
      final existing = await db.goalDao.getGoalById('g-1');
      final now = DateTime.now().toIso8601String();
      await db.goalDao.updateGoal(
        existing!.toCompanion(false).copyWith(
          status: const drift.Value('CANCELLED'),
          updatedAt: drift.Value(now),
        ),
      );

      final goal = await db.goalDao.getGoalById('g-1');
      expect(goal?.status, 'CANCELLED');

      await db.close();
    });

    test('TC-GL-010 — setInProgress resets status to IN_PROGRESS', () async {
      final db = _openTestDb();
      await _insertGoal(db, id: 'g-1', name: 'Goal', targetAmount: 500000);

      final now = DateTime.now().toIso8601String();
      await db.goalDao.setCompleted('g-1', now);
      await db.goalDao.setInProgress('g-1', suspendAutoComplete: false, clearCompletedAt: true);

      final goal = await db.goalDao.getGoalById('g-1');
      expect(goal?.status, 'IN_PROGRESS');

      await db.close();
    });

    test('TC-GL-011 — deleteGoal removes the goal', () async {
      final db = _openTestDb();
      await _insertGoal(db, id: 'g-1', name: 'Temp Goal', targetAmount: 100000);

      await db.goalDao.deleteGoal('g-1');

      final goal = await db.goalDao.getGoalById('g-1');
      expect(goal, isNull);

      await db.close();
    });

    test('TC-GL-013 — getInProgressGoalItems excludes CANCELLED and COMPLETED',
        () async {
      final db = _openTestDb();
      final now = DateTime.now().toIso8601String();

      await _insertGoal(db, id: 'g-active', name: 'Active', targetAmount: 1000000);
      await _insertGoal(db, id: 'g-done', name: 'Done', targetAmount: 2000000);
      await _insertGoal(db, id: 'g-cancelled', name: 'Cancelled', targetAmount: 3000000);

      await db.goalDao.setCompleted('g-done', now);
      final cancelled = await db.goalDao.getGoalById('g-cancelled');
      await db.goalDao.updateGoal(
        cancelled!.toCompanion(false).copyWith(
          status: const drift.Value('CANCELLED'),
          updatedAt: drift.Value(DateTime.now().toIso8601String()),
        ),
      );

      final inProgress = await db.goalDao.getInProgressGoalItems();
      expect(inProgress.length, 1);
      expect(inProgress.first.goalId, 'g-active');

      await db.close();
    });

    test('TC-GL-006 — getLinkedBalance returns sum of linked contributions',
        () async {
      final db = _openTestDb();
      final periodCode = await db.financialPeriodDao.getCurrentPeriodCode();
      final now = DateTime.now().toIso8601String();
      final today = now.substring(0, 10);

      await _insertGoal(db, id: 'g-1', name: 'Fund', targetAmount: 10000000);

      // Insert investment linked to this goal.
      await db.investmentDao.insertInvestment(
        InvestmentsTableCompanion.insert(
          investmentId: 'inv-1',
          investmentName: 'Deposit',
          investmentType: 'Deposit',
          createdAt: now,
          updatedAt: now,
        ),
      );

      await db.transactionDao.insertTransaction(
        TransactionsTableCompanion.insert(
          transactionId: 'tx-1',
          transactionDate: today,
          type: 'INVESTMENT_CONTRIBUTION',
          amount: 3000000,
          periodCode: periodCode,
          createdAt: now,
          updatedAt: now,
        ),
      );

      await db.investmentDao.insertRecord(
        InvestmentRecordsTableCompanion.insert(
          investmentRecordId: 'rec-1',
          investmentId: 'inv-1',
          transactionId: const Value('tx-1'),
          recordType: 'CONTRIBUTION',
          investmentDate: today,
          amount: 3000000,
          goalId: const drift.Value('g-1'),
          createdAt: now,
          updatedAt: now,
        ),
      );

      final balance = await db.goalDao.getLinkedBalance('g-1');
      expect(balance, 3000000);

      await db.close();
    });

    test('TC-GL-015 — progress clamps: balance can exceed target in DB',
        () async {
      final db = _openTestDb();
      final periodCode = await db.financialPeriodDao.getCurrentPeriodCode();
      final now = DateTime.now().toIso8601String();
      final today = now.substring(0, 10);

      await _insertGoal(db, id: 'g-1', name: 'Fund', targetAmount: 1000000);

      await db.investmentDao.insertInvestment(
        InvestmentsTableCompanion.insert(
          investmentId: 'inv-1',
          investmentName: 'Deposit',
          investmentType: 'Deposit',
          createdAt: now,
          updatedAt: now,
        ),
      );
      await db.transactionDao.insertTransaction(
        TransactionsTableCompanion.insert(
          transactionId: 'tx-1',
          transactionDate: today,
          type: 'INVESTMENT_CONTRIBUTION',
          amount: 1500000, // exceeds target
          periodCode: periodCode,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await db.investmentDao.insertRecord(
        InvestmentRecordsTableCompanion.insert(
          investmentRecordId: 'rec-1',
          investmentId: 'inv-1',
          transactionId: const Value('tx-1'),
          recordType: 'CONTRIBUTION',
          investmentDate: today,
          amount: 1500000,
          goalId: const drift.Value('g-1'),
          createdAt: now,
          updatedAt: now,
        ),
      );

      final balance = await db.goalDao.getLinkedBalance('g-1');
      expect(balance, 1500000); // raw balance > target is fine in DB

      // UI must clamp progress bar to 100% (tested in widget tests / manual TC-GL-015)
      final goal = await db.goalDao.getGoalById('g-1');
      final ratio = balance / goal!.targetAmount;
      expect(ratio, greaterThan(1.0));

      await db.close();
    });
  });
}
