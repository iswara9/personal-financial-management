import 'dart:typed_data';

import 'package:excel/excel.dart' hide Border;

import '../../core/utils/currency_formatter.dart';
import 'sheet_cells.dart';

/// Reading and writing the Opening Balances workbook — day zero in one file:
/// the cash held and the holdings already owned when tracking began.
///
/// This lives apart from the import screen so the rules can be tested against
/// real .xlsx bytes. Net worth is computed from the opening balance, so a
/// mistake here is not a visible error: it is a wrong number on the dashboard
/// that nothing flags.

const String kOpeningCashSheet = 'Opening Cash';
const String kOpeningInvestmentsSheet = 'Opening Investments';

const List<String> kOpeningCashHeaders = ['date', 'amount'];
const List<String> kOpeningInvestmentHeaders = [
  'date',
  'instrument_name',
  'instrument_type',
  'amount',
  'goal_name',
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

// ── Parsed rows ──────────────────────────────────────────────────────────────

/// The single row of the Opening Cash sheet. Not a record but a setting, so
/// importing it *replaces* what is stored rather than adding to it.
class OpeningCashEntry {
  final int rowNumber;
  final String? date;
  final int? amount;
  final String? error;

  const OpeningCashEntry({
    required this.rowNumber,
    this.date,
    this.amount,
    this.error,
  });

  bool get isValid => error == null;
}

class OpeningInvestmentEntry {
  final int rowNumber;
  final String? date;
  final String? instrumentName;
  final String? instrumentType;
  final int? amount;
  final String? goalName;
  final String? notes;
  final String? error;

  /// Resolved from [goalName] against the active goals passed in. Null when the
  /// row names no goal.
  final String? goalId;

  /// True when no instrument of this name exists yet, so the import will make
  /// one. Surfaced in the preview so a typo shows up as an unexpected new
  /// instrument rather than quietly splitting a holding in two.
  final bool instrumentWillBeCreated;

  const OpeningInvestmentEntry({
    required this.rowNumber,
    this.date,
    this.instrumentName,
    this.instrumentType,
    this.amount,
    this.goalName,
    this.notes,
    this.error,
    this.goalId,
    this.instrumentWillBeCreated = false,
  });

  bool get isValid => error == null;

  OpeningInvestmentEntry _withError(String message) => OpeningInvestmentEntry(
        rowNumber: rowNumber,
        date: date,
        instrumentName: instrumentName,
        instrumentType: instrumentType,
        amount: amount,
        goalName: goalName,
        notes: notes,
        error: message,
      );
}

/// Thrown when the file is not an Opening Balances workbook at all, as opposed
/// to one with bad rows in it — a wrong file is worth a different message from
/// a wrong cell.
class OpeningSheetMissingException implements Exception {
  final String message;
  const OpeningSheetMissingException(this.message);
  @override
  String toString() => message;
}

// ── Template ─────────────────────────────────────────────────────────────────

/// Builds the blank workbook. [instruments] are `(name, type)` pairs and
/// [activeGoals] are goal names, both listed on the Reference sheet so the user
/// can copy exact spellings rather than guess and accidentally create a new
/// instrument.
Uint8List buildOpeningBalancesWorkbook({
  required List<(String, String)> instruments,
  required List<String> activeGoals,
}) {
  final excel = Excel.createExcel();

  void writeHeaders(Sheet s, List<String> headers) {
    for (var i = 0; i < headers.length; i++) {
      final c = s.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0));
      c.value = TextCellValue(headers[i]);
      c.cellStyle = CellStyle(bold: true);
    }
  }

  final cash = excel[kOpeningCashSheet];
  writeHeaders(cash, kOpeningCashHeaders);
  cash.appendRow([
    TextCellValue('2026-01-01'),
    TextCellValue(formatNumber(25000000)),
  ]);

  final inv = excel[kOpeningInvestmentsSheet];
  writeHeaders(inv, kOpeningInvestmentHeaders);
  inv.appendRow([
    TextCellValue('2026-01-01'),
    TextCellValue('Reksa Dana XYZ'),
    TextCellValue('Mutual Fund'),
    TextCellValue(formatNumber(15000000)),
    TextCellValue(''),
    TextCellValue('Value as of 1 Jan'),
  ]);
  inv.appendRow([
    TextCellValue('2026-01-01'),
    TextCellValue('Logam Mulia 24k'),
    TextCellValue('Gold'),
    TextCellValue(formatNumber(8500000)),
    TextCellValue(''),
    TextCellValue('10 gram'),
  ]);

  final ref = excel['Reference'];
  void setCell(int col, int row, String value, {bool bold = false}) {
    final c = ref.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: row));
    c.value = TextCellValue(value);
    if (bold) c.cellStyle = CellStyle(bold: true);
  }

  setCell(0, 0, 'How this file is used', bold: true);
  const notes = [
    'Opening Cash REPLACES your opening balance setting.',
    'Opening Investments ADDS holdings you already owned.',
    'Put liquid cash only in Opening Cash: bank, e-wallet, cash.',
    'Put instruments in Opening Investments: funds, gold, deposito.',
    'Listing the same value in both double-counts your net worth.',
    'Import this once. A second import duplicates the holdings.',
    'Blank investment date falls back to the Opening Cash date.',
  ];
  for (var i = 0; i < notes.length; i++) {
    setCell(0, i + 1, notes[i]);
  }

  setCell(2, 0, 'instrument_type values', bold: true);
  for (var i = 0; i < kInstrumentTypes.length; i++) {
    setCell(2, i + 1, kInstrumentTypes[i]);
  }

  setCell(4, 0, 'Existing Instruments', bold: true);
  setCell(5, 0, 'Type', bold: true);
  for (var i = 0; i < instruments.length; i++) {
    setCell(4, i + 1, instruments[i].$1);
    setCell(5, i + 1, instruments[i].$2);
  }

  setCell(7, 0, 'Active Goals (for goal_name)', bold: true);
  for (var i = 0; i < activeGoals.length; i++) {
    setCell(7, i + 1, activeGoals[i]);
  }

  // Deleted last: Excel.createExcel() opens with Sheet1 as the only sheet, and
  // deleting the only sheet is refused — so doing this first leaves it in the
  // file and the user opens the template on a blank tab.
  excel.delete('Sheet1');

  return Uint8List.fromList(excel.encode()!);
}

// ── Parsing ──────────────────────────────────────────────────────────────────

/// Reads the Opening Cash sheet. Returns null when the sheet is absent or holds
/// no data row: importing only holdings is legitimate, so a missing cash row is
/// not an error.
OpeningCashEntry? parseOpeningCashSheet(Uint8List bytes) {
  final sheet = Excel.decodeBytes(bytes).tables[kOpeningCashSheet];
  if (sheet == null) return null;

  final dataRows = <(int, List<Data?>)>[];
  for (var i = 1; i < sheet.rows.length; i++) {
    final r = sheet.rows[i];
    if (sheetRowIsBlank(r)) continue;
    dataRows.add((i + 1, r));
  }
  if (dataRows.isEmpty) return null;

  final (rowNumber, r) = dataRows.first;
  final date = sheetDate(r, 0);
  final amount = sheetInt(r, 1);

  // More than one row makes the intent ambiguous — this is one setting, not a
  // list — so refuse rather than take the first and discard the rest.
  if (dataRows.length > 1) {
    return OpeningCashEntry(
      rowNumber: rowNumber,
      date: date,
      amount: amount,
      error: '$kOpeningCashSheet must hold exactly one row '
          '(found ${dataRows.length})',
    );
  }
  if (date == null || DateTime.tryParse(date) == null) {
    return OpeningCashEntry(
      rowNumber: rowNumber,
      date: date,
      amount: amount,
      error: 'Invalid date "${date ?? ''}"',
    );
  }
  // Zero is meaningful — you started with nothing. Negative is not.
  if (amount == null || amount < 0) {
    return OpeningCashEntry(
      rowNumber: rowNumber,
      date: date,
      amount: amount,
      error: 'amount must be zero or a positive number',
    );
  }
  return OpeningCashEntry(rowNumber: rowNumber, date: date, amount: amount);
}

/// Reads the Opening Investments sheet.
///
/// [existingInstrumentNames] and [alreadyOpened] are lower-cased instrument
/// names; [activeGoals] maps lower-cased goal name to goal id. A row naming an
/// instrument in [alreadyOpened] is rejected: an opening balance is entered
/// once, and a second would double that holding's contribution to net worth
/// with nothing on screen to explain it.
///
/// [fallbackDate] is the Opening Cash date, used for rows that leave `date`
/// blank — the common case, since every holding is valued on the same day.
List<OpeningInvestmentEntry> parseOpeningInvestmentSheet(
  Uint8List bytes, {
  required Set<String> existingInstrumentNames,
  required Set<String> alreadyOpened,
  required Map<String, String> activeGoals,
  String? fallbackDate,
}) {
  final excel = Excel.decodeBytes(bytes);
  final sheet = excel.tables[kOpeningInvestmentsSheet];
  if (sheet == null) {
    if (excel.tables[kOpeningCashSheet] == null) {
      throw const OpeningSheetMissingException(
        'No "$kOpeningCashSheet" or "$kOpeningInvestmentsSheet" sheet found. '
        'Use the Opening Balances template.',
      );
    }
    return const [];
  }

  final seenInSheet = <String>{};
  final entries = <OpeningInvestmentEntry>[];

  for (var i = 1; i < sheet.rows.length; i++) {
    final r = sheet.rows[i];
    if (sheetRowIsBlank(r)) continue;

    final date = sheetDate(r, 0) ?? fallbackDate;
    final name = sheetNonEmpty(sheetStr(r, 1));
    final base = OpeningInvestmentEntry(
      rowNumber: i + 1,
      date: date,
      instrumentName: name,
      instrumentType: sheetNonEmpty(sheetStr(r, 2)),
      amount: sheetInt(r, 3),
      goalName: sheetNonEmpty(sheetStr(r, 4)),
      notes: sheetNonEmpty(sheetStr(r, 5)),
    );

    if (date == null) {
      entries.add(base._withError(
        'date is required (no $kOpeningCashSheet date to fall back to)',
      ));
      continue;
    }
    if (DateTime.tryParse(date) == null) {
      entries.add(base._withError('Invalid date "$date"'));
      continue;
    }
    if (base.amount == null || base.amount! <= 0) {
      entries.add(base._withError('amount must be a positive number'));
      continue;
    }
    if (name == null) {
      entries.add(base._withError('instrument_name is required'));
      continue;
    }

    final nameLower = name.toLowerCase();
    if (alreadyOpened.contains(nameLower)) {
      entries.add(base._withError(
        '"$name" already has an opening balance — skipped to avoid '
        'double-counting',
      ));
      continue;
    }
    if (!seenInSheet.add(nameLower)) {
      entries.add(
        base._withError('"$name" appears more than once in this sheet'),
      );
      continue;
    }

    String? goalId;
    if (base.goalName != null) {
      goalId = activeGoals[base.goalName!.toLowerCase()];
      if (goalId == null) {
        entries.add(base._withError(
          'Goal "${base.goalName}" not found (or not IN_PROGRESS)',
        ));
        continue;
      }
    }

    entries.add(OpeningInvestmentEntry(
      rowNumber: base.rowNumber,
      date: date,
      instrumentName: name,
      instrumentType: base.instrumentType,
      amount: base.amount,
      goalName: base.goalName,
      notes: base.notes,
      goalId: goalId,
      instrumentWillBeCreated: !existingInstrumentNames.contains(nameLower),
    ));
  }
  return entries;
}
