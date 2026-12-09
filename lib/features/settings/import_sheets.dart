import 'dart:typed_data';

import 'package:excel/excel.dart' hide Border;

import '../../core/utils/currency_formatter.dart';

/// The one import workbook: every money movement on a single sheet, described
/// by its `type`, plus a Goals sheet because a goal is not a dated movement.
///
/// The type column *is* the format. An `INVESTMENT_CONTRIBUTION` row already
/// wrote both a transaction and an investment record long before this file
/// existed, so adding `OPENING_BALANCE` and `OPENING_CASH` to that column is
/// cheaper for the reader than another sheet or another file would be: you
/// read the type and you know what the row does.
///
/// This lives apart from the import screen so the workbook can be built and
/// read back in tests.

const String kImportTemplateFileName = 'finlife_import_template.xlsx';

const String kTransactionsSheet = 'Transactions';
const String kGoalsSheet = 'Goals';
const String kReferenceSheet = 'Reference';

const List<String> kTransactionHeaders = [
  'date',
  'type',
  'amount',
  'category',
  'subcategory',
  'description',
  'notes',
  'investment_instrument',
  'instrument_type',
  'goal',
];

const List<String> kGoalHeaders = [
  'goal_name',
  'target_amount',
  'start_date',
  'target_date',
  'goal_category',
  'notes',
];

const List<String> kInstrumentTypes = [
  'Mutual Fund',
  'Gold',
  'Deposit',
  'Stock',
  'Bond',
  'Other',
];

/// What one value of the `type` column means, in the order a person fills them
/// in. The Reference sheet and the in-app field guide both read this list, so
/// the two cannot drift apart.
class ImportTypeInfo {
  final String value;
  final String description;
  const ImportTypeInfo(this.value, this.description);
}

/// The two types that are not plain money movements, named so the screen can
/// refer to them without repeating the string.
const String kOpeningCash = 'OPENING_CASH';
const String kOpeningBalance = 'OPENING_BALANCE';

const List<ImportTypeInfo> kImportTypes = [
  ImportTypeInfo(
    'OPENING_CASH',
    'Cash you held when tracking began. One row only — it is a setting, '
        'not a record. Uses date and amount; leave the rest blank.',
  ),
  ImportTypeInfo(
    'OPENING_BALANCE',
    'A holding you already owned. Books the investment with no cash '
        'movement. Uses investment_instrument, instrument_type, amount.',
  ),
  ImportTypeInfo('INCOME', 'Money in. Needs a category.'),
  ImportTypeInfo('EXPENSE', 'Money out. Needs a category.'),
  ImportTypeInfo(
    'INVESTMENT_CONTRIBUTION',
    'Cash into an instrument. Writes the transaction and the investment '
        'record together.',
  ),
  ImportTypeInfo(
    'INVESTMENT_WITHDRAWAL',
    'Cash out of an instrument.',
  ),
];

/// Types that write an investment record rather than only a transaction.
const Set<String> kInvestmentTypes = {
  'INVESTMENT_CONTRIBUTION',
  'INVESTMENT_WITHDRAWAL',
  'OPENING_BALANCE',
};

/// Types that need a category.
const Set<String> kCategoryTypes = {'INCOME', 'EXPENSE'};

Set<String> get kValidImportTypes => {for (final t in kImportTypes) t.value};

// ── Template ─────────────────────────────────────────────────────────────────

/// Builds the blank workbook. The lists are the user's own data, written onto
/// the Reference sheet so they can copy exact spellings instead of guessing and
/// accidentally creating a near-duplicate category or instrument.
Uint8List buildImportWorkbook({
  required List<(String name, String type)> categories,
  required List<(String name, String type)> instruments,
  required List<String> activeGoals,
}) {
  final excel = Excel.createExcel();

  void header(Sheet s, List<String> headers) {
    for (var i = 0; i < headers.length; i++) {
      final c = s.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0));
      c.value = TextCellValue(headers[i]);
      c.cellStyle = CellStyle(bold: true);
    }
  }

  List<CellValue> row(List<String> cells) => [
        for (final c in cells) TextCellValue(c),
      ];

  // ── Transactions ───────────────────────────────────────────────────────────
  final tx = excel[kTransactionsSheet];
  header(tx, kTransactionHeaders);

  // Ordered the way someone sets up: starting point first, then daily life.
  tx.appendRow(row([
    '2026-01-01', 'OPENING_CASH', formatNumber(25000000),
    '', '', 'Cash and bank on 1 Jan', '', '', '', '',
  ]));
  tx.appendRow(row([
    '2026-01-01', 'OPENING_BALANCE', formatNumber(8500000),
    '', '', '', '10 gram', 'Logam Mulia 24k', 'Gold', '',
  ]));
  tx.appendRow(row([
    '2026-11-01', 'EXPENSE', formatNumber(50000),
    'Food', 'Lunch', 'Nasi goreng', '', '', '', '',
  ]));
  tx.appendRow(row([
    '2026-11-01', 'INCOME', formatNumber(8000000),
    'Salary', '', 'November 2026 salary', '', '', '', '',
  ]));
  // Two rows, same date + type + instrument + description: one transaction,
  // two investment records — the way a contribution is split across goals.
  tx.appendRow(row([
    '2026-11-01', 'INVESTMENT_CONTRIBUTION', formatNumber(1000000),
    '', '', 'Monthly saving', '', 'Reksa Dana XYZ', 'Mutual Fund',
    'Emergency Fund',
  ]));
  tx.appendRow(row([
    '2026-11-01', 'INVESTMENT_CONTRIBUTION', formatNumber(500000),
    '', '', 'Monthly saving', '', 'Reksa Dana XYZ', '', 'Retirement',
  ]));
  tx.appendRow(row([
    '2026-11-20', 'INVESTMENT_WITHDRAWAL', formatNumber(100000),
    '', '', 'Partial withdrawal', '', 'Reksa Dana XYZ', '', '',
  ]));

  // ── Goals ──────────────────────────────────────────────────────────────────
  // A separate sheet because a goal is not a dated money movement: it has a
  // target and a deadline, and none of the transaction columns fit it.
  final goals = excel[kGoalsSheet];
  header(goals, kGoalHeaders);
  goals.appendRow(row([
    'Emergency Fund', formatNumber(30000000), '2026-01-01', '2026-12-31',
    'Savings', '6 months expenses',
  ]));
  goals.appendRow(row([
    'House Down Payment', formatNumber(100000000), '2026-01-01', '2028-12-31',
    'Property', '',
  ]));

  // ── Reference ──────────────────────────────────────────────────────────────
  final ref = excel[kReferenceSheet];
  void setCell(int col, int rowIndex, String value, {bool bold = false}) {
    final c =
        ref.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: rowIndex));
    c.value = TextCellValue(value);
    if (bold) c.cellStyle = CellStyle(bold: true);
  }

  setCell(0, 0, 'type', bold: true);
  setCell(1, 0, 'what the row does', bold: true);
  for (var i = 0; i < kImportTypes.length; i++) {
    setCell(0, i + 1, kImportTypes[i].value);
    setCell(1, i + 1, kImportTypes[i].description);
  }

  var r = kImportTypes.length + 2;
  setCell(0, r, 'Notes', bold: true);
  const notes = [
    'Fill only the sheets and rows you need. Blank rows are ignored.',
    'Goals are created before anything that links to them, so you can name a '
        'goal on this file and use it on the Transactions sheet.',
    'OPENING_CASH replaces your opening balance setting. Everything else adds.',
    'Do not enter the same money as OPENING_CASH and OPENING_BALANCE: cash and '
        'holdings are added together for net worth, so it would count twice.',
    'An instrument that already has an opening balance is skipped rather than '
        'doubled.',
    'Repeat a row with the same date, type, instrument and description to '
        'split one contribution across several goals.',
  ];
  for (var i = 0; i < notes.length; i++) {
    setCell(0, r + i + 1, notes[i]);
  }

  setCell(3, 0, 'instrument_type values', bold: true);
  for (var i = 0; i < kInstrumentTypes.length; i++) {
    setCell(3, i + 1, kInstrumentTypes[i]);
  }

  setCell(5, 0, 'Your categories', bold: true);
  setCell(6, 0, 'For type', bold: true);
  for (var i = 0; i < categories.length; i++) {
    setCell(5, i + 1, categories[i].$1);
    setCell(6, i + 1, categories[i].$2);
  }

  setCell(8, 0, 'Your instruments', bold: true);
  setCell(9, 0, 'Type', bold: true);
  for (var i = 0; i < instruments.length; i++) {
    setCell(8, i + 1, instruments[i].$1);
    setCell(9, i + 1, instruments[i].$2);
  }

  setCell(11, 0, 'Your active goals', bold: true);
  for (var i = 0; i < activeGoals.length; i++) {
    setCell(11, i + 1, activeGoals[i]);
  }

  // Deleted last: Excel.createExcel() opens with Sheet1 as its only sheet and
  // deleting the only sheet is refused, so doing this first leaves the user
  // opening the template on a blank tab.
  excel.delete('Sheet1');

  return Uint8List.fromList(excel.encode()!);
}
