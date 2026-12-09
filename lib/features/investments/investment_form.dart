import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'package:drift/drift.dart' show Value;

import '../../core/database/app_database.dart';
import '../../core/models/provider_types.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/opening_balance_guard.dart';
import '../../core/utils/period_calculator.dart';
import '../../providers/database_provider.dart';
import 'investment_providers.dart';

const _uuid = Uuid();

/// Add/edit form for investment records (contributions and withdrawals).
/// Also handles adding/editing investment instruments.
/// Pass [editId] to edit a record; pass [editInstrumentId] to edit an instrument.
class InvestmentForm extends ConsumerStatefulWidget {
  final String? editId;
  final String? editInstrumentId;

  const InvestmentForm({super.key, this.editId, this.editInstrumentId});

  @override
  ConsumerState<InvestmentForm> createState() => _InvestmentFormState();
}

class _InvestmentFormState extends ConsumerState<InvestmentForm> {
  // 0 = New Record, 1 = New Instrument
  int _mode = 0;

  // ── Record form state ──
  String _recordType = 'CONTRIBUTION';
  String? _selectedInstrumentId;
  DateTime _recordDate = DateTime.now();
  final _amountCtrl = TextEditingController();
  String? _selectedGoalId;

  /// The name of the record's own goal, kept so a goal that has since been
  /// completed can still be shown and preserved. The dropdown is fed by
  /// activeGoalsProvider, which lists only IN_PROGRESS goals — without this
  /// the link would either crash the form or be silently erased on save.
  String? _loadedGoalName;
  final _recordNotesCtrl = TextEditingController();

  // ── Instrument form state ──
  final _instrNameCtrl = TextEditingController();
  String _instrType = 'Mutual Fund';
  final _instrNotesCtrl = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  bool _saving = false;
  bool _loadingExisting = false;

  static const _investmentTypes = [
    'Mutual Fund',
    'Gold',
    'Deposit',
    'Stock',
    'Bond',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.editInstrumentId != null) {
      _mode = 1;
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _loadExistingInstrument());
    } else if (widget.editId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadExisting());
    }
  }

  Future<void> _loadExisting() async {
    setState(() => _loadingExisting = true);
    try {
      final db = ref.read(databaseProvider);
      final record = await db.investmentDao.getRecordById(widget.editId!);
      if (record == null || !mounted) return;
      final goal = record.goalId == null
          ? null
          : await db.goalDao.getGoalById(record.goalId!);
      if (!mounted) return;
      setState(() {
        _loadedGoalName = goal?.goalName;
        _recordType = record.recordType;
        _selectedInstrumentId = record.investmentId;
        _recordDate = DateTime.parse(record.investmentDate);
        _amountCtrl.text = formatNumber(record.amount);
        _selectedGoalId = record.goalId;
        _recordNotesCtrl.text = record.notes ?? '';
      });
    } finally {
      if (mounted) setState(() => _loadingExisting = false);
    }
  }

  Future<void> _loadExistingInstrument() async {
    setState(() => _loadingExisting = true);
    try {
      final db = ref.read(databaseProvider);
      final inv = await db.investmentDao.getInvestmentById(widget.editInstrumentId!);
      if (inv == null || !mounted) return;
      setState(() {
        _instrNameCtrl.text = inv.investmentName;
        _instrType = inv.investmentType;
        _instrNotesCtrl.text = inv.notes ?? '';
      });
    } finally {
      if (mounted) setState(() => _loadingExisting = false);
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _recordNotesCtrl.dispose();
    _instrNameCtrl.dispose();
    _instrNotesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.editId != null;
    final instrumentsAsync = ref.watch(allInvestmentsProvider);
    final goalsAsync = ref.watch(activeGoalsProvider);

    final isEditingInstrument = widget.editInstrumentId != null;
    String appBarTitle;
    if (isEditingInstrument) {
      appBarTitle = 'Edit Instrument';
    } else if (isEditing) {
      appBarTitle = 'Edit Record';
    } else {
      appBarTitle = 'New Investment';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(appBarTitle),
      ),
      body: _loadingExisting
          ? const Center(child: CircularProgressIndicator())
          : Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (!isEditing && !isEditingInstrument) ...[
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('New Record')),
                  ButtonSegment(value: 1, label: Text('New Instrument')),
                ],
                selected: {_mode},
                onSelectionChanged: (s) => setState(() => _mode = s.first),
              ),
              const SizedBox(height: 20),
            ],
            if (_mode == 0 && !isEditingInstrument)
              _buildRecordForm(instrumentsAsync, goalsAsync)
            else
              _buildInstrumentForm(),
          ],
        ),
      ),
    );
  }

  /// The value the goal dropdown may safely show.
  ///
  /// Null when the selected goal is neither active nor the one this record was
  /// loaded with — a stale id with no matching item would trip
  /// DropdownButton's assertion and take the form down.
  String? _goalDropdownValue(List<GoalItem> goals) {
    if (_selectedGoalId == null) return null;
    if (goals.any((g) => g.goalId == _selectedGoalId)) return _selectedGoalId;
    if (_loadedGoalName != null) return _selectedGoalId;
    return null;
  }

  Widget _buildRecordForm(
    AsyncValue<List<InvestmentItem>> instrumentsAsync,
    AsyncValue<List<GoalItem>> goalsAsync,
  ) {
    final theme = Theme.of(context);
    final instruments = instrumentsAsync.value ?? [];
    final goals = goalsAsync.value ?? [];

    final summaryAsync = ref.watch(instrumentSummaryProvider);
    final selectedSummary = _selectedInstrumentId == null
        ? null
        : summaryAsync.value?.where(
            (s) => s.investmentId == _selectedInstrumentId).firstOrNull;
    final currentBalance = selectedSummary?.investedAmount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Record Type', style: theme.textTheme.labelMedium),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'CONTRIBUTION', label: Text('Contribution')),
            ButtonSegment(value: 'WITHDRAWAL', label: Text('Withdrawal')),
            ButtonSegment(value: 'OPENING_BALANCE', label: Text('Opening')),
          ],
          selected: {_recordType},
          onSelectionChanged: (s) =>
              setState(() => _recordType = s.first),
        ),
        if (_recordType == 'OPENING_BALANCE') ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline,
                    size: 18, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Records a holding you already owned before you started '
                    'tracking. It adds to your portfolio and net worth without '
                    'counting as spending.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),

        Text('Investment Instrument *', style: theme.textTheme.labelMedium),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                ),
                // A DropdownButton asserts if its value is not among its
                // items, taking the whole form down. That happens whenever the
                // cached instrument list is older than the record being
                // edited — after a bulk import, for instance. Showing nothing
                // selected is recoverable; a crash is not.
                value: instruments
                        .any((i) => i.investmentId == _selectedInstrumentId)
                    ? _selectedInstrumentId
                    : null,
                hint: const Text('Select instrument'),
                items: instruments
                    .map((inv) => DropdownMenuItem(
                          value: inv.investmentId,
                          child: Text(inv.investmentName),
                        ))
                    .toList(),
                onChanged: (v) =>
                    setState(() => _selectedInstrumentId = v),
                validator: (v) =>
                    v == null ? 'Please select an instrument' : null,
              ),
            ),
            const SizedBox(width: 8),
            IconButton.outlined(
              icon: const Icon(Icons.add),
              tooltip: 'Add new instrument',
              onPressed: () => _showAddInstrumentDialog(),
            ),
          ],
        ),
        if (currentBalance != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 16,
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                ),
                const SizedBox(width: 8),
                Text(
                  'Current Balance',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
                const Spacer(),
                Text(
                  formatRupiah(currentBalance),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: currentBalance > 0
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurface.withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),

        Text('Date *', style: theme.textTheme.labelMedium),
        const SizedBox(height: 8),
        InkWell(
          onTap: _pickRecordDate,
          borderRadius: BorderRadius.circular(8),
          child: InputDecorator(
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              suffixIcon: Icon(Icons.calendar_today_outlined),
            ),
            child: Text(formatTableDate(_recordDate)),
          ),
        ),
        const SizedBox(height: 16),

        Text('Amount (Rp) *', style: theme.textTheme.labelMedium),
        const SizedBox(height: 8),
        TextFormField(
          controller: _amountCtrl,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            prefixText: 'Rp ',
          ),
          keyboardType: TextInputType.number,
          inputFormatters: [ThousandsSeparatorInputFormatter()],
          validator: (v) {
            final n = int.tryParse((v ?? '').replaceAll('.', ''));
            if (n == null || n <= 0) return 'Enter a valid amount';
            if (_recordType == 'WITHDRAWAL' && currentBalance != null && n > currentBalance) {
              return 'Exceeds current balance (${formatRupiah(currentBalance)})';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        if (_recordType != 'WITHDRAWAL') ...[
          Text('Goal (optional)', style: theme.textTheme.labelMedium),
          const SizedBox(height: 8),
          DropdownButtonFormField<String?>(
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            ),
            value: _goalDropdownValue(goals),
            hint: const Text('No goal (unallocated)'),
            items: [
              const DropdownMenuItem(value: null, child: Text('None')),
              ...goals.map((g) => DropdownMenuItem(
                    value: g.goalId,
                    child: Text(g.goalName),
                  )),
              // The record's own goal, when it is no longer in progress. It
              // belongs in the list: dropping it would crash the form, and
              // quietly replacing it with "None" would erase the link the
              // moment the user pressed Save.
              if (_selectedGoalId != null &&
                  !goals.any((g) => g.goalId == _selectedGoalId))
                DropdownMenuItem(
                  value: _selectedGoalId,
                  child: Text('${_loadedGoalName ?? 'Goal'} (completed)'),
                ),
            ],
            onChanged: (v) => setState(() => _selectedGoalId = v),
          ),
          const SizedBox(height: 16),
        ],

        Text('Notes (optional)', style: theme.textTheme.labelMedium),
        const SizedBox(height: 8),
        TextFormField(
          controller: _recordNotesCtrl,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'Add notes...',
          ),
          maxLines: 3,
        ),
        const SizedBox(height: 24),

        FilledButton(
          onPressed: _saving ? null : _saveRecord,
          child: _saving
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Save Record'),
        ),
      ],
    );
  }

  Widget _buildInstrumentForm() {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Instrument Name *', style: theme.textTheme.labelMedium),
        const SizedBox(height: 8),
        TextFormField(
          controller: _instrNameCtrl,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'e.g. BBCA, Reksa Dana Syailendra',
          ),
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Name is required' : null,
        ),
        const SizedBox(height: 16),

        Text('Type *', style: theme.textTheme.labelMedium),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            contentPadding:
                EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          ),
          value: _instrType,
          items: _investmentTypes
              .map((t) => DropdownMenuItem(value: t, child: Text(t)))
              .toList(),
          onChanged: (v) => setState(() => _instrType = v!),
        ),
        const SizedBox(height: 16),

        Text('Notes (optional)', style: theme.textTheme.labelMedium),
        const SizedBox(height: 8),
        TextFormField(
          controller: _instrNotesCtrl,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'Add notes...',
          ),
          maxLines: 3,
        ),
        const SizedBox(height: 24),

        FilledButton(
          onPressed: _saving ? null : _saveInstrument,
          child: _saving
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Save Instrument'),
        ),
      ],
    );
  }

  Future<void> _pickRecordDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _recordDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _recordDate = picked);
  }

  Future<void> _saveRecord() async {
    if (!_formKey.currentState!.validate()) return;

    // Opening balances are meant to predate tracking, so they are exempt.
    if (_recordType != 'OPENING_BALANCE') {
      if (await guardOpeningBalanceDate(context, ref, _recordDate) ==
          OpeningBalanceChoice.cancel) {
        return;
      }
      if (!mounted) return;
    }
    setState(() => _saving = true);

    try {
      final db = ref.read(databaseProvider);
      final amount = int.parse(_amountCtrl.text.replaceAll('.', ''));
      final dateStr = toIsoDate(_recordDate);
      final now = DateTime.now().toIso8601String();

      // Resolve or create the financial period for the chosen date.
      final cutoffDay = await db.settingsDao.getCutoffDay();
      final periodCode = financialPeriodCode(_recordDate, cutoffDay);
      var period = await db.financialPeriodDao.getPeriodByCode(periodCode);
      if (period == null) {
        final start = periodStartDate(_recordDate, cutoffDay);
        final end = periodEndDate(_recordDate, cutoffDay);
        await db.financialPeriodDao.insertPeriod(
          FinancialPeriodsTableCompanion.insert(
            periodCode: periodCode,
            startDate: toIsoDate(start),
            endDate: toIsoDate(end),
            financialYear: financialYearFromCode(periodCode),
            cutoffDay: cutoffDay,
          ),
        );
        period = await db.financialPeriodDao.getPeriodByCode(periodCode);
      }

      if (period == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'Could not determine financial period. Check Settings.')),
        );
        setState(() => _saving = false);
        return;
      }

      // OPENING_BALANCE books a holding that predates tracking — no cash
      // moved, so it carries no linked transaction.
      final isOpening = _recordType == 'OPENING_BALANCE';
      final txType = _recordType == 'CONTRIBUTION'
          ? 'INVESTMENT_CONTRIBUTION'
          : 'INVESTMENT_WITHDRAWAL';
      final goalId = _recordType != 'WITHDRAWAL' ? _selectedGoalId : null;
      final notes = _recordNotesCtrl.text.trim().isEmpty
          ? null
          : _recordNotesCtrl.text.trim();

      if (widget.editId != null) {
        // ── Edit existing record ──────────────────────────────────────────
        final existingRecord = await db.investmentDao.getRecordById(widget.editId!);
        if (existingRecord == null) throw Exception('Record not found');

        final oldTxId = existingRecord.transactionId;

        await db.transaction(() async {
          String? newTxId = oldTxId;

          if (isOpening) {
            // No cash movement — the record drops its transaction link.
            newTxId = null;
          } else if (oldTxId == null) {
            // Was an opening balance, now moves cash: needs a transaction.
            newTxId = _uuid.v4();
            await db.transactionDao.insertTransaction(
              TransactionsTableCompanion.insert(
                transactionId: newTxId,
                transactionDate: dateStr,
                type: txType,
                amount: amount,
                periodCode: period!.periodCode,
                createdAt: now,
                updatedAt: now,
              ),
            );
          } else {
            final existingTx = await db.transactionDao.getById(oldTxId);
            if (existingTx == null) {
              throw Exception('Linked transaction not found');
            }
            await db.transactionDao.updateTransaction(
              TransactionsTableCompanion(
                transactionId: Value(oldTxId),
                transactionDate: Value(dateStr),
                type: Value(txType),
                amount: Value(amount),
                periodCode: Value(period!.periodCode),
                categoryId: const Value(null),
                subcategoryId: const Value(null),
                description: const Value(null),
                notes: const Value(null),
                recurringId: Value(existingTx.recurringId),
                createdAt: Value(existingTx.createdAt),
                updatedAt: Value(now),
              ),
            );
          }

          // Update the investment record
          await db.investmentDao.updateRecord(
            InvestmentRecordsTableCompanion(
              investmentRecordId: Value(widget.editId!),
              investmentId: Value(_selectedInstrumentId!),
              transactionId: Value(newTxId),
              recordType: Value(_recordType),
              investmentDate: Value(dateStr),
              amount: Value(amount),
              goalId: Value(goalId),
              notes: Value(notes),
              createdAt: Value(existingRecord.createdAt),
              updatedAt: Value(now),
            ),
          );

          // Drop the now-orphaned transaction only after the record has
          // stopped pointing at it, so the FK stays satisfied.
          if (isOpening && oldTxId != null) {
            await db.transactionDao.deleteTransaction(oldTxId);
          }

          // Re-evaluate goal auto-complete on the new goal (if any)
          if (_recordType != 'WITHDRAWAL' && goalId != null) {
            await _evaluateGoalAutoComplete(db, goalId, now);
          }
        });
      } else {
        // ── Insert new record ─────────────────────────────────────────────
        final txId = isOpening ? null : _uuid.v4();
        final recordId = _uuid.v4();

        await db.transaction(() async {
          if (txId != null) {
            await db.transactionDao.insertTransaction(
              TransactionsTableCompanion.insert(
                transactionId: txId,
                transactionDate: dateStr,
                type: txType,
                amount: amount,
                periodCode: period!.periodCode,
                createdAt: now,
                updatedAt: now,
              ),
            );
          }

          await db.investmentDao.insertRecord(
            InvestmentRecordsTableCompanion.insert(
              investmentRecordId: recordId,
              investmentId: _selectedInstrumentId!,
              transactionId: Value(txId),
              recordType: _recordType,
              investmentDate: dateStr,
              amount: amount,
              goalId: Value(goalId),
              notes: Value(notes),
              createdAt: now,
              updatedAt: now,
            ),
          );

          if (_recordType != 'WITHDRAWAL' && goalId != null) {
            await _evaluateGoalAutoComplete(db, goalId, now);
          }
        });
      }

      ref.invalidate(allRecordsProvider);
      ref.invalidate(recordsForPeriodProvider);
      ref.invalidate(recordsForYearProvider);
      ref.invalidate(instrumentSummaryProvider);
      ref.invalidate(investmentKpiTotalProvider);
      ref.invalidate(investmentKpiAllocatedProvider);

      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _evaluateGoalAutoComplete(
    AppDatabase db,
    String goalId,
    String now,
  ) async {
    final goal = await db.goalDao.getGoalById(goalId);
    if (goal != null && goal.autoCompleteSuspended == 1) {
      await db.goalDao.clearSuspension(goalId);
    }
    final balance = await db.goalDao.getLinkedBalance(goalId);
    final gRow = await db.goalDao.getGoalById(goalId);
    if (gRow != null &&
        gRow.status == 'IN_PROGRESS' &&
        gRow.autoCompleteSuspended == 0 &&
        balance >= gRow.targetAmount) {
      await db.goalDao.setCompleted(goalId, now);
    }
  }

  Future<void> _saveInstrument() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      final db = ref.read(databaseProvider);
      final now = DateTime.now().toIso8601String();

      if (widget.editInstrumentId != null) {
        await db.investmentDao.updateInvestment(
          InvestmentsTableCompanion(
            investmentId: Value(widget.editInstrumentId!),
            investmentName: Value(_instrNameCtrl.text.trim()),
            investmentType: Value(_instrType),
            notes: Value(_instrNotesCtrl.text.trim().isEmpty
                ? null
                : _instrNotesCtrl.text.trim()),
            updatedAt: Value(now),
          ),
        );
      } else {
        await db.investmentDao.insertInvestment(
          InvestmentsTableCompanion.insert(
            investmentId: _uuid.v4(),
            investmentName: _instrNameCtrl.text.trim(),
            investmentType: _instrType,
            notes: Value(_instrNotesCtrl.text.trim().isEmpty
                ? null
                : _instrNotesCtrl.text.trim()),
            createdAt: now,
            updatedAt: now,
          ),
        );
      }

      ref.invalidate(allInvestmentsProvider);
      ref.invalidate(instrumentSummaryProvider);

      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showAddInstrumentDialog() {
    final nameCtrl = TextEditingController();
    String type = 'Mutual Fund';
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('New Instrument'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Name *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Name is required'
                      : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: type,
                  decoration: const InputDecoration(
                    labelText: 'Type',
                    border: OutlineInputBorder(),
                  ),
                  items: _investmentTypes
                      .map((t) =>
                          DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) => setDialogState(() => type = v!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final db = ref.read(databaseProvider);
                final now = DateTime.now().toIso8601String();
                final newId = _uuid.v4();
                await db.investmentDao.insertInvestment(
                  InvestmentsTableCompanion.insert(
                    investmentId: newId,
                    investmentName: nameCtrl.text.trim(),
                    investmentType: type,
                    createdAt: now,
                    updatedAt: now,
                  ),
                );
                ref.invalidate(allInvestmentsProvider);
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  setState(() => _selectedInstrumentId = newId);
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
}
