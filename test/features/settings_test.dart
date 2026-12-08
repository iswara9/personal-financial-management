// Flutter widget & integration tests for the Settings screen.
// Run with: flutter test test/features/settings_test.dart

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finlife/core/database/app_database.dart';
import 'package:finlife/features/settings/settings_screen.dart';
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

/// Brings the Claude API key row into view.
///
/// The Settings list is long and lazily built, so a row this far down is not
/// in the widget tree until it is scrolled to — a finder alone reports it
/// missing even when the screen is correct.
Future<void> _scrollToApiKeyRow(WidgetTester tester) async {
  await tester.dragUntilVisible(
    find.byKey(const Key('settings-api-key')),
    find.byType(ListView),
    const Offset(0, -200),
  );
  await tester.pumpAndSettle();
}

// ── TC-ST-001: Settings screen loads ─────────────────────────────────────────

void main() {
  group('TC-ST-001 — Settings screen loads successfully', () {
    testWidgets('renders Settings AppBar', (tester) async {
      final db = _openTestDb();
      await tester.pumpWidget(_buildTestApp(const SettingsScreen(), db: db));
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('shows Cut-off Day row', (tester) async {
      final db = _openTestDb();
      await tester.pumpWidget(_buildTestApp(const SettingsScreen(), db: db));
      await tester.pumpAndSettle();

      expect(find.text('Cut-off day'), findsOneWidget);
    });

    testWidgets('shows Opening Cash Balance row', (tester) async {
      final db = _openTestDb();
      await tester.pumpWidget(_buildTestApp(const SettingsScreen(), db: db));
      await tester.pumpAndSettle();

      expect(find.text('Opening cash balance'), findsOneWidget);
    });

    testWidgets('no crash or ErrorWidget on fresh database', (tester) async {
      final db = _openTestDb();
      await tester.pumpWidget(_buildTestApp(const SettingsScreen(), db: db));
      await tester.pumpAndSettle();

      expect(find.byType(ErrorWidget), findsNothing);
    });
  });

  // ── TC-ST-002: Cutoff day dialog opens ────────────────────────────────────

  group('TC-ST-002 — Cut-off Day dialog opens on tap', () {
    testWidgets('tapping Cut-off Day row opens a dialog', (tester) async {
      final db = _openTestDb();
      await tester.pumpWidget(_buildTestApp(const SettingsScreen(), db: db));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cut-off day'));
      await tester.pumpAndSettle();

      // A dialog should appear — look for typical dialog actions or a text input.
      expect(
        find.byType(AlertDialog).evaluate().isNotEmpty ||
            find.byType(Dialog).evaluate().isNotEmpty,
        isTrue,
      );
    });
  });

  // ── TC-ST-005: Opening Cash Balance dialog opens ──────────────────────────

  group('TC-ST-005 — Opening Cash Balance dialog opens on tap', () {
    testWidgets('tapping Opening Cash Balance row opens a dialog', (tester) async {
      final db = _openTestDb();
      await tester.pumpWidget(_buildTestApp(const SettingsScreen(), db: db));
      await tester.pumpAndSettle();

      // The two-column layout stacks at the test window's width, so this
      // row now sits below the fold and has to be scrolled to before it
      // can be tapped.
      await tester.ensureVisible(find.text('Opening cash balance'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Opening cash balance'));
      await tester.pumpAndSettle();

      expect(
        find.byType(AlertDialog).evaluate().isNotEmpty ||
            find.byType(Dialog).evaluate().isNotEmpty,
        isTrue,
      );
    });
  });

  // ── TC-ST-012: Default state ───────────────────────────────────────────────

  group('TC-ST-012 — Settings screen handles default (fresh) state', () {
    testWidgets('renders without null pointer on fresh install', (tester) async {
      final db = _openTestDb();
      await tester.pumpWidget(_buildTestApp(const SettingsScreen(), db: db));
      await tester.pumpAndSettle();

      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.byType(ErrorWidget), findsNothing);
    });
  });

  // ── DAO-level tests ───────────────────────────────────────────────────────

  // ── TC-ST-013: Claude API key row ────────────────────────────────────────
  // The key is the one secret FinLife holds, and the repository is public, so
  // what matters here is that it lives in the database, that the screen shows
  // only its tail, and that removing it leaves nothing behind.

  group('TC-ST-013 — Claude API key row', () {
    testWidgets('says the key is not set on a fresh install', (tester) async {
      final db = _openTestDb();
      await tester.pumpWidget(_buildTestApp(const SettingsScreen(), db: db));
      await tester.pumpAndSettle();
      await _scrollToApiKeyRow(tester);

      expect(find.text('Claude API key'), findsOneWidget);
      expect(find.textContaining('Not set'), findsOneWidget);
    });

    testWidgets('shows only the last four characters of a stored key',
        (tester) async {
      final db = _openTestDb();
      await db.settingsDao.setAnthropicApiKey('sk-ant-api03-secret-tail9xyz');
      await tester.pumpWidget(_buildTestApp(const SettingsScreen(), db: db));
      await tester.pumpAndSettle();
      await _scrollToApiKeyRow(tester);

      expect(find.textContaining('…9xyz'), findsOneWidget);
      // The rest of the key must not be anywhere on screen.
      expect(find.textContaining('sk-ant'), findsNothing);
      expect(find.textContaining('secret'), findsNothing);
    });

    testWidgets('the dialog starts empty rather than printing the key',
        (tester) async {
      final db = _openTestDb();
      await db.settingsDao.setAnthropicApiKey('sk-ant-api03-donotshow1234');
      await tester.pumpWidget(_buildTestApp(const SettingsScreen(), db: db));
      await tester.pumpAndSettle();
      await _scrollToApiKeyRow(tester);

      await tester.tap(find.byKey(const Key('settings-api-key')));
      await tester.pumpAndSettle();

      expect(find.text('Replace key'), findsOneWidget);
      expect(find.text('Remove'), findsOneWidget);
      final field = tester.widget<TextField>(
          find.byKey(const Key('settings-api-key-field')));
      expect(field.controller?.text, isEmpty);
      // Obscured, because this gets typed where other people can see.
      expect(field.obscureText, isTrue);
    });

    testWidgets('saving stores the key and updates the row', (tester) async {
      final db = _openTestDb();
      await tester.pumpWidget(_buildTestApp(const SettingsScreen(), db: db));
      await tester.pumpAndSettle();
      await _scrollToApiKeyRow(tester);

      await tester.tap(find.byKey(const Key('settings-api-key')));
      await tester.pumpAndSettle();
      await tester.enterText(
          find.byKey(const Key('settings-api-key-field')), 'sk-ant-test-abcd');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(await db.settingsDao.getAnthropicApiKey(), 'sk-ant-test-abcd');
      // Closing the dialog can leave the row at the edge of the viewport.
      await _scrollToApiKeyRow(tester);
      expect(find.textContaining('…abcd'), findsOneWidget);
    });

    testWidgets('removing clears it from the database and the row',
        (tester) async {
      final db = _openTestDb();
      await db.settingsDao.setAnthropicApiKey('sk-ant-test-wxyz');
      await tester.pumpWidget(_buildTestApp(const SettingsScreen(), db: db));
      await tester.pumpAndSettle();
      await _scrollToApiKeyRow(tester);

      await tester.tap(find.byKey(const Key('settings-api-key')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();

      expect(await db.settingsDao.getAnthropicApiKey(), isNull);
      await _scrollToApiKeyRow(tester);
      expect(find.textContaining('Not set'), findsOneWidget);
    });

    testWidgets('an empty save is a no-op, not a cleared key', (tester) async {
      final db = _openTestDb();
      await db.settingsDao.setAnthropicApiKey('sk-ant-test-keep');
      await tester.pumpWidget(_buildTestApp(const SettingsScreen(), db: db));
      await tester.pumpAndSettle();
      await _scrollToApiKeyRow(tester);

      await tester.tap(find.byKey(const Key('settings-api-key')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(await db.settingsDao.getAnthropicApiKey(), 'sk-ant-test-keep');
    });
  });

  // ── TC-ST-014: reading-model toggle ──────────────────────────────────────

  group('TC-ST-014 — reading model toggle', () {
    testWidgets('defaults to the cheap model on a fresh install',
        (tester) async {
      final db = _openTestDb();
      await tester.pumpWidget(_buildTestApp(const SettingsScreen(), db: db));
      await tester.pumpAndSettle();
      await _scrollToApiKeyRow(tester);

      expect(find.text('Reading model'), findsOneWidget);
      expect(find.textContaining('Haiku'), findsOneWidget);
    });

    testWidgets('choosing Accurate stores Opus and updates the subtitle',
        (tester) async {
      final db = _openTestDb();
      await tester.pumpWidget(_buildTestApp(const SettingsScreen(), db: db));
      await tester.pumpAndSettle();
      await _scrollToApiKeyRow(tester);

      await tester.tap(find.text('Accurate'));
      await tester.pumpAndSettle();

      expect(await db.settingsDao.getReceiptModel(), 'opus');
      expect(find.textContaining('Opus'), findsOneWidget);
    });

    testWidgets('a stored choice is shown on reopen', (tester) async {
      final db = _openTestDb();
      await db.settingsDao.setReceiptModel('opus');
      await tester.pumpWidget(_buildTestApp(const SettingsScreen(), db: db));
      await tester.pumpAndSettle();
      await _scrollToApiKeyRow(tester);

      expect(find.textContaining('Opus'), findsOneWidget);
    });
  });

  group('DAO — SettingsDao read and write', () {
    test('TC-ST-012 — default cutoff day is seeded on fresh database', () async {
      final db = _openTestDb();

      final cutoff = await db.settingsDao.getCutoffDay();
      // Default is 1 (or the app's configured default).
      expect(cutoff, greaterThanOrEqualTo(1));
      expect(cutoff, lessThanOrEqualTo(28));

      await db.close();
    });

    test('TC-ST-002 — setCutoffDay persists new value', () async {
      final db = _openTestDb();

      await db.settingsDao.setCutoffDay(25);
      final cutoff = await db.settingsDao.getCutoffDay();

      expect(cutoff, 25);

      await db.close();
    });

    test('TC-ST-003 — cutoff day boundaries: accepts 1 and 28', () async {
      final db = _openTestDb();

      await db.settingsDao.setCutoffDay(1);
      expect(await db.settingsDao.getCutoffDay(), 1);

      await db.settingsDao.setCutoffDay(28);
      expect(await db.settingsDao.getCutoffDay(), 28);

      await db.close();
    });

    test('TC-ST-005 — setOpeningCashBalance persists new value', () async {
      final db = _openTestDb();

      await db.settingsDao.setOpeningCashBalance(10000000);
      final balance = await db.settingsDao.getOpeningCashBalance();

      expect(balance, 10000000);

      await db.close();
    });

    test('TC-ST-007 — opening balance can be set to zero', () async {
      final db = _openTestDb();

      await db.settingsDao.setOpeningCashBalance(0);
      final balance = await db.settingsDao.getOpeningCashBalance();

      expect(balance, 0);

      await db.close();
    });

    test('TC-ST-009 — settings persist within the same session', () async {
      // NativeDatabase.memory() resets on close, so we test write-read same session.
      final db = _openTestDb();

      await db.settingsDao.setCutoffDay(20);
      await db.settingsDao.setOpeningCashBalance(5000000);

      final cutoff = await db.settingsDao.getCutoffDay();
      final balance = await db.settingsDao.getOpeningCashBalance();

      expect(cutoff, 20);
      expect(balance, 5000000);

      await db.close();
    });

    test('TC-ST-008 — setOpeningBalanceDate persists new date', () async {
      final db = _openTestDb();
      const newDate = '2026-01-01';

      await db.settingsDao.setOpeningBalanceDate(newDate);
      final savedDate = await db.settingsDao.getOpeningBalanceDate();

      expect(savedDate, newDate);

      await db.close();
    });

    test('TC-ST-011 — current cash balance = opening + income - expense',
        () async {
      final db = _openTestDb();
      final periodCode = await db.financialPeriodDao.getCurrentPeriodCode();
      final now = DateTime.now().toIso8601String();
      final today = now.substring(0, 10);

      await db.settingsDao.setOpeningCashBalance(10000000);

      await db.transactionDao.insertTransaction(
        TransactionsTableCompanion.insert(
          transactionId: 'tx-i',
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
          transactionId: 'tx-e',
          transactionDate: today,
          type: 'EXPENSE',
          amount: 2000000,
          periodCode: periodCode,
          createdAt: now,
          updatedAt: now,
        ),
      );

      // Current balance formula: opening + all income - all expense
      final opening = await db.settingsDao.getOpeningCashBalance();
      final allIncome =
          await db.transactionDao.getTotalByTypeBetweenDates('INCOME', '2000-01-01', '2099-12-31');
      final allExpense =
          await db.transactionDao.getTotalByTypeBetweenDates('EXPENSE', '2000-01-01', '2099-12-31');
      final balance = opening + allIncome - allExpense;

      expect(balance, 13000000); // 10M + 5M - 2M

      await db.close();
    });
  });
}
