// Drives a real import from end to end: builds an .xlsx in memory, hands it to
// the screen through an injected file picker, confirms the dialog, and then
// asserts what actually landed in the database.
//
// This is the path that matters. The six type values decide whether a row
// becomes a transaction, an investment record, both, or a setting — and a
// mistake there is not a visible error, it is a wrong number on the dashboard.
//
// Run with: flutter test test/features/import_end_to_end_test.dart

import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:excel/excel.dart' hide Border;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finlife/core/database/app_database.dart';
import 'package:finlife/features/settings/import_screen.dart';
import 'package:finlife/features/settings/import_sheets.dart';
import 'package:finlife/providers/database_provider.dart';

// ── A file picker that returns bytes we built ────────────────────────────────

class _FakePicker extends FilePicker {
  _FakePicker(this.bytes);
  final Uint8List? bytes;

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = true,
    int compressionQuality = 30,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async {
    if (bytes == null) return null;
    return FilePickerResult([
      PlatformFile(name: 'import.xlsx', size: bytes!.length, bytes: bytes),
    ]);
  }
}

// ── Workbook construction ────────────────────────────────────────────────────

/// Builds a workbook with the given transaction and goal rows. Each row is a
/// list of cell strings in header order; '' means a blank cell.
Uint8List _file({
  List<List<String>> transactions = const [],
  List<List<String>> goals = const [],
}) {
  final excel = Excel.createExcel();

  void sheetWith(String name, List<String> headers, List<List<String>> rows) {
    final s = excel[name];
    for (var i = 0; i < headers.length; i++) {
      s.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0)).value =
          TextCellValue(headers[i]);
    }
    for (final r in rows) {
      s.appendRow([for (final c in r) TextCellValue(c)]);
    }
  }

  sheetWith(kTransactionsSheet, kTransactionHeaders, transactions);
  sheetWith(kGoalsSheet, kGoalHeaders, goals);
  excel.delete('Sheet1');
  return Uint8List.fromList(excel.encode()!);
}

/// A transactions row, by field name, so the tests stay readable.
List<String> _tx({
  required String date,
  required String type,
  required String amount,
  String category = '',
  String subcategory = '',
  String description = '',
  String notes = '',
  String instrument = '',
  String instrumentType = '',
  String goal = '',
}) =>
    [
      date, type, amount, category, subcategory, description, notes,
      instrument, instrumentType, goal,
    ];

// ── Harness ──────────────────────────────────────────────────────────────────

late AppDatabase db;

Widget _app() => ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: const MaterialApp(home: ImportDataScreen()),
    );

/// The screen is a ListView, so anything below the fold is not built at all
/// and a finder reports it missing even when the screen is correct. A tall
/// viewport keeps the whole flow on screen.
void _useTallView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 3600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

/// Loads a file into the screen and returns with the preview showing.
Future<void> _pick(WidgetTester tester, Uint8List bytes) async {
  _useTallView(tester);
  FilePicker.platform = _FakePicker(bytes);
  await tester.pumpWidget(_app());
  await tester.pumpAndSettle();

  await tester.tap(find.text('Choose .xlsx File'));
  await tester.pumpAndSettle();
}

/// Runs a whole import: pick the file, preview it, confirm.
Future<void> _import(WidgetTester tester, Uint8List bytes) async {
  await _pick(tester, bytes);

  final importButton = find.textContaining(RegExp(r'^Import \d+ Row'));
  expect(importButton, findsOneWidget,
      reason: 'nothing valid was parsed from the file');
  await tester.tap(importButton);
  await tester.pumpAndSettle();

  await tester.tap(find.widgetWithText(FilledButton, 'Import'));
  await tester.pumpAndSettle();

  // Surface a failure snackbar instead of leaving the test to guess why the
  // database is empty.
  final failed = find.textContaining('Import failed');
  if (failed.evaluate().isNotEmpty) {
    fail((tester.widget<Text>(failed.first)).data!);
  }
}

Future<int> _count(String table) async {
  final r = await db.customSelect('SELECT COUNT(*) AS n FROM $table').getSingle();
  return r.read<int>('n');
}

Future<List<Map<String, dynamic>>> _rows(String sql) async {
  final rs = await db.customSelect(sql).get();
  return [for (final r in rs) r.data];
}

void main() {
  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.customSelect('SELECT 1').get(); // force onCreate
  });

  tearDown(() async => db.close());

  testWidgets('OPENING_CASH sets the setting and writes no transaction',
      (tester) async {
    await _import(
      tester,
      _file(transactions: [
        _tx(date: '2026-01-01', type: 'OPENING_CASH', amount: '25000000'),
      ]),
    );

    expect(await db.settingsDao.getOpeningCashBalance(), 25000000);
    expect(await db.settingsDao.getOpeningBalanceDate(), '2026-01-01');
    // It is a setting, not a record.
    expect(await _count('transactions'), 0);
    expect(await _count('investment_records'), 0);
  });

  testWidgets('OPENING_BALANCE books a holding with no cash movement',
      (tester) async {
    await _import(
      tester,
      _file(transactions: [
        _tx(
          date: '2026-01-01',
          type: 'OPENING_BALANCE',
          amount: '8500000',
          instrument: 'Logam Mulia 24k',
          instrumentType: 'Gold',
        ),
      ]),
    );

    expect(await _count('transactions'), 0,
        reason: 'no money moved, so no transaction');
    final records = await _rows(
        'SELECT record_type, amount, transaction_id FROM investment_records');
    expect(records, hasLength(1));
    expect(records.single['record_type'], 'OPENING_BALANCE');
    expect(records.single['amount'], 8500000);
    expect(records.single['transaction_id'], isNull);

    // The instrument was created with the type given.
    final instr = await _rows(
        'SELECT investment_name, investment_type FROM investments');
    expect(instr.single['investment_name'], 'Logam Mulia 24k');
    expect(instr.single['investment_type'], 'Gold');

    // And it counts toward the portfolio.
    expect(await db.investmentDao.getTotalInvestedAmountAsOf('2026-12-31'),
        8500000);
  });

  testWidgets('INVESTMENT_CONTRIBUTION writes both a transaction and a record',
      (tester) async {
    await _import(
      tester,
      _file(transactions: [
        _tx(
          date: '2026-11-01',
          type: 'INVESTMENT_CONTRIBUTION',
          amount: '1000000',
          description: 'Monthly saving',
          instrument: 'Reksa Dana XYZ',
          instrumentType: 'Mutual Fund',
        ),
      ]),
    );

    expect(await _count('transactions'), 1);
    final records =
        await _rows('SELECT record_type, transaction_id FROM investment_records');
    expect(records.single['record_type'], 'CONTRIBUTION');
    expect(records.single['transaction_id'], isNotNull,
        reason: 'cash moved, so the record is linked to the transaction');
  });

  testWidgets('INCOME and EXPENSE create their categories', (tester) async {
    await _import(
      tester,
      _file(transactions: [
        _tx(date: '2026-11-01', type: 'INCOME', amount: '8000000', category: 'Salary'),
        _tx(
          date: '2026-11-02',
          type: 'EXPENSE',
          amount: '50000',
          category: 'Food',
          subcategory: 'Lunch',
        ),
      ]),
    );

    expect(await _count('transactions'), 2);
    final cats = await _rows('SELECT name, type FROM categories');
    expect(cats.map((c) => c['name']), containsAll(['Salary', 'Food']));
    final subs = await _rows('SELECT name FROM subcategories');
    expect(subs.map((s) => s['name']), contains('Lunch'));
  });

  testWidgets('one file sets up a whole starting position', (tester) async {
    // The case this format exists for: day zero and the first month together.
    await _import(
      tester,
      _file(
        goals: [
          ['Emergency Fund', '30000000', '2026-01-01', '2026-12-31', 'Savings', ''],
        ],
        transactions: [
          _tx(date: '2026-01-01', type: 'OPENING_CASH', amount: '25000000'),
          _tx(
            date: '2026-01-01',
            type: 'OPENING_BALANCE',
            amount: '8500000',
            instrument: 'Logam Mulia 24k',
            instrumentType: 'Gold',
          ),
          _tx(
            date: '2026-01-01',
            type: 'OPENING_BALANCE',
            amount: '15000000',
            instrument: 'Reksa Dana XYZ',
            instrumentType: 'Mutual Fund',
            // Links to a goal created by the Goals sheet of this same file.
            goal: 'Emergency Fund',
          ),
          _tx(date: '2026-01-15', type: 'INCOME', amount: '8000000', category: 'Salary'),
          _tx(date: '2026-01-16', type: 'EXPENSE', amount: '2000000', category: 'Food'),
        ],
      ),
    );

    expect(await db.settingsDao.getOpeningCashBalance(), 25000000);
    expect(await _count('goals'), 1);
    expect(await _count('investments'), 2);
    expect(await _count('transactions'), 2, reason: 'only the income and expense');
    expect(await _count('investment_records'), 2);

    // Holdings total 23.5M regardless of the cash side.
    expect(await db.investmentDao.getTotalInvestedAmountAsOf('2026-12-31'),
        23500000);

    // The goal link resolved even though the goal did not exist at parse time.
    final linked = await _rows(
      'SELECT goal_id FROM investment_records WHERE goal_id IS NOT NULL',
    );
    expect(linked, hasLength(1));
  });

  testWidgets('a split contribution allocates to both goals',
      (tester) async {
    await _import(
      tester,
      _file(
        goals: [
          ['Emergency Fund', '30000000', '2026-01-01', '', '', ''],
          ['Retirement', '50000000', '2026-01-01', '', '', ''],
        ],
        transactions: [
          _tx(date: '2026-11-01', type: 'INVESTMENT_CONTRIBUTION', amount: '1000000',
              description: 'Monthly saving', instrument: 'Reksa Dana XYZ',
              instrumentType: 'Mutual Fund', goal: 'Emergency Fund'),
          _tx(date: '2026-11-01', type: 'INVESTMENT_CONTRIBUTION', amount: '500000',
              description: 'Monthly saving', instrument: 'Reksa Dana XYZ',
              goal: 'Retirement'),
        ],
      ),
    );

    // One transaction per row: ix_ir_unique_tx allows only one investment
    // record per transaction, so a shared transaction is not representable.
    // The cash total is the same either way.
    expect(await _count('transactions'), 2);
    final tx = await _rows('SELECT amount FROM transactions ORDER BY amount');
    expect(tx.map((t) => t['amount']), [500000, 1000000]);
    expect(await _count('investment_records'), 2);
    expect(await _count('investments'), 1, reason: 'one instrument, not two');

    // Both goals received their allocation, which is what a split is for.
    final byGoal = await _rows(
      'SELECT goal_id, amount FROM investment_records WHERE goal_id IS NOT NULL',
    );
    expect(byGoal, hasLength(2));
    expect(byGoal.map((r) => r['goal_id']).toSet(), hasLength(2));
  });

  testWidgets('a second opening balance for the same holding is refused',
      (tester) async {
    final bytes = _file(transactions: [
      _tx(date: '2026-01-01', type: 'OPENING_BALANCE', amount: '8500000',
          instrument: 'Logam Mulia 24k', instrumentType: 'Gold'),
    ]);

    await _import(tester, bytes);
    expect(await _count('investment_records'), 1);

    // The same file again: the row is refused, so there is nothing to import
    // and no Import button at all.
    await _pick(tester, bytes);
    // Match the error row, not the standing warning in the field guide.
    expect(
      find.textContaining('"Logam Mulia 24k" already has an opening balance'),
      findsOneWidget,
    );
    expect(find.textContaining(RegExp(r'^Import \d+ Row')), findsNothing);

    expect(await _count('investment_records'), 1);
    expect(await db.investmentDao.getTotalInvestedAmountAsOf('2026-12-31'),
        8500000);
  });

  testWidgets('two OPENING_CASH rows are refused — it is one setting',
      (tester) async {
    await _pick(
      tester,
      _file(transactions: [
        _tx(date: '2026-01-01', type: 'OPENING_CASH', amount: '25000000'),
        _tx(date: '2026-02-01', type: 'OPENING_CASH', amount: '30000000'),
      ]),
    );

    expect(find.textContaining('Only one OPENING_CASH row'), findsOneWidget);
  });

  testWidgets('a withdrawal before its opening balance in the file still works',
      (tester) async {
    // trg_ir_ai checks the instrument's running balance after every insert,
    // and v_instrument_balance ignores dates — so writing rows in sheet order
    // aborted the import whenever the opening balances sat at the bottom of
    // the file, which is where people naturally put them.
    await _import(
      tester,
      _file(transactions: [
        _tx(
          date: '2026-01-28',
          type: 'INVESTMENT_WITHDRAWAL',
          amount: '120000000',
          instrument: 'Reksa Dana XYZ',
        ),
        _tx(
          date: '2026-01-01',
          type: 'OPENING_BALANCE',
          amount: '200000000',
          instrument: 'Reksa Dana XYZ',
          instrumentType: 'Mutual Fund',
        ),
      ]),
    );

    expect(await _count('investment_records'), 2);
    expect(await db.investmentDao.getTotalInvestedAmountAsOf('2026-12-31'),
        80000000);
  });

  testWidgets('a withdrawal dated before its own contribution still works',
      (tester) async {
    await _import(
      tester,
      _file(transactions: [
        _tx(date: '2026-03-01', type: 'INVESTMENT_WITHDRAWAL', amount: '400000',
            instrument: 'Reksa Dana XYZ'),
        _tx(date: '2026-02-01', type: 'INVESTMENT_CONTRIBUTION', amount: '1000000',
            instrument: 'Reksa Dana XYZ', instrumentType: 'Mutual Fund'),
      ]),
    );

    expect(await db.investmentDao.getTotalInvestedAmountAsOf('2026-12-31'),
        600000);
  });

  testWidgets('a genuine overdraft is caught in the preview, not at write time',
      (tester) async {
    await _pick(
      tester,
      _file(transactions: [
        _tx(date: '2026-01-01', type: 'OPENING_BALANCE', amount: '1000000',
            instrument: 'Reksa Dana XYZ', instrumentType: 'Mutual Fund'),
        _tx(date: '2026-02-01', type: 'INVESTMENT_WITHDRAWAL', amount: '5000000',
            instrument: 'Reksa Dana XYZ'),
      ]),
    );

    // Named, with the row, before anything is written — rather than a raw
    // SqliteException after the user has pressed Import.
    expect(
      find.textContaining('is more than the'),
      findsOneWidget,
    );
    expect(find.textContaining('Reksa Dana XYZ'), findsWidgets);
  });

  testWidgets('a withdrawal against a holding already in the database works',
      (tester) async {
    // The balance check has to start from what the instrument already holds,
    // not from zero.
    await _import(
      tester,
      _file(transactions: [
        _tx(date: '2026-01-01', type: 'OPENING_BALANCE', amount: '5000000',
            instrument: 'Reksa Dana XYZ', instrumentType: 'Mutual Fund'),
      ]),
    );

    await _import(
      tester,
      _file(transactions: [
        _tx(date: '2026-02-01', type: 'INVESTMENT_WITHDRAWAL', amount: '2000000',
            instrument: 'Reksa Dana XYZ'),
      ]),
    );

    expect(await db.investmentDao.getTotalInvestedAmountAsOf('2026-12-31'),
        3000000);
  });

  testWidgets('bad rows are skipped and good ones still land', (tester) async {
    await _import(
      tester,
      _file(transactions: [
        _tx(date: '2026-11-01', type: 'INCOME', amount: '8000000', category: 'Salary'),
        _tx(date: 'not-a-date', type: 'EXPENSE', amount: '50000', category: 'Food'),
        _tx(date: '2026-11-02', type: 'NONSENSE', amount: '50000'),
        _tx(date: '2026-11-03', type: 'EXPENSE', amount: '75000', category: 'Food'),
      ]),
    );

    expect(await _count('transactions'), 2);
  });
}
