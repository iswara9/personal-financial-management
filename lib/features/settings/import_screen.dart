import 'dart:typed_data';

import 'package:drift/drift.dart' show Variable;
import 'package:excel/excel.dart' hide Border;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/file_saver.dart';
import '../../core/utils/period_calculator.dart';
import '../../providers/database_provider.dart';
import '../../providers/settings_provider.dart';
import '../budget/budget_providers.dart';
import 'opening_balance_sheet.dart';
import 'sheet_cells.dart';
import '../transactions/transaction_providers.dart';

const _uuid = Uuid();

// ── Template type enum ────────────────────────────────────────────────────────

enum _TemplateType {
  openingBalances(
    'Opening Balances',
    'finlife_opening_balances_template.xlsx',
    'Opening',
  ),
  transactions('Transactions', 'finlife_transactions_template.xlsx', 'Transactions'),
  investments('Investments', 'finlife_investments_template.xlsx', 'Investments'),
  goals('Goals', 'finlife_goals_template.xlsx', 'Goals');

  final String label;
  final String fileName;

  /// Shorter label for the segmented button — four full labels overflow a phone.
  final String shortLabel;
  const _TemplateType(this.label, this.fileName, this.shortLabel);
}

// ── Row models ────────────────────────────────────────────────────────────────

class _TxRow {
  final int rowNumber;
  final String? rawDate;
  final String? type;
  final int? amount;
  final String? categoryName;
  final String? subcategoryName;
  final String? description;
  final String? notes;
  // Investment-specific fields (optional — only used for investment types)
  final String? instrumentName;
  final String? instrumentType;
  final String? goalName;
  String? _error;
  String? categoryId;
  String? subcategoryId;
  String? instrumentId;
  String? goalId;
  bool categoryWillBeCreated = false;
  bool subcategoryWillBeCreated = false;
  bool instrumentWillBeCreated = false;
  bool goalNotFound = false;
  String? periodCode;
  bool get isValid => _error == null;
  String? get error => _error;
  bool get isInvestment =>
      type == 'INVESTMENT_CONTRIBUTION' || type == 'INVESTMENT_WITHDRAWAL';
  _TxRow({
    required this.rowNumber,
    this.rawDate,
    this.type,
    this.amount,
    this.categoryName,
    this.subcategoryName,
    this.description,
    this.notes,
    this.instrumentName,
    this.instrumentType,
    this.goalName,
  });
}

class _InvRow {
  final int rowNumber;
  final String? rawDate;
  final String? recordType;
  final String? instrumentName;
  final String? instrumentType;
  final int? amount;
  final String? goalName;
  final String? notes;
  String? _error;
  String? instrumentId;
  bool instrumentWillBeCreated = false;
  String? goalId;
  String? periodCode;
  bool get isValid => _error == null;
  String? get error => _error;
  _InvRow({
    required this.rowNumber,
    this.rawDate,
    this.recordType,
    this.instrumentName,
    this.instrumentType,
    this.amount,
    this.goalName,
    this.notes,
  });
}

/// The single row of the "Opening Cash" sheet: the cash on hand at the moment
/// tracking begins. Unlike every other import this is not a record but a
/// setting, so importing it *overwrites* what is there rather than adding to it.
class _OpeningCashRow {
  final int rowNumber;
  final String? rawDate;
  final int? amount;
  String? _error;
  bool get isValid => _error == null;
  String? get error => _error;
  _OpeningCashRow({required this.rowNumber, this.rawDate, this.amount});
}

class _GoalRow {
  final int rowNumber;
  final String? goalName;
  final int? targetAmount;
  final String? startDate;
  final String? targetDate;
  final String? goalCategory;
  final String? notes;
  String? _error;
  bool get isValid => _error == null;
  String? get error => _error;
  _GoalRow({
    required this.rowNumber,
    this.goalName,
    this.targetAmount,
    this.startDate,
    this.targetDate,
    this.goalCategory,
    this.notes,
  });
}

class _CatInfo {
  final String id;
  final String type;
  const _CatInfo({required this.id, required this.type});
}

class _ErrorRowData {
  final int rowNumber;
  final String message;
  const _ErrorRowData(this.rowNumber, this.message);
}

// ── Screen ────────────────────────────────────────────────────────────────────

class ImportDataScreen extends ConsumerStatefulWidget {
  const ImportDataScreen({super.key});

  @override
  ConsumerState<ImportDataScreen> createState() => _ImportDataScreenState();
}

class _ImportDataScreenState extends ConsumerState<ImportDataScreen> {
  _TemplateType _templateType = _TemplateType.transactions;
  bool _isWorking = false;
  String? _pickedFileName;
  bool _parsed = false;

  List<_TxRow> _txRows = [];
  List<_InvRow> _invRows = [];
  List<_GoalRow> _goalRows = [];

  /// Opening-balance import only. [_openingCash] is the parsed cash row (null
  /// when the sheet has none — importing only holdings is allowed), and the
  /// `_obBefore*` fields are the settings as they stood at parse time, so the
  /// confirm dialog can show what the import is about to replace.
  _OpeningCashRow? _openingCash;
  int _obBeforeBalance = 0;
  String _obBeforeDate = '';

  /// How many existing transactions fall before the new opening balance date.
  /// Moving the date forward silently drops them out of net worth, so the
  /// confirm dialog names the number instead of leaving it to be discovered.
  int _txBeforeNewObDate = 0;

  int get _validCount {
    switch (_templateType) {
      case _TemplateType.openingBalances:
        return _invRows.where((r) => r.isValid).length +
            ((_openingCash?.isValid ?? false) ? 1 : 0);
      case _TemplateType.transactions:
        return _txRows.where((r) => r.isValid).length;
      case _TemplateType.investments:
        return _invRows.where((r) => r.isValid).length;
      case _TemplateType.goals:
        return _goalRows.where((r) => r.isValid).length;
    }
  }

  int get _errorCount {
    switch (_templateType) {
      case _TemplateType.openingBalances:
        return _invRows.where((r) => !r.isValid).length +
            (_openingCash != null && !_openingCash!.isValid ? 1 : 0);
      case _TemplateType.transactions:
        return _txRows.where((r) => !r.isValid).length;
      case _TemplateType.investments:
        return _invRows.where((r) => !r.isValid).length;
      case _TemplateType.goals:
        return _goalRows.where((r) => !r.isValid).length;
    }
  }

  void _resetParsed() {
    setState(() {
      _parsed = false;
      _pickedFileName = null;
      _txRows = [];
      _invRows = [];
      _goalRows = [];
      _openingCash = null;
      _txBeforeNewObDate = 0;
    });
  }

  // ── Template generation ───────────────────────────────────────────────────

  Future<void> _downloadTemplate() async {
    setState(() => _isWorking = true);
    try {
      final db = ref.read(databaseProvider);
      late Uint8List bytes;

      switch (_templateType) {
        case _TemplateType.openingBalances:
          bytes = await _buildOpeningTemplate(db);
        case _TemplateType.transactions:
          bytes = await _buildTxTemplate(db);
        case _TemplateType.investments:
          bytes = await _buildInvTemplate(db);
        case _TemplateType.goals:
          bytes = await _buildGoalTemplate();
      }

      await downloadBytes(_templateType.fileName, bytes);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Template downloaded — fill it in and use "Choose File" to import.',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error generating template: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isWorking = false);
    }
  }

  /// Day zero, in one file: the cash you held and the holdings you already
  /// owned when you started tracking. The workbook itself is built in
  /// opening_balance_sheet.dart, where it is covered by tests.
  Future<Uint8List> _buildOpeningTemplate(dynamic db) async {
    final instrRows = await db.customSelect(
      'SELECT investment_name, investment_type FROM investments ORDER BY investment_name',
    ).get();
    final goalRows = await db.customSelect(
      "SELECT goal_name FROM goals WHERE status = 'IN_PROGRESS' ORDER BY goal_name",
    ).get();

    return buildOpeningBalancesWorkbook(
      instruments: [
        for (final r in instrRows)
          (r.read<String>('investment_name'), r.read<String>('investment_type')),
      ],
      activeGoals: [
        for (final r in goalRows) r.read<String>('goal_name'),
      ],
    );
  }

  Future<Uint8List> _buildTxTemplate(dynamic db) async {
    final catRows = await db.customSelect(
      'SELECT name, type FROM categories WHERE is_active = 1 ORDER BY type, name',
    ).get();

    final excel = Excel.createExcel();
    final tx = excel['Transactions'];

    final headers = [
      'date', 'type', 'amount', 'category', 'subcategory',
      'description', 'notes',
      'investment_instrument', 'instrument_type', 'goal',
    ];
    for (var i = 0; i < headers.length; i++) {
      final c = tx.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0));
      c.value = TextCellValue(headers[i]);
      c.cellStyle = CellStyle(bold: true);
    }
    // Regular rows
    tx.appendRow([TextCellValue('2026-11-01'), TextCellValue('EXPENSE'), TextCellValue(formatNumber(50000)), TextCellValue('Food'), TextCellValue('Lunch'), TextCellValue('Nasi goreng'), TextCellValue(''), TextCellValue(''), TextCellValue(''), TextCellValue('')]);
    tx.appendRow([TextCellValue('2026-11-01'), TextCellValue('INCOME'), TextCellValue(formatNumber(8000000)), TextCellValue('Salary'), TextCellValue(''), TextCellValue('November 2026 salary'), TextCellValue(''), TextCellValue(''), TextCellValue(''), TextCellValue('')]);
    // Investment split example: same date+type+instrument+description → 1 transaction, 2 records
    tx.appendRow([TextCellValue('2026-11-01'), TextCellValue('INVESTMENT_CONTRIBUTION'), TextCellValue(formatNumber(1000000)), TextCellValue(''), TextCellValue(''), TextCellValue('Monthly saving'), TextCellValue(''), TextCellValue('Reksa Dana XYZ'), TextCellValue('Mutual Fund'), TextCellValue('Emergency Fund')]);
    tx.appendRow([TextCellValue('2026-11-01'), TextCellValue('INVESTMENT_CONTRIBUTION'), TextCellValue(formatNumber(500000)), TextCellValue(''), TextCellValue(''), TextCellValue('Monthly saving'), TextCellValue(''), TextCellValue('Reksa Dana XYZ'), TextCellValue(''), TextCellValue('Retirement')]);

    final ref_ = excel['Reference'];
    void setCell(Sheet s, int col, int row, String value, {bool bold = false}) {
      final c = s.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: row));
      c.value = TextCellValue(value);
      if (bold) c.cellStyle = CellStyle(bold: true);
    }

    setCell(ref_, 0, 0, 'Valid Types', bold: true);
    setCell(ref_, 0, 1, 'INCOME');
    setCell(ref_, 0, 2, 'EXPENSE');
    setCell(ref_, 0, 3, 'INVESTMENT_CONTRIBUTION');
    setCell(ref_, 0, 4, 'INVESTMENT_WITHDRAWAL');

    setCell(ref_, 2, 0, 'Income Categories', bold: true);
    setCell(ref_, 3, 0, 'Expense Categories', bold: true);
    int incRow = 1, expRow = 1;
    for (final r in catRows) {
      final name = r.read<String>('name');
      final type = r.read<String>('type');
      if (type == 'INCOME') {
        setCell(ref_, 2, incRow++, name);
      } else if (type == 'EXPENSE') {
        setCell(ref_, 3, expRow++, name);
      }
    }

    setCell(ref_, 5, 0, 'Instrument Types', bold: true);
    const instrTypes = ['Mutual Fund', 'Stock', 'Gold', 'Bond', 'Deposit', 'Other'];
    for (var i = 0; i < instrTypes.length; i++) {
      setCell(ref_, 5, i + 1, instrTypes[i]);
    }

    final goalDbRows = await db.customSelect(
      "SELECT goal_name FROM goals WHERE status = 'IN_PROGRESS' ORDER BY goal_name",
    ).get();
    setCell(ref_, 7, 0, 'Active Goals', bold: true);
    for (var i = 0; i < goalDbRows.length; i++) {
      setCell(ref_, 7, i + 1, goalDbRows[i].read<String>('goal_name'));
    }

    // Deleted last — deleting the only sheet is refused, so doing this before
    // the data sheets exist leaves a blank Sheet1 in the file.
    excel.delete('Sheet1');

    return Uint8List.fromList(excel.encode()!);
  }

  Future<Uint8List> _buildInvTemplate(dynamic db) async {
    final instrRows = await db.customSelect(
      'SELECT investment_name, investment_type FROM investments ORDER BY investment_name',
    ).get();
    final goalRows = await db.customSelect(
      "SELECT goal_name FROM goals WHERE status = 'IN_PROGRESS' ORDER BY goal_name",
    ).get();

    final excel = Excel.createExcel();
    final inv = excel['Investments'];

    final headers = ['date', 'record_type', 'instrument_name', 'instrument_type', 'amount', 'goal_name', 'notes'];
    for (var i = 0; i < headers.length; i++) {
      final c = inv.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0));
      c.value = TextCellValue(headers[i]);
      c.cellStyle = CellStyle(bold: true);
    }
    inv.appendRow([TextCellValue('2026-11-01'), TextCellValue('CONTRIBUTION'), TextCellValue('Reksa Dana XYZ'), TextCellValue('Mutual Fund'), TextCellValue(formatNumber(500000)), TextCellValue(''), TextCellValue('Monthly saving')]);
    inv.appendRow([TextCellValue('2026-11-01'), TextCellValue('WITHDRAWAL'), TextCellValue('Reksa Dana XYZ'), TextCellValue(''), TextCellValue(formatNumber(100000)), TextCellValue(''), TextCellValue('Partial withdrawal')]);
    // A holding you already owned. No cash leaves your account, so no
    // transaction is written. For a whole starting portfolio use the Opening
    // Balances template instead, which sets the cash side at the same time.
    inv.appendRow([TextCellValue('2026-01-01'), TextCellValue('OPENING_BALANCE'), TextCellValue('Logam Mulia 24k'), TextCellValue('Gold'), TextCellValue(formatNumber(8500000)), TextCellValue(''), TextCellValue('Held before tracking started')]);

    final ref_ = excel['Reference'];
    void setCell(Sheet s, int col, int row, String value, {bool bold = false}) {
      final c = s.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: row));
      c.value = TextCellValue(value);
      if (bold) c.cellStyle = CellStyle(bold: true);
    }

    setCell(ref_, 0, 0, 'record_type values', bold: true);
    setCell(ref_, 0, 1, 'CONTRIBUTION');
    setCell(ref_, 0, 2, 'WITHDRAWAL');
    setCell(ref_, 0, 3, 'OPENING_BALANCE');

    setCell(ref_, 2, 0, 'instrument_type values', bold: true);
    const iTypes = ['Mutual Fund', 'Gold', 'Deposit', 'Stock', 'Bond', 'Other'];
    for (var i = 0; i < iTypes.length; i++) {
      setCell(ref_, 2, i + 1, iTypes[i]);
    }

    setCell(ref_, 4, 0, 'Existing Instruments', bold: true);
    setCell(ref_, 5, 0, 'Type', bold: true);
    int instrRow = 1;
    for (final r in instrRows) {
      setCell(ref_, 4, instrRow, r.read<String>('investment_name'));
      setCell(ref_, 5, instrRow, r.read<String>('investment_type'));
      instrRow++;
    }

    setCell(ref_, 7, 0, 'Active Goals (for goal_name)', bold: true);
    int gRow = 1;
    for (final r in goalRows) {
      setCell(ref_, 7, gRow++, r.read<String>('goal_name'));
    }

    // Deleted last — deleting the only sheet is refused, so doing this before
    // the data sheets exist leaves a blank Sheet1 in the file.
    excel.delete('Sheet1');

    return Uint8List.fromList(excel.encode()!);
  }

  Future<Uint8List> _buildGoalTemplate() async {
    final excel = Excel.createExcel();
    final goals = excel['Goals'];

    final headers = ['goal_name', 'target_amount', 'start_date', 'target_date', 'goal_category', 'notes'];
    for (var i = 0; i < headers.length; i++) {
      final c = goals.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0));
      c.value = TextCellValue(headers[i]);
      c.cellStyle = CellStyle(bold: true);
    }
    goals.appendRow([TextCellValue('Emergency Fund'), TextCellValue(formatNumber(30000000)), TextCellValue('2026-01-01'), TextCellValue('2026-12-31'), TextCellValue('Savings'), TextCellValue('6 months expenses')]);
    goals.appendRow([TextCellValue('House Down Payment'), TextCellValue(formatNumber(100000000)), TextCellValue('2026-01-01'), TextCellValue('2028-12-31'), TextCellValue('Property'), TextCellValue('')]);

    final ref_ = excel['Reference'];
    void setCell(Sheet s, int col, int row, String value, {bool bold = false}) {
      final c = s.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: row));
      c.value = TextCellValue(value);
      if (bold) c.cellStyle = CellStyle(bold: true);
    }

    setCell(ref_, 0, 0, 'Field Notes', bold: true);
    setCell(ref_, 0, 1, 'goal_name: required, any text');
    setCell(ref_, 0, 2, 'target_amount: positive integer (Rp)');
    setCell(ref_, 0, 3, 'start_date: YYYY-MM-DD (required)');
    setCell(ref_, 0, 4, 'target_date: YYYY-MM-DD (optional)');
    setCell(ref_, 0, 5, 'goal_category: optional label');
    setCell(ref_, 0, 6, 'notes: optional');

    // Deleted last — deleting the only sheet is refused, so doing this before
    // the data sheets exist leaves a blank Sheet1 in the file.
    excel.delete('Sheet1');

    return Uint8List.fromList(excel.encode()!);
  }

  // ── File picking & parsing ────────────────────────────────────────────────

  Future<void> _pickAndParse() async {
    setState(() => _isWorking = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        dialogTitle: 'Select Import File',
        type: FileType.custom,
        allowedExtensions: ['xlsx'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) {
        setState(() => _isWorking = false);
        return;
      }
      final file = result.files.first;
      final bytes = file.bytes;
      if (bytes == null) throw Exception('Could not read file bytes.');

      final db = ref.read(databaseProvider);
      final settings = await ref.read(appSettingsProvider.future);

      List<_TxRow> txRows = [];
      List<_InvRow> invRows = [];
      List<_GoalRow> goalRows = [];
      _OpeningCashRow? cashRow;
      var txBefore = 0;

      switch (_templateType) {
        case _TemplateType.openingBalances:
          cashRow = _parseOpeningCash(bytes);
          invRows = await _parseOpeningInvRows(
            bytes,
            db,
            settings.cutoffDay,
            fallbackDate: (cashRow?.isValid ?? false) ? cashRow!.rawDate : null,
          );
          if (cashRow != null && cashRow.isValid) {
            txBefore = await db.transactionDao.countBefore(cashRow.rawDate!);
          }
        case _TemplateType.transactions:
          txRows = await _parseTxRows(bytes, db, settings.cutoffDay);
        case _TemplateType.investments:
          invRows = await _parseInvRows(bytes, db, settings.cutoffDay);
        case _TemplateType.goals:
          goalRows = await _parseGoalRows(bytes);
      }

      setState(() {
        _pickedFileName = file.name;
        _txRows = txRows;
        _invRows = invRows;
        _goalRows = goalRows;
        _openingCash = cashRow;
        _obBeforeBalance = settings.openingCashBalance;
        _obBeforeDate = settings.openingBalanceDate;
        _txBeforeNewObDate = txBefore;
        _parsed = true;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error reading file: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isWorking = false);
    }
  }

  // ── Opening balance parsing ───────────────────────────────────────────────
  // The sheet rules live in opening_balance_sheet.dart so they can be tested
  // against real .xlsx bytes. These methods only map the results onto the row
  // models the preview and the writers already use.

  _OpeningCashRow? _parseOpeningCash(Uint8List bytes) {
    final entry = parseOpeningCashSheet(bytes);
    if (entry == null) return null;
    final row = _OpeningCashRow(
      rowNumber: entry.rowNumber,
      rawDate: entry.date,
      amount: entry.amount,
    );
    row._error = entry.error;
    return row;
  }

  /// Maps onto [_InvRow] with `record_type` forced to OPENING_BALANCE, so the
  /// proven investment write path handles these rows unchanged.
  Future<List<_InvRow>> _parseOpeningInvRows(
    Uint8List bytes,
    dynamic db,
    int cutoffDay, {
    String? fallbackDate,
  }) async {
    final instrDbRows = await db.customSelect(
      'SELECT investment_id, investment_name FROM investments',
    ).get();
    final instrMap = <String, String>{
      for (final r in instrDbRows)
        r.read<String>('investment_name').toLowerCase():
            r.read<String>('investment_id'),
    };

    final goalDbRows = await db.customSelect(
      "SELECT goal_id, goal_name FROM goals WHERE status = 'IN_PROGRESS'",
    ).get();
    final goalMap = <String, String>{
      for (final r in goalDbRows)
        r.read<String>('goal_name').toLowerCase(): r.read<String>('goal_id'),
    };

    final entries = parseOpeningInvestmentSheet(
      bytes,
      existingInstrumentNames: instrMap.keys.toSet(),
      alreadyOpened:
          await db.investmentDao.getInstrumentNamesWithOpeningBalance(),
      activeGoals: goalMap,
      fallbackDate: fallbackDate,
    );

    final rows = <_InvRow>[];
    for (final e in entries) {
      final row = _InvRow(
        rowNumber: e.rowNumber,
        rawDate: e.date,
        recordType: 'OPENING_BALANCE',
        instrumentName: e.instrumentName,
        instrumentType: e.instrumentType,
        amount: e.amount,
        goalName: e.goalName,
        notes: e.notes,
      );
      row._error = e.error;
      row.goalId = e.goalId;
      row.instrumentWillBeCreated = e.instrumentWillBeCreated;
      if (e.isValid) {
        row.instrumentId = instrMap[e.instrumentName!.toLowerCase()];
        row.periodCode =
            financialPeriodCode(DateTime.parse(e.date!), cutoffDay);
      }
      rows.add(row);
    }
    return rows;
  }

  // ── Transaction parsing ───────────────────────────────────────────────────

  Future<List<_TxRow>> _parseTxRows(
    Uint8List bytes,
    dynamic db,
    int cutoffDay,
  ) async {
    final excel = Excel.decodeBytes(bytes);
    final sheet = excel.tables['Transactions'];
    if (sheet == null) {
      throw Exception('No "Transactions" sheet found. Use the Transactions template.');
    }

    final catDbRows = await db.customSelect(
      'SELECT category_id, name, type FROM categories WHERE is_active = 1',
    ).get();
    final catMap = <String, _CatInfo>{};
    for (final r in catDbRows) {
      catMap[r.read<String>('name').toLowerCase()] =
          _CatInfo(id: r.read<String>('category_id'), type: r.read<String>('type'));
    }

    final subDbRows = await db.customSelect(
      'SELECT subcategory_id, category_id, name FROM subcategories WHERE is_active = 1',
    ).get();
    final subMap = <String, String>{};
    for (final r in subDbRows) {
      final key = '${r.read<String>('category_id')}::${r.read<String>('name').toLowerCase()}';
      subMap[key] = r.read<String>('subcategory_id');
    }

    final instrDbRows = await db.customSelect(
      'SELECT investment_id, investment_name FROM investments',
    ).get();
    final instrMap = <String, String>{}; // lowercase name → id
    for (final r in instrDbRows) {
      instrMap[r.read<String>('investment_name').toLowerCase()] =
          r.read<String>('investment_id');
    }

    final goalDbRows = await db.customSelect(
      "SELECT goal_id, goal_name FROM goals WHERE status = 'IN_PROGRESS'",
    ).get();
    final goalMap = <String, String>{}; // lowercase name → id
    for (final r in goalDbRows) {
      goalMap[r.read<String>('goal_name').toLowerCase()] =
          r.read<String>('goal_id');
    }

    const validTypes = {
      'INCOME', 'EXPENSE', 'INVESTMENT_CONTRIBUTION', 'INVESTMENT_WITHDRAWAL',
    };
    final rows = <_TxRow>[];

    for (var i = 1; i < sheet.rows.length; i++) {
      final r = sheet.rows[i];
      if (sheetRowIsBlank(r)) continue;

      final row = _TxRow(
        rowNumber: i + 1,
        rawDate: _cellDate(r, 0),
        type: _cellStr(r, 1)?.trim().toUpperCase(),
        amount: _cellInt(r, 2),
        categoryName: _nonEmpty(_cellStr(r, 3)),
        subcategoryName: _nonEmpty(_cellStr(r, 4)),
        description: _nonEmpty(_cellStr(r, 5)),
        notes: _nonEmpty(_cellStr(r, 6)),
        instrumentName: _nonEmpty(_cellStr(r, 7)),
        instrumentType: _nonEmpty(_cellStr(r, 8)),
        goalName: _nonEmpty(_cellStr(r, 9)),
      );
      rows.add(row);

      if (row.rawDate == null || DateTime.tryParse(row.rawDate!) == null) {
        row._error = 'Invalid date "${row.rawDate ?? ''}"'; continue;
      }
      if (row.type == null || !validTypes.contains(row.type)) {
        row._error = 'Invalid type "${row.type ?? ''}"'; continue;
      }
      if (row.amount == null || row.amount! <= 0) {
        row._error = 'Amount must be a positive number'; continue;
      }

      if (row.type == 'INCOME' || row.type == 'EXPENSE') {
        if (row.categoryName == null) {
          row._error = 'Category is required for ${row.type}'; continue;
        }
        final cat = catMap[row.categoryName!.toLowerCase()];
        if (cat == null) {
          // Category doesn't exist — will be auto-created on import.
          row.categoryWillBeCreated = true;
          // Any subcategory under it must also be auto-created.
          if (row.subcategoryName != null) row.subcategoryWillBeCreated = true;
        } else {
          if (cat.type != row.type) {
            row._error = '"${row.categoryName}" is a ${cat.type} category, not ${row.type}'; continue;
          }
          row.categoryId = cat.id;

          if (row.subcategoryName != null) {
            final subKey = '${row.categoryId}::${row.subcategoryName!.toLowerCase()}';
            final existingId = subMap[subKey];
            if (existingId != null) {
              row.subcategoryId = existingId;
            } else {
              row.subcategoryWillBeCreated = true;
            }
          }
        }
      } else if (row.isInvestment && row.instrumentName != null) {
        // Look up or mark instrument for creation
        final existingId = instrMap[row.instrumentName!.toLowerCase()];
        if (existingId != null) {
          row.instrumentId = existingId;
        } else {
          row.instrumentWillBeCreated = true;
        }
        // Look up goal (soft warning — does not block import)
        if (row.goalName != null) {
          final gId = goalMap[row.goalName!.toLowerCase()];
          if (gId != null) {
            row.goalId = gId;
          } else {
            row.goalNotFound = true;
          }
        }
      }

      row.periodCode =
          financialPeriodCode(DateTime.parse(row.rawDate!), cutoffDay);
    }
    return rows;
  }

  // ── Investment parsing ────────────────────────────────────────────────────

  Future<List<_InvRow>> _parseInvRows(
    Uint8List bytes,
    dynamic db,
    int cutoffDay,
  ) async {
    final excel = Excel.decodeBytes(bytes);
    final sheet = excel.tables['Investments'];
    if (sheet == null) {
      throw Exception('No "Investments" sheet found. Use the Investments template.');
    }

    final instrDbRows = await db.customSelect(
      'SELECT investment_id, investment_name FROM investments',
    ).get();
    final instrMap = <String, String>{}; // lowercase name → id
    for (final r in instrDbRows) {
      instrMap[r.read<String>('investment_name').toLowerCase()] =
          r.read<String>('investment_id');
    }

    final goalDbRows = await db.customSelect(
      "SELECT goal_id, goal_name FROM goals WHERE status = 'IN_PROGRESS'",
    ).get();
    final goalMap = <String, String>{}; // lowercase name → id
    for (final r in goalDbRows) {
      goalMap[r.read<String>('goal_name').toLowerCase()] =
          r.read<String>('goal_id');
    }

    const validRecordTypes = {'CONTRIBUTION', 'WITHDRAWAL', 'OPENING_BALANCE'};
    final rows = <_InvRow>[];

    for (var i = 1; i < sheet.rows.length; i++) {
      final r = sheet.rows[i];
      if (sheetRowIsBlank(r)) continue;

      final row = _InvRow(
        rowNumber: i + 1,
        rawDate: _cellDate(r, 0),
        recordType: _cellStr(r, 1)?.trim().toUpperCase(),
        instrumentName: _nonEmpty(_cellStr(r, 2)),
        instrumentType: _nonEmpty(_cellStr(r, 3)),
        amount: _cellInt(r, 4),
        goalName: _nonEmpty(_cellStr(r, 5)),
        notes: _nonEmpty(_cellStr(r, 6)),
      );
      rows.add(row);

      if (row.rawDate == null || DateTime.tryParse(row.rawDate!) == null) {
        row._error = 'Invalid date "${row.rawDate ?? ''}"'; continue;
      }
      if (row.recordType == null || !validRecordTypes.contains(row.recordType)) {
        row._error =
            'record_type must be CONTRIBUTION, WITHDRAWAL or OPENING_BALANCE';
        continue;
      }
      if (row.amount == null || row.amount! <= 0) {
        row._error = 'Amount must be a positive number'; continue;
      }
      if (row.instrumentName == null) {
        row._error = 'instrument_name is required'; continue;
      }

      final existingInstrId = instrMap[row.instrumentName!.toLowerCase()];
      if (existingInstrId != null) {
        row.instrumentId = existingInstrId;
      } else {
        row.instrumentWillBeCreated = true;
      }

      if (row.goalName != null) {
        if (row.recordType == 'WITHDRAWAL') {
          row._error =
              'goal_name is only valid for CONTRIBUTION and OPENING_BALANCE rows';
          continue;
        }
        final gId = goalMap[row.goalName!.toLowerCase()];
        if (gId == null) {
          row._error = 'Goal "${row.goalName}" not found (or not IN_PROGRESS)'; continue;
        }
        row.goalId = gId;
      }

      row.periodCode =
          financialPeriodCode(DateTime.parse(row.rawDate!), cutoffDay);
    }
    return rows;
  }

  // ── Goal parsing ──────────────────────────────────────────────────────────

  Future<List<_GoalRow>> _parseGoalRows(Uint8List bytes) async {
    final excel = Excel.decodeBytes(bytes);
    final sheet = excel.tables['Goals'];
    if (sheet == null) {
      throw Exception('No "Goals" sheet found. Use the Goals template.');
    }

    final rows = <_GoalRow>[];

    for (var i = 1; i < sheet.rows.length; i++) {
      final r = sheet.rows[i];
      if (sheetRowIsBlank(r)) continue;

      final row = _GoalRow(
        rowNumber: i + 1,
        goalName: _nonEmpty(_cellStr(r, 0)),
        targetAmount: _cellInt(r, 1),
        startDate: _cellDate(r, 2),
        targetDate: _cellDate(r, 3),
        goalCategory: _nonEmpty(_cellStr(r, 4)),
        notes: _nonEmpty(_cellStr(r, 5)),
      );
      rows.add(row);

      if (row.goalName == null) {
        row._error = 'goal_name is required'; continue;
      }
      if (row.targetAmount == null || row.targetAmount! <= 0) {
        row._error = 'target_amount must be a positive number'; continue;
      }
      if (row.startDate == null || DateTime.tryParse(row.startDate!) == null) {
        row._error = 'Invalid start_date "${row.startDate ?? ''}"'; continue;
      }
      if (row.targetDate != null && DateTime.tryParse(row.targetDate!) == null) {
        row._error = 'Invalid target_date "${row.targetDate}"'; continue;
      }
    }
    return rows;
  }

  // ── Confirm & import ──────────────────────────────────────────────────────

  Future<void> _confirmImport() async {
    if (_validCount == 0) return;
    final count = _validCount;

    final isOpening = _templateType == _TemplateType.openingBalances;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isOpening ? 'Set Opening Balances' : 'Confirm Import'),
        content: isOpening
            ? _openingConfirmContent(ctx)
            : Text(
                'Import $count ${_templateType.label.toLowerCase()} record${count == 1 ? '' : 's'}?'
                '${_errorCount > 0 ? '\n\n$_errorCount row${_errorCount == 1 ? '' : 's'} with errors will be skipped.' : ''}',
              ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Import')),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    setState(() => _isWorking = true);

    try {
      final db = ref.read(databaseProvider);
      final settings = await ref.read(appSettingsProvider.future);
      final now = DateTime.now().toIso8601String();

      switch (_templateType) {
        case _TemplateType.openingBalances:
          await _importOpeningBalances(db, settings.cutoffDay, now);
        case _TemplateType.transactions:
          await _importTransactions(db, settings.cutoffDay, now);
        case _TemplateType.investments:
          await _importInvestments(db, settings.cutoffDay, now);
        case _TemplateType.goals:
          await _importGoals(db, now);
      }

      ref.invalidate(transactionsForPeriodProvider);
      ref.invalidate(transactionKpisProvider);
      ref.invalidate(allBudgetProgressProvider);

      if (mounted) {
        setState(() {
          _parsed = false;
          _pickedFileName = null;
          _txRows = [];
          _invRows = [];
          _goalRows = [];
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Imported $count record${count == 1 ? '' : 's'} successfully.',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Import failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isWorking = false);
    }
  }

  /// The opening-balance confirmation. Every other import only adds rows, so a
  /// count is enough; this one *replaces* a setting that every net-worth figure
  /// in the app is computed from, so it shows the before and after explicitly
  /// rather than asking the user to trust a number they cannot see.
  Widget _openingConfirmContent(BuildContext ctx) {
    final theme = Theme.of(ctx);
    final cash = _openingCash;
    final invs = _invRows.where((r) => r.isValid).toList();
    final invTotal = invs.fold<int>(0, (sum, r) => sum + r.amount!);
    final hasCash = cash != null && cash.isValid;

    final children = <Widget>[];

    if (hasCash) {
      children.add(_DiffRow(
        label: 'Opening cash balance',
        before: formatRupiah(_obBeforeBalance),
        after: formatRupiah(cash.amount!),
      ));
      children.add(_DiffRow(
        label: 'Opening balance date',
        before: _obBeforeDate.isEmpty
            ? '—'
            : formatTableDate(fromIsoDate(_obBeforeDate)),
        after: formatTableDate(fromIsoDate(cash.rawDate!)),
      ));
    }

    if (invs.isNotEmpty) {
      children.add(_DiffRow(
        label: 'Opening investments',
        before: 'none added',
        after: '${invs.length} holding${invs.length == 1 ? '' : 's'} · '
            '${formatRupiah(invTotal)}',
      ));
    }

    // Moving the date forward excludes everything dated before it from net
    // worth. Name the count — the manual form warns about this, a bulk import
    // would otherwise not.
    final movesForward = hasCash &&
        _obBeforeDate.isNotEmpty &&
        cash.rawDate!.compareTo(_obBeforeDate) > 0;
    if (movesForward && _txBeforeNewObDate > 0) {
      children.add(const SizedBox(height: 12));
      children.add(_WarnBox(
        text: '$_txBeforeNewObDate existing transaction'
            '${_txBeforeNewObDate == 1 ? '' : 's'} dated before '
            'the new opening balance date will stop counting toward net worth.',
      ));
    }

    if (_errorCount > 0) {
      children.add(const SizedBox(height: 12));
      children.add(Text(
        '$_errorCount row${_errorCount == 1 ? '' : 's'} with errors will be skipped.',
        style: theme.textTheme.bodySmall,
      ));
    }

    children.add(const SizedBox(height: 12));
    children.add(Text(
      'The cash balance replaces the current setting. The holdings are added.',
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
      ),
    ));

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }

  /// Returns the group key used to merge investment split rows into one transaction.
  /// Only rows with the same date, type, instrument name, and description share a group.
  String _invGroupKey(_TxRow r) =>
      '${r.rawDate}::${r.type}::${r.instrumentName!.toLowerCase()}::${(r.description ?? '').toLowerCase()}';

  Future<void> _importTransactions(dynamic db, int cutoffDay, String now) async {
    final valid = _txRows.where((r) => r.isValid).toList();

    final uniqueCodes = valid.map((r) => r.periodCode!).toSet();
    for (final code in uniqueCodes) {
      final start = periodStartFromCode(code, cutoffDay);
      final end = periodEndFromCode(code, cutoffDay);
      final year = financialYearFromCode(code);
      await db.customStatement(
        'INSERT OR IGNORE INTO financial_periods(period_code, start_date, end_date, financial_year) VALUES(?,?,?,?)',
        [code, toIsoDate(start), toIsoDate(end), year],
      );
    }

    // Build investment-split groups.
    // Investment rows WITH an instrument name are grouped by _invGroupKey.
    // Multiple rows sharing a key → one shared transaction, N investment_records.
    final Map<String, List<int>> invGroups = {};
    for (var i = 0; i < valid.length; i++) {
      final row = valid[i];
      if (row.isInvestment && row.instrumentName != null) {
        (invGroups[_invGroupKey(row)] ??= []).add(i);
      }
    }
    final Set<int> groupedIndices = {
      for (final idxList in invGroups.values) ...idxList,
    };

    final createdCatMap = <String, String>{};
    final createdInstrMap = <String, String>{};
    final processedGroups = <String>{};

    for (var i = 0; i < valid.length; i++) {
      final row = valid[i];

      // ── Auto-create category (INCOME/EXPENSE only) ───────────────────────
      if (row.categoryWillBeCreated &&
          row.categoryName != null &&
          (row.type == 'INCOME' || row.type == 'EXPENSE')) {
        final key = '${row.categoryName!.toLowerCase()}::${row.type}';
        if (createdCatMap.containsKey(key)) {
          row.categoryId = createdCatMap[key];
        } else {
          final existing = await db.customSelect(
            'SELECT category_id FROM categories WHERE LOWER(name) = LOWER(?) AND type = ?',
            variables: [Variable(row.categoryName!.trim()), Variable(row.type!)],
          ).get();
          String catId;
          if (existing.isNotEmpty) {
            catId = existing.first.read<String>('category_id');
          } else {
            catId = 'cat_import_${DateTime.now().millisecondsSinceEpoch}_$i';
            await db.customStatement(
              'INSERT INTO categories(category_id, name, type, is_active) VALUES(?,?,?,1)',
              [catId, row.categoryName!.trim(), row.type],
            );
          }
          row.categoryId = catId;
          createdCatMap[key] = catId;
        }
      }

      // ── Auto-create subcategory ──────────────────────────────────────────
      if (row.subcategoryWillBeCreated &&
          row.subcategoryName != null &&
          row.categoryId != null) {
        final existingSubs = await db.customSelect(
          'SELECT subcategory_id FROM subcategories WHERE category_id = ? AND LOWER(name) = LOWER(?)',
          variables: [Variable(row.categoryId!), Variable(row.subcategoryName!.trim())],
        ).get();
        String subId;
        if (existingSubs.isNotEmpty) {
          subId = existingSubs.first.read<String>('subcategory_id');
        } else {
          subId = 'sub_import_${DateTime.now().millisecondsSinceEpoch}_$i';
          await db.customStatement(
            'INSERT INTO subcategories(subcategory_id, category_id, name, is_active) VALUES(?,?,?,1)',
            [subId, row.categoryId, row.subcategoryName!.trim()],
          );
        }
        row.subcategoryId = subId;
      }

      // ── Plain transaction (no investment record) ─────────────────────────
      if (!groupedIndices.contains(i)) {
        final txId = _uuid.v4();
        await db.customStatement(
          'INSERT INTO transactions(transaction_id, transaction_date, type, category_id, subcategory_id, description, amount, period_code, notes, created_at, updated_at) VALUES(?,?,?,?,?,?,?,?,?,?,?)',
          [txId, row.rawDate, row.type, row.categoryId, row.subcategoryId, row.description, row.amount, row.periodCode, row.notes, now, now],
        );
        continue;
      }

      // ── Investment row with instrument → grouped split path ──────────────
      final groupKey = _invGroupKey(row);
      if (processedGroups.contains(groupKey)) continue;
      processedGroups.add(groupKey);

      final groupRows =
          invGroups[groupKey]!.map((idx) => valid[idx]).toList();
      final totalAmount =
          groupRows.fold<int>(0, (sum, r) => sum + r.amount!);

      // Resolve instrument (create once per unique name)
      final instrLower = row.instrumentName!.toLowerCase();
      String instrumentId;
      if (createdInstrMap.containsKey(instrLower)) {
        instrumentId = createdInstrMap[instrLower]!;
      } else if (row.instrumentId != null) {
        instrumentId = row.instrumentId!;
        createdInstrMap[instrLower] = instrumentId;
      } else {
        // Double-check DB in case another row already inserted it
        final existingInstrs = await db.customSelect(
          'SELECT investment_id FROM investments WHERE LOWER(investment_name) = LOWER(?)',
          variables: [Variable(row.instrumentName!.trim())],
        ).get();
        if (existingInstrs.isNotEmpty) {
          instrumentId = existingInstrs.first.read<String>('investment_id');
        } else {
          final newId = _uuid.v4();
          final instrType = (row.instrumentType ?? '').trim().isNotEmpty
              ? row.instrumentType!.trim()
              : 'Other';
          await db.customStatement(
            'INSERT INTO investments(investment_id, investment_name, investment_type, notes, created_at, updated_at) VALUES(?,?,?,?,?,?)',
            [newId, row.instrumentName!.trim(), instrType, null, now, now],
          );
          instrumentId = newId;
        }
        createdInstrMap[instrLower] = instrumentId;
      }

      // Create the shared transaction (total of all split amounts)
      final txId = _uuid.v4();
      await db.customStatement(
        'INSERT INTO transactions(transaction_id, transaction_date, type, category_id, subcategory_id, description, amount, period_code, notes, created_at, updated_at) VALUES(?,?,?,?,?,?,?,?,?,?,?)',
        [txId, row.rawDate, row.type, null, null, row.description, totalAmount, row.periodCode, row.notes, now, now],
      );

      // Create one investment_record per row in the group
      final recordType =
          row.type == 'INVESTMENT_CONTRIBUTION' ? 'CONTRIBUTION' : 'WITHDRAWAL';
      for (final grRow in groupRows) {
        final recordId = _uuid.v4();
        await db.customStatement(
          'INSERT INTO investment_records(investment_record_id, investment_id, transaction_id, record_type, investment_date, amount, goal_id, notes, created_at, updated_at) VALUES(?,?,?,?,?,?,?,?,?,?)',
          [recordId, instrumentId, txId, recordType, grRow.rawDate, grRow.amount, grRow.goalId, grRow.notes, now, now],
        );
      }
    }
  }

  Future<void> _importInvestments(dynamic db, int cutoffDay, String now) async {
    final valid = _invRows.where((r) => r.isValid).toList();

    final uniqueCodes = valid.map((r) => r.periodCode!).toSet();
    for (final code in uniqueCodes) {
      final start = periodStartFromCode(code, cutoffDay);
      final end = periodEndFromCode(code, cutoffDay);
      final year = financialYearFromCode(code);
      await db.customStatement(
        'INSERT OR IGNORE INTO financial_periods(period_code, start_date, end_date, financial_year) VALUES(?,?,?,?)',
        [code, toIsoDate(start), toIsoDate(end), year],
      );
    }

    final createdInstrMap = <String, String>{};

    for (var i = 0; i < valid.length; i++) {
      final row = valid[i];

      String instrumentId;
      if (row.instrumentId != null) {
        instrumentId = row.instrumentId!;
      } else {
        final nameLower = row.instrumentName!.toLowerCase();
        if (createdInstrMap.containsKey(nameLower)) {
          instrumentId = createdInstrMap[nameLower]!;
        } else {
          final existingInstrs = await db.customSelect(
            'SELECT investment_id FROM investments WHERE LOWER(investment_name) = LOWER(?)',
            variables: [Variable(row.instrumentName!.trim())],
          ).get();
          if (existingInstrs.isNotEmpty) {
            instrumentId = existingInstrs.first.read<String>('investment_id');
          } else {
            final newInstrId = _uuid.v4();
            final instrType = (row.instrumentType ?? '').trim().isNotEmpty
                ? row.instrumentType!.trim()
                : 'Other';
            await db.customStatement(
              'INSERT INTO investments(investment_id, investment_name, investment_type, notes, created_at, updated_at) VALUES(?,?,?,?,?,?)',
              [newInstrId, row.instrumentName!.trim(), instrType, null, now, now],
            );
            instrumentId = newInstrId;
          }
          createdInstrMap[nameLower] = instrumentId;
        }
      }

      final recordId = _uuid.v4();
      // OPENING_BALANCE books a pre-existing holding — no cash moved, so no
      // transaction is written and transaction_id stays null.
      final isOpening = row.recordType == 'OPENING_BALANCE';
      final txId = isOpening ? null : _uuid.v4();

      if (!isOpening) {
        final txType = row.recordType == 'CONTRIBUTION'
            ? 'INVESTMENT_CONTRIBUTION'
            : 'INVESTMENT_WITHDRAWAL';

        await db.customStatement(
          'INSERT INTO transactions(transaction_id, transaction_date, type, category_id, subcategory_id, description, amount, period_code, notes, created_at, updated_at) VALUES(?,?,?,?,?,?,?,?,?,?,?)',
          [txId, row.rawDate, txType, null, null, null, row.amount, row.periodCode, null, now, now],
        );
      }

      await db.customStatement(
        'INSERT INTO investment_records(investment_record_id, investment_id, transaction_id, record_type, investment_date, amount, goal_id, notes, created_at, updated_at) VALUES(?,?,?,?,?,?,?,?,?,?)',
        [recordId, instrumentId, txId, row.recordType, row.rawDate, row.amount, row.goalId, row.notes, now, now],
      );
    }
  }

  /// Writes the cash setting first, then the holdings through the ordinary
  /// investment path — those rows already carry `record_type` OPENING_BALANCE,
  /// so [_importInvestments] books them with no cash transaction.
  Future<void> _importOpeningBalances(
    dynamic db,
    int cutoffDay,
    String now,
  ) async {
    final cash = _openingCash;
    if (cash != null && cash.isValid) {
      await db.settingsDao.setOpeningCashBalance(cash.amount!);
      await db.settingsDao.setOpeningBalanceDate(cash.rawDate!);
      ref.invalidate(appSettingsProvider);
    }
    if (_invRows.any((r) => r.isValid)) {
      await _importInvestments(db, cutoffDay, now);
    }
  }

  Future<void> _importGoals(dynamic db, String now) async {
    final valid = _goalRows.where((r) => r.isValid).toList();
    for (final row in valid) {
      final goalId = _uuid.v4();
      await db.customStatement(
        "INSERT INTO goals(goal_id, goal_name, goal_category, target_amount, start_date, target_date, status, auto_complete_suspended, notes, created_at, updated_at) VALUES(?,?,?,?,?,?,'IN_PROGRESS',0,?,?,?)",
        [goalId, row.goalName, row.goalCategory, row.targetAmount, row.startDate, row.targetDate, row.notes, now, now],
      );
    }
  }

  // ── Cell readers ──────────────────────────────────────────────────────────
  // Thin aliases over sheet_cells.dart, which the opening-balance sheet parser
  // shares. Kept as statics so the call sites below read unchanged.

  static String? _cellStr(List<Data?> row, int col) => sheetStr(row, col);
  static String? _nonEmpty(String? s) => sheetNonEmpty(s);
  static int? _cellInt(List<Data?> row, int col) => sheetInt(row, col);
  static String? _cellDate(List<Data?> row, int col) => sheetDate(row, col);

  // ── Build ─────────────────────────────────────────────────────────────────

  String? _newItemNote() {
    switch (_templateType) {
      case _TemplateType.openingBalances:
        final parts = <String>[];
        if (_openingCash?.isValid ?? false) {
          parts.add('opening cash balance will be set to '
              '${formatRupiah(_openingCash!.amount!)}');
        }
        final newI =
            _invRows.where((r) => r.isValid && r.instrumentWillBeCreated).length;
        if (newI > 0) {
          parts.add('$newI new instrument${newI == 1 ? '' : 's'} will be created');
        }
        if (parts.isEmpty) return null;
        final joined = parts.join('; ');
        return '${joined[0].toUpperCase()}${joined.substring(1)}.';
      case _TemplateType.transactions:
        final newCats = _txRows
            .where((r) => r.isValid && r.categoryWillBeCreated)
            .map((r) => '${r.categoryName!.toLowerCase()}::${r.type}')
            .toSet()
            .length;
        final newSubs = _txRows
            .where((r) => r.isValid && r.subcategoryWillBeCreated)
            .length;
        final newInstrs = _txRows
            .where((r) => r.isValid && r.instrumentWillBeCreated)
            .map((r) => r.instrumentName!.toLowerCase())
            .toSet()
            .length;
        final goalsNotFound = _txRows
            .where((r) => r.isValid && r.goalNotFound)
            .map((r) => r.goalName!.toLowerCase())
            .toSet()
            .length;
        final parts = <String>[];
        if (newCats > 0) parts.add('$newCats new categor${newCats == 1 ? 'y' : 'ies'}');
        if (newSubs > 0) parts.add('$newSubs new sub-categor${newSubs == 1 ? 'y' : 'ies'}');
        if (newInstrs > 0) parts.add('$newInstrs new investment instrument${newInstrs == 1 ? '' : 's'}');
        String? note =
            parts.isNotEmpty ? '${parts.join(', ')} will be created.' : null;
        if (goalsNotFound > 0) {
          final warn =
              '$goalsNotFound goal${goalsNotFound == 1 ? '' : 's'} not found — goal links will be skipped.';
          note = note != null ? '$note $warn' : warn;
        }
        return note;
      case _TemplateType.investments:
        final n = _invRows.where((r) => r.isValid && r.instrumentWillBeCreated).length;
        return n > 0 ? '$n new instrument${n == 1 ? '' : 's'} will be created.' : null;
      case _TemplateType.goals:
        return null;
    }
  }

  List<_ErrorRowData> _errorRows() {
    switch (_templateType) {
      case _TemplateType.openingBalances:
        return [
          if (_openingCash != null && !_openingCash!.isValid)
            _ErrorRowData(_openingCash!.rowNumber, _openingCash!.error!),
          ..._invRows
              .where((r) => !r.isValid)
              .map((r) => _ErrorRowData(r.rowNumber, r.error!)),
        ];
      case _TemplateType.transactions:
        return _txRows.where((r) => !r.isValid).map((r) => _ErrorRowData(r.rowNumber, r.error!)).toList();
      case _TemplateType.investments:
        return _invRows.where((r) => !r.isValid).map((r) => _ErrorRowData(r.rowNumber, r.error!)).toList();
      case _TemplateType.goals:
        return _goalRows.where((r) => !r.isValid).map((r) => _ErrorRowData(r.rowNumber, r.error!)).toList();
    }
  }

  Widget _buildFieldGuide(ThemeData theme) {
    switch (_templateType) {
      case _TemplateType.openingBalances:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sheet "Opening Cash" — one row only',
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 6),
            const _FieldRow(label: 'date', hint: 'YYYY-MM-DD — the day your records begin'),
            const _FieldRow(label: 'amount', hint: 'Liquid cash only: bank, e-wallet, cash in hand. Not investments.'),
            const SizedBox(height: 14),
            Text(
              'Sheet "Opening Investments" — one row per holding',
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 6),
            const _FieldRow(label: 'date', hint: 'YYYY-MM-DD — blank falls back to the Opening Cash date'),
            const _FieldRow(label: 'instrument_name', hint: 'Existing or new instrument name — created automatically if not found'),
            const _FieldRow(label: 'instrument_type', hint: 'Only needed for new instruments: Mutual Fund · Gold · Deposit · Stock · Bond · Other'),
            const _FieldRow(label: 'amount', hint: 'Value of the holding on that date, positive integer in IDR'),
            const _FieldRow(label: 'goal_name', hint: 'Optional — link to an existing active goal'),
            const _FieldRow(label: 'notes', hint: 'Optional'),
            const SizedBox(height: 14),
            const _WarnBox(
              text: 'Do not list the same money in both sheets — a deposito '
                  'entered as cash and as a holding counts twice toward net '
                  'worth. Import this file once: a second import duplicates '
                  'the holdings.',
            ),
          ],
        );
      case _TemplateType.transactions:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            _FieldRow(label: 'date', hint: 'YYYY-MM-DD (e.g. 2026-11-01)'),
            _FieldRow(label: 'type', hint: 'INCOME · EXPENSE · INVESTMENT_CONTRIBUTION · INVESTMENT_WITHDRAWAL'),
            _FieldRow(label: 'amount', hint: 'Positive integer in IDR — for investment splits this is the per-record amount'),
            _FieldRow(label: 'category', hint: 'Required for INCOME/EXPENSE; leave blank for investment types'),
            _FieldRow(label: 'subcategory', hint: 'Optional — created automatically if it does not exist'),
            _FieldRow(label: 'description', hint: 'Optional'),
            _FieldRow(label: 'notes', hint: 'Optional — per investment record'),
            _FieldRow(label: 'investment_instrument', hint: 'Investment instrument name — created automatically if new (required to auto-create an investment record)'),
            _FieldRow(label: 'instrument_type', hint: 'Only needed for new instruments: Mutual Fund · Stock · Gold · Bond · Deposit · Other'),
            _FieldRow(label: 'goal', hint: 'Optional — link to an active goal. Repeat rows with same date/type/instrument/description to split across multiple goals'),
          ],
        );
      case _TemplateType.investments:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            _FieldRow(label: 'date', hint: 'YYYY-MM-DD'),
            _FieldRow(label: 'record_type', hint: 'CONTRIBUTION · WITHDRAWAL · OPENING_BALANCE (a holding you already owned — books no cash movement)'),
            _FieldRow(label: 'instrument_name', hint: 'Existing or new instrument name — created automatically if not found'),
            _FieldRow(label: 'instrument_type', hint: 'Only needed for new instruments: Mutual Fund · Gold · Deposit · Stock · Bond · Other'),
            _FieldRow(label: 'amount', hint: 'Positive integer in IDR'),
            _FieldRow(label: 'goal_name', hint: 'Optional — link a CONTRIBUTION or OPENING_BALANCE to an existing active goal'),
            _FieldRow(label: 'notes', hint: 'Optional'),
          ],
        );
      case _TemplateType.goals:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            _FieldRow(label: 'goal_name', hint: 'Required — unique goal name'),
            _FieldRow(label: 'target_amount', hint: 'Positive integer in IDR (e.g. 30000000)'),
            _FieldRow(label: 'start_date', hint: 'YYYY-MM-DD — when saving begins'),
            _FieldRow(label: 'target_date', hint: 'YYYY-MM-DD — optional deadline'),
            _FieldRow(label: 'goal_category', hint: 'Optional label (e.g. Property, Emergency)'),
            _FieldRow(label: 'notes', hint: 'Optional'),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Import Data')),
      body: _isWorking
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 48),
              children: [
                // Four segments do not fit a phone's width, and a
                // SegmentedButton does not wrap — it overflows. Let it take its
                // natural size and scroll instead.
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SegmentedButton<_TemplateType>(
                    segments: _TemplateType.values
                        .map((t) => ButtonSegment(
                              value: t,
                              label: Text(t.shortLabel),
                            ))
                        .toList(),
                    selected: {_templateType},
                    onSelectionChanged: (s) {
                      setState(() => _templateType = s.first);
                      _resetParsed();
                    },
                  ),
                ),

                const SizedBox(height: 20),

                _StepCard(
                  number: '1',
                  title: 'Download Template',
                  subtitle: _step1Subtitle(),
                  child: FilledButton.icon(
                    onPressed: _downloadTemplate,
                    icon: const Icon(Icons.download_outlined),
                    label: Text('Download ${_templateType.label} Template'),
                  ),
                ),

                const SizedBox(height: 16),

                _StepCard(
                  number: '2',
                  title: 'Fill in the Template',
                  subtitle: 'Open the file in Excel or Google Sheets. Delete the example rows when done.',
                  child: _buildFieldGuide(theme),
                ),

                const SizedBox(height: 16),

                _StepCard(
                  number: '3',
                  title: 'Import File',
                  subtitle: 'Select the filled template to preview and import.',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _pickAndParse,
                        icon: const Icon(Icons.upload_file_outlined),
                        label: const Text('Choose .xlsx File'),
                      ),
                      if (_pickedFileName != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _pickedFileName!,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                          ),
                        ),
                      ],
                      if (_parsed) ...[
                        const SizedBox(height: 16),
                        _ParseSummary(
                          validCount: _validCount,
                          errorCount: _errorCount,
                          newItemNote: _newItemNote(),
                        ),
                        if (_errorCount > 0) ...[
                          const SizedBox(height: 12),
                          _ErrorList(rows: _errorRows()),
                        ],
                        if (_validCount > 0) ...[
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: _confirmImport,
                            icon: const Icon(Icons.check_circle_outline),
                            label: Text(
                              'Import $_validCount Row${_validCount == 1 ? '' : 's'}',
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  String _step1Subtitle() {
    switch (_templateType) {
      case _TemplateType.openingBalances:
        return 'Get the .xlsx template for your starting point: cash on hand '
            'and holdings you already owned.';
      case _TemplateType.transactions:
        return 'Get the .xlsx template pre-filled with your existing categories.';
      case _TemplateType.investments:
        return 'Get the .xlsx template pre-filled with your existing instruments and active goals.';
      case _TemplateType.goals:
        return 'Get the .xlsx template for creating savings goals in bulk.';
    }
  }
}

// ── UI sub-widgets ────────────────────────────────────────────────────────────

/// One "was → will be" line in the opening-balance confirmation.
class _DiffRow extends StatelessWidget {
  final String label;
  final String before;
  final String after;

  const _DiffRow({
    required this.label,
    required this.before,
    required this.after,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.55);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.labelMedium),
          const SizedBox(height: 2),
          Row(
            children: [
              Flexible(
                child: Text(
                  before,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: muted,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Icon(Icons.arrow_forward, size: 13, color: muted),
              ),
              Flexible(
                child: Text(
                  after,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A bordered caution note. Used where an import can quietly change figures the
/// user did not ask it to touch.
class _WarnBox extends StatelessWidget {
  final String text;

  const _WarnBox({required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.error.withValues(alpha: 0.4)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded,
              size: 16, color: theme.colorScheme.error),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: theme.textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  final String number;
  final String title;
  final String subtitle;
  final Widget child;

  const _StepCard({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  child: Text(
                    number,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

class _FieldRow extends StatelessWidget {
  final String label;
  final String hint;

  const _FieldRow({required this.label, required this.hint});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
                fontFamily: 'monospace',
              ),
            ),
          ),
          Expanded(
            child: Text(
              hint,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ParseSummary extends StatelessWidget {
  final int validCount;
  final int errorCount;
  final String? newItemNote;

  const _ParseSummary({
    required this.validCount,
    required this.errorCount,
    this.newItemNote,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _SummaryChip(count: validCount, label: 'ready to import', color: Colors.green, theme: theme),
            if (errorCount > 0)
              _SummaryChip(count: errorCount, label: 'errors', color: Colors.red, theme: theme),
          ],
        ),
        if (newItemNote != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.info_outline, size: 14, color: theme.colorScheme.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  newItemNote!,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final int count;
  final String label;
  final Color color;
  final ThemeData theme;

  const _SummaryChip({
    required this.count,
    required this.label,
    required this.color,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        '$count $label',
        style: theme.textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ErrorList extends StatelessWidget {
  final List<_ErrorRowData> rows;

  const _ErrorList({required this.rows});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Rows with errors (will be skipped):',
          style: theme.textTheme.labelSmall?.copyWith(
            color: Colors.red,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        ...rows.map(
          (r) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Row ${r.rowNumber}  ',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                  ),
                ),
                Expanded(
                  child: Text(
                    r.message,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.red.shade700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
