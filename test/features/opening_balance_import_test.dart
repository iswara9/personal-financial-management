// Covers the Opening Balances bulk import: the guards that keep a one-time
// import from being applied twice, the warning count for a forward move of the
// opening balance date, and the screen's own wiring.
//
// Run with: flutter test test/features/opening_balance_import_test.dart

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finlife/core/database/app_database.dart';
import 'package:finlife/features/settings/import_screen.dart';
import 'package:finlife/providers/database_provider.dart';

// ── Helpers ──────────────────────────────────────────────────────────────────

AppDatabase _openTestDb() => AppDatabase.forTesting(NativeDatabase.memory());

Widget _buildTestApp(Widget child, AppDatabase db) => ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: MaterialApp(home: child),
    );

Future<void> _addInstrument(AppDatabase db, String id, String name) =>
    db.customStatement(
      'INSERT INTO investments(investment_id, investment_name, investment_type, '
      'created_at, updated_at) VALUES(?,?,?,?,?)',
      [id, name, 'Gold', 'now', 'now'],
    );

Future<void> _addRecord(
  AppDatabase db,
  String id,
  String instrumentId,
  String recordType,
  String date,
  int amount,
) =>
    db.customStatement(
      'INSERT INTO investment_records(investment_record_id, investment_id, '
      'transaction_id, record_type, investment_date, amount, created_at, '
      'updated_at) VALUES(?,?,NULL,?,?,?,?,?)',
      [id, instrumentId, recordType, date, amount, 'now', 'now'],
    );

Future<void> _addTx(AppDatabase db, String id, String date) =>
    db.customStatement(
      'INSERT INTO transactions(transaction_id, transaction_date, type, amount, '
      'period_code, created_at, updated_at) VALUES(?,?,?,?,?,?,?)',
      [id, date, 'EXPENSE', 10000, 'Jan-26', 'now', 'now'],
    );

/// Switches the import screen to the Opening Balances template.
Future<void> _selectOpeningTab(WidgetTester tester) async {
  await tester.tap(find.text('Opening'));
  await tester.pumpAndSettle();
}

void main() {
  late AppDatabase db;

  setUp(() async {
    db = _openTestDb();
    await db.customSelect('SELECT 1').get(); // force onCreate
  });

  tearDown(() async => db.close());

  // ── The re-import guard ────────────────────────────────────────────────────

  group('duplicate opening-balance guard', () {
    test('reports only instruments that already have an opening balance',
        () async {
      await _addInstrument(db, 'inv-1', 'Logam Mulia 24k');
      await _addInstrument(db, 'inv-2', 'Reksa Dana XYZ');
      await _addInstrument(db, 'inv-3', 'Deposito BCA');

      await _addRecord(db, 'r-1', 'inv-1', 'OPENING_BALANCE', '2026-01-01', 8500000);
      // A contribution is not an opening balance — importing one later is
      // ordinary, so inv-2 must stay importable.
      await _addRecord(db, 'r-2', 'inv-2', 'CONTRIBUTION', '2026-02-01', 500000);

      final names =
          await db.investmentDao.getInstrumentNamesWithOpeningBalance();

      expect(names, {'logam mulia 24k'});
      expect(names, isNot(contains('reksa dana xyz')));
      expect(names, isNot(contains('deposito bca')));
    });

    test('names come back lower-cased so sheet matching is case-insensitive',
        () async {
      await _addInstrument(db, 'inv-1', 'LOGAM Mulia 24K');
      await _addRecord(db, 'r-1', 'inv-1', 'OPENING_BALANCE', '2026-01-01', 1);

      final names =
          await db.investmentDao.getInstrumentNamesWithOpeningBalance();

      expect(names, {'logam mulia 24k'});
    });

    test('is empty on a fresh database', () async {
      expect(await db.investmentDao.getInstrumentNamesWithOpeningBalance(),
          isEmpty);
    });

    test('a duplicated opening balance really would double net worth',
        () async {
      // The reason the guard exists, stated as a test: nothing in the schema
      // stops a second OPENING_BALANCE for the same instrument.
      await _addInstrument(db, 'inv-1', 'Logam Mulia 24k');
      await _addRecord(db, 'r-1', 'inv-1', 'OPENING_BALANCE', '2026-01-01', 8500000);
      expect(
        await db.investmentDao.getTotalInvestedAmountAsOf('2026-12-31'),
        8500000,
      );

      await _addRecord(db, 'r-2', 'inv-1', 'OPENING_BALANCE', '2026-01-01', 8500000);
      expect(
        await db.investmentDao.getTotalInvestedAmountAsOf('2026-12-31'),
        17000000,
      );
    });
  });

  // ── The forward-date warning ───────────────────────────────────────────────

  group('transactions hidden by a forward move of the opening date', () {
    test('counts only transactions strictly before the date', () async {
      await _addTx(db, 't-1', '2025-12-30');
      await _addTx(db, 't-2', '2025-12-31');
      await _addTx(db, 't-3', '2026-01-01'); // on the date — still counts
      await _addTx(db, 't-4', '2026-02-01');

      expect(await db.transactionDao.countBefore('2026-01-01'), 2);
    });

    test('is zero when nothing predates the date', () async {
      await _addTx(db, 't-1', '2026-03-01');
      expect(await db.transactionDao.countBefore('2026-01-01'), 0);
    });
  });

  // ── The cash side is a setting, not a record ───────────────────────────────

  group('opening cash balance settings', () {
    test('importing replaces rather than accumulates', () async {
      await db.settingsDao.setOpeningCashBalance(25000000);
      await db.settingsDao.setOpeningBalanceDate('2026-01-01');
      expect(await db.settingsDao.getOpeningCashBalance(), 25000000);
      expect(await db.settingsDao.getOpeningBalanceDate(), '2026-01-01');

      // A second import of a corrected sheet must leave one value, not two.
      await db.settingsDao.setOpeningCashBalance(30000000);
      await db.settingsDao.setOpeningBalanceDate('2025-06-01');
      expect(await db.settingsDao.getOpeningCashBalance(), 30000000);
      expect(await db.settingsDao.getOpeningBalanceDate(), '2025-06-01');
    });

    test('zero is a legitimate opening balance', () async {
      await db.settingsDao.setOpeningCashBalance(0);
      expect(await db.settingsDao.getOpeningCashBalance(), 0);
    });
  });

  // ── The screen ────────────────────────────────────────────────────────────

  group('import screen', () {
    testWidgets('offers Opening Balances alongside the other templates',
        (tester) async {
      await tester.pumpWidget(_buildTestApp(const ImportDataScreen(), db));
      await tester.pumpAndSettle();

      expect(find.text('Opening'), findsOneWidget);
      expect(find.text('Transactions'), findsOneWidget);
      expect(find.text('Investments'), findsOneWidget);
      expect(find.text('Goals'), findsOneWidget);
    });

    testWidgets('selecting it names both sheets and warns about double-counting',
        (tester) async {
      await tester.pumpWidget(_buildTestApp(const ImportDataScreen(), db));
      await tester.pumpAndSettle();
      await _selectOpeningTab(tester);

      expect(find.text('Download Opening Balances Template'), findsOneWidget);
      expect(find.text('Sheet "Opening Cash" — one row only'), findsOneWidget);
      expect(
        find.text('Sheet "Opening Investments" — one row per holding'),
        findsOneWidget,
      );
      // The guard that matters most is the one the user reads before filling
      // the sheet, not the one that fires afterwards.
      expect(
        find.textContaining('Do not list the same money in both sheets'),
        findsOneWidget,
      );
      expect(
        find.textContaining('a second import duplicates'),
        findsOneWidget,
      );
    });

    testWidgets('switching templates swaps the field guide', (tester) async {
      await tester.pumpWidget(_buildTestApp(const ImportDataScreen(), db));
      await tester.pumpAndSettle();
      await _selectOpeningTab(tester);
      expect(find.text('Sheet "Opening Cash" — one row only'), findsOneWidget);

      await tester.tap(find.text('Goals'));
      await tester.pumpAndSettle();
      expect(find.text('Sheet "Opening Cash" — one row only'), findsNothing);
      expect(find.text('Download Goals Template'), findsOneWidget);
    });

    testWidgets('the Investments guide now admits OPENING_BALANCE exists',
        (tester) async {
      await tester.pumpWidget(_buildTestApp(const ImportDataScreen(), db));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Investments'));
      await tester.pumpAndSettle();

      expect(find.textContaining('OPENING_BALANCE'), findsWidgets);
    });
  });
}
