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
import '../investments/investment_providers.dart';
import 'import_sheets.dart';
import 'sheet_cells.dart';
import '../transactions/transaction_providers.dart';

const _uuid = Uuid();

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

  /// The goal is not in the database yet but the Goals sheet of this same file
  /// creates it, so the link is resolved after that sheet is written.
  bool goalPending = false;
  String? periodCode;
  bool get isValid => _error == null;
  String? get error => _error;

  /// Types that move cash: these write a row in `transactions`.
  /// OPENING_BALANCE books a holding that was already yours, and OPENING_CASH
  /// is a setting, so neither does.
  bool get writesTransaction =>
      type == 'INCOME' ||
      type == 'EXPENSE' ||
      type == 'INVESTMENT_CONTRIBUTION' ||
      type == 'INVESTMENT_WITHDRAWAL';

  /// Types that write a row in `investment_records`.
  bool get writesInvestmentRecord => kInvestmentTypes.contains(type);

  /// The investment record type this row maps to.
  String? get recordType => switch (type) {
        'INVESTMENT_CONTRIBUTION' => 'CONTRIBUTION',
        'INVESTMENT_WITHDRAWAL' => 'WITHDRAWAL',
        kOpeningBalance => kOpeningBalance,
        _ => null,
      };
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
  /// Which sheet the row is on. One file holds several, so a bare row number
  /// is not enough to find the cell again.
  final String? sheet;
  final int rowNumber;
  final String message;
  const _ErrorRowData(this.rowNumber, this.message, {this.sheet});
}

// ── Screen ────────────────────────────────────────────────────────────────────

class ImportDataScreen extends ConsumerStatefulWidget {
  const ImportDataScreen({super.key});

  @override
  ConsumerState<ImportDataScreen> createState() => _ImportDataScreenState();
}

class _ImportDataScreenState extends ConsumerState<ImportDataScreen> {
  bool _isWorking = false;
  String? _pickedFileName;
  bool _parsed = false;

  List<_TxRow> _txRows = [];
  List<_GoalRow> _goalRows = [];

  /// The settings as they stood when the file was parsed, so the confirmation
  /// can show what an OPENING_CASH row is about to replace. The cash balance is
  /// a setting rather than a record: importing it overwrites, and every
  /// net-worth figure in the app is computed from it.
  int _obBeforeBalance = 0;
  String _obBeforeDate = '';

  /// How many existing transactions fall before a new opening balance date.
  /// Moving that date forward drops them out of net worth, so the confirmation
  /// names the number instead of leaving it to be discovered.
  int _txBeforeNewObDate = 0;

  /// The OPENING_CASH row, if the file has one. At most one is allowed.
  _TxRow? get _openingCashRow {
    for (final r in _txRows) {
      if (r.type == kOpeningCash) return r;
    }
    return null;
  }

  int get _validCount =>
      _txRows.where((r) => r.isValid).length +
      _goalRows.where((r) => r.isValid).length;

  int get _errorCount =>
      _txRows.where((r) => !r.isValid).length +
      _goalRows.where((r) => !r.isValid).length;

  void _resetParsed() {
    setState(() {
      _parsed = false;
      _pickedFileName = null;
      _txRows = [];
      _goalRows = [];
      _txBeforeNewObDate = 0;
    });
  }

  // ── Template generation ───────────────────────────────────────────────────  // ── Template generation ───────────────────────────────────────────────────

  Future<void> _downloadTemplate() async {
    setState(() => _isWorking = true);
    try {
      final db = ref.read(databaseProvider);

      final catRows = await db.customSelect(
        'SELECT name, type FROM categories WHERE is_active = 1 ORDER BY type, name',
      ).get();
      final instrRows = await db.customSelect(
        'SELECT investment_name, investment_type FROM investments ORDER BY investment_name',
      ).get();
      final goalRows = await db.customSelect(
        "SELECT goal_name FROM goals WHERE status = 'IN_PROGRESS' ORDER BY goal_name",
      ).get();

      final bytes = buildImportWorkbook(
        categories: [
          for (final r in catRows)
            (r.read<String>('name'), r.read<String>('type')),
        ],
        instruments: [
          for (final r in instrRows)
            (r.read<String>('investment_name'), r.read<String>('investment_type')),
        ],
        activeGoals: [for (final r in goalRows) r.read<String>('goal_name')],
      );

      await downloadBytes(kImportTemplateFileName, bytes);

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

  // ── File picking & parsing ──  // ── File picking & parsing ────────────────────────────────────────────────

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

      // Goals are read first: a goal named on the Goals sheet can be used by
      // a row on the Transactions sheet of the same file, so the transaction
      // parser needs to know which names are about to exist.
      final goalRows = await _parseGoalRows(bytes);
      final pendingGoalNames = <String>{
        for (final g in goalRows)
          if (g.isValid) g.goalName!.toLowerCase(),
      };

      final txRows = await _parseTxRows(
        bytes,
        db,
        settings.cutoffDay,
        pendingGoalNames: pendingGoalNames,
      );

      // Only matters when the file sets a new opening balance date.
      var txBefore = 0;
      for (final r in txRows) {
        if (r.isValid && r.type == kOpeningCash) {
          txBefore = await db.transactionDao.countBefore(r.rawDate!);
          break;
        }
      }

      setState(() {
        _pickedFileName = file.name;
        _txRows = txRows;
        _goalRows = goalRows;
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

  // ── Transaction parsing ───────────────────────────────────────────────────

  /// The order investment rows must be written in.
  ///
  /// trg_ir_ai checks an instrument's running balance after every insert, and
  /// v_instrument_balance sums every record regardless of date — so a
  /// withdrawal written before the holding that funds it aborts the import
  /// even when the finished state would be perfectly valid. Rows arrive in
  /// whatever order the spreadsheet happens to hold them, commonly with the
  /// opening balances last.
  ///
  /// Opening balances come first whatever their date, since they describe what
  /// was held before tracking began. The rest go in date order, and a
  /// contribution precedes a withdrawal on the same day.
  static int _writeOrder(_TxRow a, _TxRow b) {
    int rank(_TxRow r) => switch (r.type) {
          kOpeningBalance => 0,
          'INVESTMENT_WITHDRAWAL' => 2,
          _ => 1,
        };
    if (rank(a) == 0 || rank(b) == 0) {
      final byRank = rank(a).compareTo(rank(b));
      if (byRank != 0) return byRank;
    }
    final byDate = (a.rawDate ?? '').compareTo(b.rawDate ?? '');
    if (byDate != 0) return byDate;
    return rank(a).compareTo(rank(b));
  }

  /// Flags withdrawals that would overdraw their instrument.
  ///
  /// Checked here so it lands in the preview with the row number on it, rather
  /// than aborting the whole import with a raw SQLite message after the user
  /// has already pressed Import.
  Future<void> _flagOverdrawnWithdrawals(List<_TxRow> rows, dynamic db) async {
    final balances = await db.investmentDao.getInstrumentBalancesByName()
        as Map<String, int>;
    final running = <String, int>{...balances};

    final investmentRows = rows
        .where((r) => r.isValid && r.writesInvestmentRecord && r.instrumentName != null)
        .toList()
      ..sort(_writeOrder);

    for (final row in investmentRows) {
      final key = row.instrumentName!.toLowerCase();
      final before = running[key] ?? 0;
      if (row.type == 'INVESTMENT_WITHDRAWAL') {
        if (row.amount! > before) {
          row._error =
              'Withdrawal of ${formatRupiah(row.amount!)} is more than the '
              '${formatRupiah(before)} held in "${row.instrumentName}" '
              'by ${row.rawDate}';
          continue;
        }
        running[key] = before - row.amount!;
      } else {
        running[key] = before + row.amount!;
      }
    }
  }

  /// [pendingGoalNames] are goals the Goals sheet of the same file is about to
  /// create — lower-cased. A row may link to one of those, so it is resolved
  /// at import time rather than here.
  Future<List<_TxRow>> _parseTxRows(
    Uint8List bytes,
    dynamic db,
    int cutoffDay, {
    Set<String> pendingGoalNames = const {},
  }) async {
    final excel = Excel.decodeBytes(bytes);
    final sheet = excel.tables[kTransactionsSheet];
    if (sheet == null) {
      if (excel.tables[kGoalsSheet] == null) {
        throw Exception(
          'No "$kTransactionsSheet" or "$kGoalsSheet" sheet found. '
          'Use the FinLife import template.',
        );
      }
      return [];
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

    final alreadyOpened =
        await db.investmentDao.getInstrumentNamesWithOpeningBalance();

    final validTypes = kValidImportTypes;
    final rows = <_TxRow>[];

    // OPENING_CASH is a setting, so only one row may carry it. Opening
    // balances are keyed by instrument *and* goal, because splitting one
    // holding across goals uses the same repeated-row convention a
    // contribution does — two rows for the same instrument with no goal is a
    // duplicate, with different goals it is a split.
    var openingCashSeen = 0;
    final openingKeysSeen = <String>{};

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
      if (row.type == kOpeningCash) {
        // Zero is a real answer here — you started with nothing.
        if (row.amount == null || row.amount! < 0) {
          row._error = 'Amount must be zero or a positive number for '
              '$kOpeningCash';
          continue;
        }
        if (++openingCashSeen > 1) {
          row._error = 'Only one $kOpeningCash row is allowed — it is your '
              'opening balance setting, not a record';
          continue;
        }
      } else if (row.amount == null || row.amount! <= 0) {
        row._error = 'Amount must be a positive number'; continue;
      }

      if (row.type == kOpeningBalance) {
        if (row.instrumentName == null) {
          row._error = 'investment_instrument is required for $kOpeningBalance';
          continue;
        }
        final nameLower = row.instrumentName!.toLowerCase();
        if (alreadyOpened.contains(nameLower)) {
          row._error = '"${row.instrumentName}" already has an opening '
              'balance — skipped to avoid double-counting';
          continue;
        }
        // Same instrument twice with no goal, or twice for one goal, is a
        // duplicate. Across different goals it is a deliberate split.
        final key = '$nameLower::${row.goalName?.toLowerCase() ?? ''}';
        if (!openingKeysSeen.add(key)) {
          row._error = row.goalName == null
              ? '"${row.instrumentName}" appears more than once — give each '
                  'row a different goal to split it'
              : '"${row.instrumentName}" appears more than once for '
                  '"${row.goalName}"';
          continue;
        }
      }

      if (kCategoryTypes.contains(row.type)) {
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
      } else if (row.writesInvestmentRecord && row.instrumentName != null) {
        // Look up or mark instrument for creation
        final existingId = instrMap[row.instrumentName!.toLowerCase()];
        if (existingId != null) {
          row.instrumentId = existingId;
        } else {
          row.instrumentWillBeCreated = true;
        }
        // Look up goal (soft warning — does not block import). A goal the
        // Goals sheet of this same file is about to create counts as found;
        // its id is resolved after that sheet is written.
        if (row.goalName != null) {
          final gId = goalMap[row.goalName!.toLowerCase()];
          if (gId != null) {
            row.goalId = gId;
          } else if (pendingGoalNames.contains(row.goalName!.toLowerCase())) {
            row.goalPending = true;
          } else {
            row.goalNotFound = true;
          }
        }
      }

      row.periodCode =
          financialPeriodCode(DateTime.parse(row.rawDate!), cutoffDay);
    }

    await _flagOverdrawnWithdrawals(rows, db);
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

    final cash = _openingCashRow;
    final setsOpeningCash = cash != null && cash.isValid;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Import'),
        content: _confirmContent(ctx, cash: setsOpeningCash ? cash : null),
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

      // One transaction for the whole file. Goals, opening balances and
      // movements arrive together, so a failure part way through must not
      // leave goals created and the transactions that referenced them missing.
      await db.transaction(() async {
        // Goals first: rows on the Transactions sheet may link to a goal this
        // same file creates.
        await _importGoals(db, now);
        await _importTransactions(db, settings.cutoffDay, now);
      });

      ref.invalidate(transactionsForPeriodProvider);
      ref.invalidate(transactionKpisProvider);
      ref.invalidate(allBudgetProgressProvider);
      // An import creates instruments and goals. Leaving these cached means
      // the next screen to read them has a list older than the rows that now
      // reference it — and a dropdown handed a value its items do not contain
      // takes the whole form down.
      ref.invalidate(allInvestmentsProvider);
      ref.invalidate(instrumentSummaryProvider);
      ref.invalidate(activeGoalsProvider);

      if (mounted) {
        _resetParsed();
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

  /// What the import is about to do.
  ///
  /// A row count is enough for anything that only adds rows. An OPENING_CASH
  /// row *replaces* a setting that every net-worth figure in the app is
  /// computed from, so when the file has one the dialog shows the before and
  /// after explicitly rather than asking the user to trust a number they
  /// cannot see.
  Widget _confirmContent(BuildContext ctx, {_TxRow? cash}) {
    final theme = Theme.of(ctx);
    final children = <Widget>[];

    final movements =
        _txRows.where((r) => r.isValid && r.type != kOpeningCash).length;
    final goals = _goalRows.where((r) => r.isValid).length;
    final holdings = _txRows
        .where((r) => r.isValid && r.type == kOpeningBalance)
        .length;

    if (cash != null) {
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

    final adds = <String>[
      if (goals > 0) '$goals goal${goals == 1 ? '' : 's'}',
      if (holdings > 0)
        '$holdings opening holding${holdings == 1 ? '' : 's'}',
      if (movements - holdings > 0)
        '${movements - holdings} transaction'
            '${movements - holdings == 1 ? '' : 's'}',
    ];
    if (adds.isNotEmpty) {
      if (children.isNotEmpty) children.add(const SizedBox(height: 4));
      children.add(Text(
        'Adds ${adds.join(', ')}.',
        style: theme.textTheme.bodyMedium,
      ));
    }

    // Moving the opening date forward excludes everything before it from net
    // worth. The manual form warns about this; a bulk import otherwise would
    // not.
    final movesForward = cash != null &&
        _obBeforeDate.isNotEmpty &&
        cash.rawDate!.compareTo(_obBeforeDate) > 0;
    if (movesForward && _txBeforeNewObDate > 0) {
      children.add(const SizedBox(height: 12));
      children.add(_WarnBox(
        text: '$_txBeforeNewObDate existing transaction'
            '${_txBeforeNewObDate == 1 ? '' : 's'} dated before the new '
            'opening balance date will stop counting toward net worth.',
      ));
    }

    if (_errorCount > 0) {
      children.add(const SizedBox(height: 12));
      children.add(Text(
        '$_errorCount row${_errorCount == 1 ? '' : 's'} with errors will be skipped.',
        style: theme.textTheme.bodySmall,
      ));
    }

    if (cash != null) {
      children.add(const SizedBox(height: 12));
      children.add(Text(
        'The cash balance replaces the current setting. Everything else is added.',
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
        ),
      ));
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }

  Future<void> _importTransactions(dynamic db, int cutoffDay, String now) async {
    final all = _txRows.where((r) => r.isValid).toList();

    // OPENING_CASH is a setting, not a record: it leaves the row list here and
    // is written once. Importing it replaces what is stored.
    for (final row in all) {
      if (row.type == kOpeningCash) {
        await db.settingsDao.setOpeningCashBalance(row.amount!);
        await db.settingsDao.setOpeningBalanceDate(row.rawDate!);
        ref.invalidate(appSettingsProvider);
      }
    }
    final valid = all.where((r) => r.type != kOpeningCash).toList()
      ..sort(_writeOrder);
    if (valid.isEmpty) return;

    // Goals created by the Goals sheet moments ago now have ids. Rows that
    // named one were parked as `goalPending`; resolve them here.
    if (valid.any((r) => r.goalPending)) {
      final goalDbRows = await db.customSelect(
        "SELECT goal_id, goal_name FROM goals WHERE status = 'IN_PROGRESS'",
      ).get();
      final goalMap = <String, String>{
        for (final r in goalDbRows)
          r.read<String>('goal_name').toLowerCase(): r.read<String>('goal_id'),
      };
      for (final row in valid) {
        if (row.goalPending) {
          row.goalId = goalMap[row.goalName!.toLowerCase()];
        }
      }
    }

    for (final code in valid.map((r) => r.periodCode!).toSet()) {
      final start = periodStartFromCode(code, cutoffDay);
      final end = periodEndFromCode(code, cutoffDay);
      await db.customStatement(
        'INSERT OR IGNORE INTO financial_periods(period_code, start_date, end_date, financial_year) VALUES(?,?,?,?)',
        [code, toIsoDate(start), toIsoDate(end), financialYearFromCode(code)],
      );
    }

    final createdCatMap = <String, String>{};
    final createdInstrMap = <String, String>{};

    for (var i = 0; i < valid.length; i++) {
      final row = valid[i];

      // ── Resolve the category, creating it if new ───────────────────────────
      if (kCategoryTypes.contains(row.type) && row.categoryId == null) {
        final catKey = '${row.categoryName!.toLowerCase()}::${row.type}';
        if (createdCatMap.containsKey(catKey)) {
          row.categoryId = createdCatMap[catKey];
        } else {
          final existing = await db.customSelect(
            'SELECT category_id FROM categories WHERE LOWER(name) = LOWER(?) AND type = ?',
            variables: [Variable(row.categoryName!.trim()), Variable(row.type!)],
          ).get();
          if (existing.isNotEmpty) {
            row.categoryId = existing.first.read<String>('category_id');
          } else {
            final newCatId = 'cat_import_${DateTime.now().millisecondsSinceEpoch}_$i';
            await db.customStatement(
              'INSERT INTO categories(category_id, name, type, is_active) VALUES(?,?,?,1)',
              [newCatId, row.categoryName!.trim(), row.type],
            );
            row.categoryId = newCatId;
          }
          createdCatMap[catKey] = row.categoryId!;
        }
      }

      // ── Resolve the subcategory, creating it if new ────────────────────────
      if (row.categoryId != null &&
          row.subcategoryName != null &&
          row.subcategoryId == null) {
        final existingSubs = await db.customSelect(
          'SELECT subcategory_id FROM subcategories WHERE category_id = ? AND LOWER(name) = LOWER(?)',
          variables: [Variable(row.categoryId!), Variable(row.subcategoryName!.trim())],
        ).get();
        if (existingSubs.isNotEmpty) {
          row.subcategoryId = existingSubs.first.read<String>('subcategory_id');
        } else {
          final subId = 'sub_import_${DateTime.now().millisecondsSinceEpoch}_$i';
          await db.customStatement(
            'INSERT INTO subcategories(subcategory_id, category_id, name, is_active) VALUES(?,?,?,1)',
            [subId, row.categoryId, row.subcategoryName!.trim()],
          );
          row.subcategoryId = subId;
        }
      }

      // ── The transaction ────────────────────────────────────────────────────
      // One per row. An earlier version merged rows that shared a date, type,
      // instrument and description into a single transaction with several
      // investment records hanging off it — but ix_ir_unique_tx allows only one
      // record per transaction, so importing the template's own split example
      // failed with a UNIQUE violation. One transaction per row totals the same
      // cash and needs no schema change.
      String? txId;
      if (row.writesTransaction) {
        txId = _uuid.v4();
        await db.customStatement(
          'INSERT INTO transactions(transaction_id, transaction_date, type, category_id, subcategory_id, description, amount, period_code, notes, created_at, updated_at) VALUES(?,?,?,?,?,?,?,?,?,?,?)',
          [txId, row.rawDate, row.type, row.categoryId, row.subcategoryId,
           row.description, row.amount, row.periodCode, row.notes, now, now],
        );
      }

      // ── The investment record ──────────────────────────────────────────────
      if (!row.writesInvestmentRecord || row.instrumentName == null) continue;

      final instrLower = row.instrumentName!.toLowerCase();
      String instrumentId;
      if (createdInstrMap.containsKey(instrLower)) {
        instrumentId = createdInstrMap[instrLower]!;
      } else if (row.instrumentId != null) {
        instrumentId = row.instrumentId!;
        createdInstrMap[instrLower] = instrumentId;
      } else {
        // Check again in case an earlier row in this same import made it.
        final existing = await db.customSelect(
          'SELECT investment_id FROM investments WHERE LOWER(investment_name) = LOWER(?)',
          variables: [Variable(row.instrumentName!.trim())],
        ).get();
        if (existing.isNotEmpty) {
          instrumentId = existing.first.read<String>('investment_id');
        } else {
          instrumentId = _uuid.v4();
          final instrType = (row.instrumentType ?? '').trim().isNotEmpty
              ? row.instrumentType!.trim()
              : 'Other';
          await db.customStatement(
            'INSERT INTO investments(investment_id, investment_name, investment_type, notes, created_at, updated_at) VALUES(?,?,?,?,?,?)',
            [instrumentId, row.instrumentName!.trim(), instrType, null, now, now],
          );
        }
        createdInstrMap[instrLower] = instrumentId;
      }

      // OPENING_BALANCE books a holding that was already yours: no money moved,
      // so transaction_id stays null.
      await db.customStatement(
        'INSERT INTO investment_records(investment_record_id, investment_id, transaction_id, record_type, investment_date, amount, goal_id, notes, created_at, updated_at) VALUES(?,?,?,?,?,?,?,?,?,?)',
        [_uuid.v4(), instrumentId, txId, row.recordType!, row.rawDate,
         row.amount, row.goalId, row.notes, now, now],
      );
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
    final parts = <String>[];

    final cash = _openingCashRow;
    if (cash != null && cash.isValid) {
      parts.add('opening cash balance will be set to '
          '${formatRupiah(cash.amount!)}');
    }

    final newCats = _txRows
        .where((r) => r.isValid && r.categoryWillBeCreated)
        .map((r) => '${r.categoryName!.toLowerCase()}::${r.type}')
        .toSet()
        .length;
    final newSubs =
        _txRows.where((r) => r.isValid && r.subcategoryWillBeCreated).length;
    final newInstrs = _txRows
        .where((r) => r.isValid && r.instrumentWillBeCreated)
        .map((r) => r.instrumentName!.toLowerCase())
        .toSet()
        .length;

    if (newCats > 0) {
      parts.add('$newCats new categor${newCats == 1 ? 'y' : 'ies'} will be created');
    }
    if (newSubs > 0) {
      parts.add('$newSubs new sub-categor${newSubs == 1 ? 'y' : 'ies'} will be created');
    }
    if (newInstrs > 0) {
      parts.add('$newInstrs new instrument${newInstrs == 1 ? '' : 's'} will be created');
    }

    final goalsNotFound = _txRows
        .where((r) => r.isValid && r.goalNotFound)
        .map((r) => r.goalName!.toLowerCase())
        .toSet()
        .length;

    String? note;
    if (parts.isNotEmpty) {
      final joined = parts.join('; ');
      note = '${joined[0].toUpperCase()}${joined.substring(1)}.';
    }
    if (goalsNotFound > 0) {
      final warn = '$goalsNotFound goal${goalsNotFound == 1 ? '' : 's'} not '
          'found — goal links will be skipped.';
      note = note != null ? '$note $warn' : warn;
    }
    return note;
  }

  /// Errors from both sheets, each labelled with the sheet it came from —
  /// "row 7" means nothing when a file holds more than one sheet.
  List<_ErrorRowData> _errorRows() => [
        for (final r in _txRows)
          if (!r.isValid)
            _ErrorRowData(r.rowNumber, r.error!, sheet: kTransactionsSheet),
        for (final r in _goalRows)
          if (!r.isValid)
            _ErrorRowData(r.rowNumber, r.error!, sheet: kGoalsSheet),
      ];

  Widget _buildFieldGuide(ThemeData theme) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Sheet "$kTransactionsSheet"', style: theme.textTheme.labelLarge),
          const SizedBox(height: 6),
          Text(
            'One row per movement. The type column says what the row does:',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          for (final t in kImportTypes)
            _FieldRow(label: t.value, hint: t.description),
          const SizedBox(height: 12),
          const _FieldRow(label: 'date', hint: 'YYYY-MM-DD (e.g. 2026-11-01)'),
          const _FieldRow(label: 'amount', hint: 'Positive whole rupiah — for a split, the per-record amount'),
          const _FieldRow(label: 'category / subcategory', hint: 'INCOME and EXPENSE only. Created automatically if new'),
          const _FieldRow(label: 'description / notes', hint: 'Optional'),
          const _FieldRow(label: 'investment_instrument', hint: 'Investment types only — created automatically if new'),
          const _FieldRow(label: 'instrument_type', hint: 'Only for a new instrument: Mutual Fund · Gold · Deposit · Stock · Bond · Other'),
          const _FieldRow(label: 'goal', hint: 'Optional. Repeat a row with the same date, type, instrument and description to split one contribution across goals'),
          const SizedBox(height: 16),
          Text('Sheet "$kGoalsSheet"', style: theme.textTheme.labelLarge),
          const SizedBox(height: 6),
          Text(
            'Optional. Goals are created first, so a goal named here can be '
            'used in the goal column above.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          const _FieldRow(label: 'goal_name', hint: 'Required — unique goal name'),
          const _FieldRow(label: 'target_amount', hint: 'Positive whole rupiah (e.g. 30000000)'),
          const _FieldRow(label: 'start_date', hint: 'YYYY-MM-DD — when saving begins'),
          const _FieldRow(label: 'target_date', hint: 'YYYY-MM-DD — optional deadline'),
          const _FieldRow(label: 'goal_category', hint: 'Optional label (e.g. Property, Emergency)'),
          const _FieldRow(label: 'notes', hint: 'Optional'),
          const SizedBox(height: 14),
          const _WarnBox(
            text: 'Do not enter the same money as both OPENING_CASH and '
                'OPENING_BALANCE. Cash and holdings are added together for net '
                'worth, so it would count twice. A holding that already has an '
                'opening balance is skipped rather than doubled.',
          ),
        ],
      );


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
                _StepCard(
                  number: '1',
                  title: 'Download Template',
                  subtitle: 'One file for everything: your starting balances, '
                      'your transactions and your goals. It comes pre-filled '
                      'with your own categories, instruments and goals to copy '
                      'from.',
                  child: FilledButton.icon(
                    onPressed: _downloadTemplate,
                    icon: const Icon(Icons.download_outlined),
                    label: const Text('Download Import Template'),
                  ),
                ),

                const SizedBox(height: 16),

                _StepCard(
                  number: '2',
                  title: 'Fill in the Template',
                  subtitle: 'Open it in Excel or Google Sheets. Fill only the '
                      'rows you need and delete the examples when done.',
                  child: _buildFieldGuide(theme),
                ),

                const SizedBox(height: 16),

                _StepCard(
                  number: '3',
                  title: 'Import File',
                  subtitle: 'Choose the filled file to preview and import.',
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
                  // Naming the sheet matters now that one file holds several:
                  // "row 7" alone does not say which tab to open.
                  r.sheet == null
                      ? 'Row ${r.rowNumber}  '
                      : '${r.sheet}, row ${r.rowNumber}  ',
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
