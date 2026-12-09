// Round-trips the Opening Balances workbook through real .xlsx bytes: builds a
// sheet, encodes it, parses it back, and checks the rules that protect net
// worth from a wrong import.
//
// Run with: flutter test test/features/opening_balance_sheet_test.dart

import 'dart:typed_data';

import 'package:excel/excel.dart' hide Border;
import 'package:flutter_test/flutter_test.dart';

import 'package:finlife/features/settings/opening_balance_sheet.dart';

// ── Helpers ──────────────────────────────────────────────────────────────────

/// Builds a workbook the way a user's filled-in file looks: headers plus the
/// given rows. Null cells stand for a cell left blank.
Uint8List _workbook({
  List<List<String?>>? cash,
  List<List<String?>>? investments,
  bool includeCashSheet = true,
  bool includeInvSheet = true,
}) {
  final excel = Excel.createExcel();
  excel.delete('Sheet1');

  void fill(Sheet sheet, List<String> headers, List<List<String?>> rows) {
    for (var i = 0; i < headers.length; i++) {
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0))
          .value = TextCellValue(headers[i]);
    }
    for (final row in rows) {
      sheet.appendRow([
        for (final cell in row)
          cell == null ? TextCellValue('') : TextCellValue(cell),
      ]);
    }
  }

  if (includeCashSheet) {
    fill(excel[kOpeningCashSheet], kOpeningCashHeaders, cash ?? const []);
  }
  if (includeInvSheet) {
    fill(excel[kOpeningInvestmentsSheet], kOpeningInvestmentHeaders,
        investments ?? const []);
  }
  return Uint8List.fromList(excel.encode()!);
}

List<OpeningInvestmentEntry> _parseInv(
  Uint8List bytes, {
  Set<String> existing = const {},
  Set<String> alreadyOpened = const {},
  Map<String, String> goals = const {},
  String? fallbackDate,
}) =>
    parseOpeningInvestmentSheet(
      bytes,
      existingInstrumentNames: existing,
      alreadyOpened: alreadyOpened,
      activeGoals: goals,
      fallbackDate: fallbackDate,
    );

void main() {
  // ── The generated template ─────────────────────────────────────────────────

  group('template', () {
    test('its own example rows parse without error', () async {
      // A template whose examples do not validate teaches the wrong format.
      final bytes = buildOpeningBalancesWorkbook(
        instruments: const [('Reksa Dana XYZ', 'Mutual Fund')],
        activeGoals: const ['Emergency Fund'],
      );

      final cash = parseOpeningCashSheet(bytes);
      expect(cash, isNotNull);
      expect(cash!.error, isNull);
      expect(cash.date, '2026-01-01');
      expect(cash.amount, 25000000);

      final invs = _parseInv(bytes, existing: {'reksa dana xyz'});
      expect(invs, hasLength(2));
      expect(invs.every((e) => e.isValid), isTrue,
          reason: invs.map((e) => e.error).join(' / '));
      expect(invs.map((e) => e.amount), [15000000, 8500000]);
      // Only the gold is new, so only it is flagged for creation.
      expect(invs[0].instrumentWillBeCreated, isFalse);
      expect(invs[1].instrumentWillBeCreated, isTrue);
    });

    test('lists existing instruments and goals on the Reference sheet', () {
      final bytes = buildOpeningBalancesWorkbook(
        instruments: const [('Deposito BCA', 'Deposit')],
        activeGoals: const ['House Down Payment'],
      );
      final ref = Excel.decodeBytes(bytes).tables['Reference']!;
      final text = ref.rows
          .expand((r) => r)
          .map((c) => c?.value?.toString() ?? '')
          .join('|');

      expect(text, contains('Deposito BCA'));
      expect(text, contains('House Down Payment'));
      expect(text, contains('double-counts'));
    });

    test('has both data sheets and no stray default sheet', () {
      final tables = Excel.decodeBytes(
        buildOpeningBalancesWorkbook(instruments: const [], activeGoals: const []),
      ).tables;
      expect(tables.keys, containsAll([kOpeningCashSheet, kOpeningInvestmentsSheet]));
      expect(tables.keys, isNot(contains('Sheet1')));
    });
  });

  // ── Opening Cash ───────────────────────────────────────────────────────────

  group('opening cash sheet', () {
    test('reads a single row', () {
      final e = parseOpeningCashSheet(
        _workbook(cash: [['2026-01-01', '25000000']]),
      );
      expect(e!.isValid, isTrue);
      expect(e.date, '2026-01-01');
      expect(e.amount, 25000000);
    });

    test('accepts Indonesian thousands separators', () {
      final e = parseOpeningCashSheet(
        _workbook(cash: [['2026-01-01', '25.000.000']]),
      );
      expect(e!.isValid, isTrue);
      expect(e.amount, 25000000);
    });

    test('accepts zero — starting with nothing is a real answer', () {
      final e = parseOpeningCashSheet(_workbook(cash: [['2026-01-01', '0']]));
      expect(e!.isValid, isTrue);
      expect(e.amount, 0);
    });

    test('rejects a negative amount', () {
      final e = parseOpeningCashSheet(
        _workbook(cash: [['2026-01-01', '-500']]),
      );
      expect(e!.isValid, isFalse);
      expect(e.error, contains('zero or a positive'));
    });

    test('rejects a second row instead of silently ignoring it', () {
      // This is one setting. Taking the first row and discarding the rest would
      // apply a number the user did not intend.
      final e = parseOpeningCashSheet(_workbook(cash: [
        ['2026-01-01', '25000000'],
        ['2026-02-01', '30000000'],
      ]));
      expect(e!.isValid, isFalse);
      expect(e.error, contains('exactly one row'));
      expect(e.error, contains('found 2'));
    });

    test('rejects an unparseable date and quotes what was typed', () {
      final e = parseOpeningCashSheet(
        _workbook(cash: [['01/01/2026', '25000000']]),
      );
      expect(e!.isValid, isFalse);
      expect(e.error, contains('01/01/2026'));
    });

    test('is null when the sheet has no data rows', () {
      expect(parseOpeningCashSheet(_workbook(cash: const [])), isNull);
    });

    test('is null when the sheet is absent — holdings only is allowed', () {
      expect(
        parseOpeningCashSheet(_workbook(includeCashSheet: false)),
        isNull,
      );
    });

    test('skips fully blank rows', () {
      final e = parseOpeningCashSheet(_workbook(cash: [
        ['', ''],
        ['2026-01-01', '25000000'],
      ]));
      expect(e!.isValid, isTrue);
      expect(e.amount, 25000000);
    });
  });

  // ── Opening Investments ────────────────────────────────────────────────────

  group('opening investments sheet', () {
    test('reads a holding', () {
      final rows = _parseInv(_workbook(investments: [
        ['2026-01-01', 'Logam Mulia 24k', 'Gold', '8500000', null, '10 gram'],
      ]));
      expect(rows, hasLength(1));
      final r = rows.single;
      expect(r.isValid, isTrue);
      expect(r.instrumentName, 'Logam Mulia 24k');
      expect(r.instrumentType, 'Gold');
      expect(r.amount, 8500000);
      expect(r.notes, '10 gram');
      expect(r.instrumentWillBeCreated, isTrue);
    });

    test('a blank date falls back to the opening cash date', () {
      final rows = _parseInv(
        _workbook(investments: [
          [null, 'Logam Mulia 24k', 'Gold', '8500000', null, null],
        ]),
        fallbackDate: '2026-01-01',
      );
      expect(rows.single.isValid, isTrue);
      expect(rows.single.date, '2026-01-01');
    });

    test('a blank date with no fallback is an error that says why', () {
      final rows = _parseInv(_workbook(investments: [
        [null, 'Logam Mulia 24k', 'Gold', '8500000', null, null],
      ]));
      expect(rows.single.isValid, isFalse);
      expect(rows.single.error, contains('no Opening Cash date'));
    });

    test('an explicit date wins over the fallback', () {
      final rows = _parseInv(
        _workbook(investments: [
          ['2025-06-15', 'Logam Mulia 24k', 'Gold', '8500000', null, null],
        ]),
        fallbackDate: '2026-01-01',
      );
      expect(rows.single.date, '2025-06-15');
    });

    test('rejects a holding that already has an opening balance', () {
      final rows = _parseInv(
        _workbook(investments: [
          ['2026-01-01', 'Logam Mulia 24k', 'Gold', '8500000', null, null],
        ]),
        alreadyOpened: {'logam mulia 24k'},
      );
      expect(rows.single.isValid, isFalse);
      expect(rows.single.error, contains('already has an opening balance'));
      expect(rows.single.error, contains('double-counting'));
    });

    test('the duplicate check ignores case', () {
      final rows = _parseInv(
        _workbook(investments: [
          ['2026-01-01', 'LOGAM MULIA 24K', 'Gold', '8500000', null, null],
        ]),
        alreadyOpened: {'logam mulia 24k'},
      );
      expect(rows.single.isValid, isFalse);
    });

    test('rejects the same holding listed twice in one sheet', () {
      final rows = _parseInv(_workbook(investments: [
        ['2026-01-01', 'Logam Mulia 24k', 'Gold', '8500000', null, null],
        ['2026-01-01', 'logam mulia 24k', 'Gold', '1000000', null, null],
      ]));
      expect(rows[0].isValid, isTrue);
      expect(rows[1].isValid, isFalse);
      expect(rows[1].error, contains('more than once'));
    });

    test('matches an existing instrument case-insensitively', () {
      final rows = _parseInv(
        _workbook(investments: [
          ['2026-01-01', 'reksa dana XYZ', 'Mutual Fund', '15000000', null, null],
        ]),
        existing: {'reksa dana xyz'},
      );
      expect(rows.single.isValid, isTrue);
      expect(rows.single.instrumentWillBeCreated, isFalse);
    });

    test('resolves a goal name to its id', () {
      final rows = _parseInv(
        _workbook(investments: [
          ['2026-01-01', 'Reksa Dana XYZ', 'Mutual Fund', '15000000',
            'Emergency Fund', null],
        ]),
        goals: {'emergency fund': 'goal-1'},
      );
      expect(rows.single.isValid, isTrue);
      expect(rows.single.goalId, 'goal-1');
    });

    test('rejects an unknown goal rather than dropping the link', () {
      final rows = _parseInv(
        _workbook(investments: [
          ['2026-01-01', 'Reksa Dana XYZ', 'Mutual Fund', '15000000',
            'Holiday', null],
        ]),
        goals: {'emergency fund': 'goal-1'},
      );
      expect(rows.single.isValid, isFalse);
      expect(rows.single.error, contains('Holiday'));
      expect(rows.single.error, contains('not found'));
    });

    test('rejects a zero or negative amount', () {
      final rows = _parseInv(_workbook(investments: [
        ['2026-01-01', 'A', 'Gold', '0', null, null],
        ['2026-01-01', 'B', 'Gold', '-1', null, null],
      ]));
      expect(rows.every((r) => !r.isValid), isTrue);
      expect(rows[0].error, contains('positive'));
    });

    test('requires an instrument name', () {
      final rows = _parseInv(_workbook(investments: [
        ['2026-01-01', null, 'Gold', '8500000', null, null],
      ]));
      expect(rows.single.isValid, isFalse);
      expect(rows.single.error, contains('instrument_name is required'));
    });

    test('keeps good rows alongside bad ones', () {
      final rows = _parseInv(_workbook(investments: [
        ['2026-01-01', 'Good One', 'Gold', '8500000', null, null],
        ['not-a-date', 'Bad One', 'Gold', '1000000', null, null],
        ['2026-01-01', 'Another Good', 'Stock', '2000000', null, null],
      ]));
      expect(rows.where((r) => r.isValid).map((r) => r.instrumentName),
          ['Good One', 'Another Good']);
      expect(rows.where((r) => !r.isValid), hasLength(1));
    });

    test('reports the spreadsheet row number, not the index', () {
      // Row 1 is the header, so the first data row is row 2 in Excel's terms —
      // which is what the user sees in the error list.
      final rows = _parseInv(_workbook(investments: [
        ['2026-01-01', 'A', 'Gold', '8500000', null, null],
        ['bad', 'B', 'Gold', '1000000', null, null],
      ]));
      expect(rows[0].rowNumber, 2);
      expect(rows[1].rowNumber, 3);
    });

    test('is empty when only the cash sheet is present', () {
      expect(_parseInv(_workbook(includeInvSheet: false)), isEmpty);
    });

    test('throws when neither sheet is present — wrong file, not wrong row',
        () {
      final wrongFile = _workbook(
        includeCashSheet: false,
        includeInvSheet: false,
      );
      expect(
        () => _parseInv(wrongFile),
        throwsA(isA<OpeningSheetMissingException>()),
      );
    });
  });
}
