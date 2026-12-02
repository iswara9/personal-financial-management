import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/database/app_database.dart';
import '../../core/models/provider_types.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/period_calculator.dart';
import '../../providers/database_provider.dart';
import '../budget/budget_providers.dart';
import 'transaction_providers.dart';

const _uuid = Uuid();

class _SessionEntry {
  final DateTime date;
  final String type;
  final String categoryName;
  final String? description;
  final int amount;

  const _SessionEntry({
    required this.date,
    required this.type,
    required this.categoryName,
    this.description,
    required this.amount,
  });
}

// ── Screen ────────────────────────────────────────────────────────────────────

class BatchEntryScreen extends ConsumerStatefulWidget {
  const BatchEntryScreen({super.key});

  @override
  ConsumerState<BatchEntryScreen> createState() => _BatchEntryScreenState();
}

class _BatchEntryScreenState extends ConsumerState<BatchEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();

  DateTime _date = DateTime.now().subtract(const Duration(days: 1));
  String _type = 'EXPENSE';
  String? _categoryId;
  String? _categoryName;
  String? _subcategoryId;
  bool _isLoading = false;

  final List<_SessionEntry> _session = [];

  int get _countForDate =>
      _session.where((e) => toIsoDate(e.date) == toIsoDate(_date)).length;

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final catsAsync = ref.watch(categoriesByTypeProvider(_type));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Batch Entry'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(_session.isEmpty
                  ? 'Done'
                  : 'Done (${_session.length})'),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Date selector ───────────────────────────────────────────────
          _buildDateRow(theme),
          const SizedBox(height: 20),

          // ── Form ────────────────────────────────────────────────────────
          _SectionLabel(label: 'Type'),
          const SizedBox(height: 6),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'INCOME', label: Text('Income')),
              ButtonSegment(value: 'EXPENSE', label: Text('Expense')),
            ],
            selected: {_type},
            onSelectionChanged: (s) => setState(() {
              _type = s.first;
              _categoryId = null;
              _categoryName = null;
              _subcategoryId = null;
            }),
          ),
          const SizedBox(height: 16),

          _SectionLabel(label: 'Category'),
          const SizedBox(height: 6),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                catsAsync.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (e, _) => Text('Error: $e'),
                  data: (cats) => DropdownButtonFormField<CategoryItem>(
                    value: cats
                        .where((c) => c.categoryId == _categoryId)
                        .firstOrNull,
                    decoration: _inputDec(),
                    hint: const Text('Select category'),
                    isExpanded: true,
                    items: cats
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text(
                              c.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (c) => setState(() {
                      _categoryId = c?.categoryId;
                      _categoryName = c?.name;
                      _subcategoryId = null;
                    }),
                    validator: (v) => v == null ? 'Required' : null,
                  ),
                ),
                const SizedBox(height: 12),

                if (_categoryId != null)
                  Consumer(
                    builder: (context, ref, _) {
                      final subsAsync = ref.watch(
                        subcategoriesForCategoryProvider(_categoryId!),
                      );
                      return subsAsync.when(
                        loading: () => const SizedBox.shrink(),
                        error: (_, __) => const SizedBox.shrink(),
                        data: (subs) {
                          if (subs.isEmpty) return const SizedBox.shrink();
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _SectionLabel(label: 'Sub-category (Optional)'),
                              const SizedBox(height: 6),
                              DropdownButtonFormField<SubcategoryItem>(
                                value: subs
                                    .where(
                                      (s) =>
                                          s.subcategoryId == _subcategoryId,
                                    )
                                    .firstOrNull,
                                decoration: _inputDec(),
                                hint: const Text('Select sub-category'),
                                isExpanded: true,
                                items: subs
                                    .map(
                                      (s) => DropdownMenuItem(
                                        value: s,
                                        child: Text(s.name),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (s) => setState(
                                  () => _subcategoryId = s?.subcategoryId,
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                          );
                        },
                      );
                    },
                  ),

                _SectionLabel(label: 'Description (Optional)'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _descriptionController,
                  decoration: _inputDec(hint: 'e.g. Busway, Lunch at warung'),
                  textCapitalization: TextCapitalization.sentences,
                ),
                const SizedBox(height: 12),

                _SectionLabel(label: 'Amount'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [ThousandsSeparatorInputFormatter()],
                  decoration: _inputDec(hint: '0', prefix: 'Rp'),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Required';
                    final n = int.tryParse(v.replaceAll('.', ''));
                    if (n == null || n <= 0) return 'Must be greater than 0';
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                FilledButton.icon(
                  onPressed: _isLoading ? null : _add,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.add),
                  label: const Text('Add Transaction'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Session log ─────────────────────────────────────────────────
          if (_session.isNotEmpty) ...[
            const SizedBox(height: 28),
            Row(
              children: [
                Text(
                  'Added this session',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.55),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text('${_session.length}'),
                  labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ],
            ),
            const SizedBox(height: 8),
            ..._buildSessionLog(theme),
          ],

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildDateRow(ThemeData theme) {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: _date,
          firstDate: DateTime(2020),
          lastDate: DateTime.now(),
        );
        if (picked != null) setState(() => _date = picked);
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer.withOpacity(0.4),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: theme.colorScheme.primary.withOpacity(0.3),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.edit_calendar_outlined,
              size: 20,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 10),
            Text(
              formatTableDate(_date),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.primary,
              ),
            ),
            Icon(
              Icons.arrow_drop_down,
              color: theme.colorScheme.primary,
            ),
            const Spacer(),
            if (_countForDate > 0)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$_countForDate added',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildSessionLog(ThemeData theme) {
    final reversed = _session.reversed.toList();
    final dateKeys = <String>[];
    final grouped = <String, List<_SessionEntry>>{};
    for (final e in reversed) {
      final key = toIsoDate(e.date);
      grouped.putIfAbsent(key, () {
        dateKeys.add(key);
        return [];
      }).add(e);
    }

    return dateKeys.expand((key) {
      final entries = grouped[key]!;
      final dayTotal = entries.fold<int>(0, (s, e) {
        return s + (e.type == 'INCOME' ? e.amount : -e.amount);
      });
      return [
        Row(
          children: [
            Text(
              formatTableDate(DateTime.parse(key)),
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.45),
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            Text(
              '${dayTotal >= 0 ? '+' : ''}${formatRupiah(dayTotal)}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: dayTotal >= 0 ? AppColors.income : AppColors.expense,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ...entries.map(
          (e) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    e.description?.isNotEmpty == true
                        ? '${e.description}  ·  ${e.categoryName}'
                        : e.categoryName,
                    style: theme.textTheme.bodySmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${e.type == 'INCOME' ? '+' : '-'}${formatRupiah(e.amount)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: e.type == 'INCOME'
                        ? AppColors.income
                        : AppColors.expense,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        const Divider(height: 16),
      ];
    }).toList();
  }

  InputDecoration _inputDec({String? hint, String? prefix}) => InputDecoration(
        hintText: hint,
        prefixText: prefix != null ? '$prefix  ' : null,
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
      );

  Future<void> _add() async {
    if (!_formKey.currentState!.validate()) return;
    if (_categoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category')),
      );
      return;
    }
    setState(() => _isLoading = true);
    try {
      final db = ref.read(databaseProvider);
      final amount = int.parse(_amountController.text.replaceAll('.', ''));
      final dateStr = toIsoDate(_date);
      final now = DateTime.now().toIso8601String();
      final desc = _descriptionController.text.trim();

      final cutoffDay = await db.settingsDao.getCutoffDay();
      final periodCode = financialPeriodCode(_date, cutoffDay);
      var period = await db.financialPeriodDao.getPeriodByCode(periodCode);
      if (period == null) {
        final start = periodStartDate(_date, cutoffDay);
        final end = periodEndDate(_date, cutoffDay);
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
      if (period == null) throw Exception('Could not resolve period');

      await db.transactionDao.insertTransaction(
        TransactionsTableCompanion.insert(
          transactionId: _uuid.v4(),
          transactionDate: dateStr,
          type: _type,
          amount: amount,
          periodCode: period.periodCode,
          categoryId: Value(_categoryId),
          subcategoryId: Value(_subcategoryId),
          description: Value(desc.isEmpty ? null : desc),
          notes: const Value(null),
          createdAt: now,
          updatedAt: now,
        ),
      );

      ref.invalidate(transactionsForPeriodProvider);
      ref.invalidate(transactionKpisProvider);
      ref.invalidate(allBudgetProgressProvider);

      setState(() {
        _session.add(
          _SessionEntry(
            date: _date,
            type: _type,
            categoryName: _categoryName ?? '',
            description: desc.isEmpty ? null : desc,
            amount: amount,
          ),
        );
        _amountController.clear();
        _descriptionController.clear();
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}

// ── Section Label ─────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) => Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withOpacity(0.65),
              fontWeight: FontWeight.w600,
            ),
      );
}
