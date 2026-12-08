import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../core/database/app_database.dart';
import '../../core/models/provider_types.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/period_calculator.dart';
import '../../providers/database_provider.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/opening_balance_guard.dart';
import '../../providers/settings_provider.dart';
import '../spending_planner/spending_planner_providers.dart';
import '../budget/budget_providers.dart';
import '../dashboard/spending_allocation_providers.dart';
import 'transaction_providers.dart';

const _uuid = Uuid();

/// Add/edit form for INCOME and EXPENSE transactions.
/// Investment transactions are created/edited from the Investments screen only.
class TransactionForm extends ConsumerStatefulWidget {
  final String? editId;
  final String? duplicateFromId;

  /// Pre-tags the transaction to a spending plan.
  final String? bucketListId;

  /// The bucket-list item this expense fulfils. When set, the form prefills
  /// from the item and links the saved transaction back to it, which is what
  /// turns "tick the item off" into a real expense.
  final String? bucketListItemId;

  const TransactionForm({
    super.key,
    this.editId,
    this.duplicateFromId,
    this.bucketListId,
    this.bucketListItemId,
  });

  @override
  ConsumerState<TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends ConsumerState<TransactionForm> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();

  String _type = 'EXPENSE';
  DateTime _date = DateTime.now();
  List<DateTime> _multiDates = [];
  bool _multiDateMode = false;
  String? _categoryId;
  String? _subcategoryId;
  String? _bucketListId;

  /// Per-transaction needs/wants override. Only ever set when the chosen
  /// category chain classifies nothing — see [_SpendingBucketField].
  String? _spendingBucket;

  bool _isLoading = false;

  bool get _isEditing => widget.editId != null;

  @override
  void initState() {
    super.initState();
    _bucketListId = widget.bucketListId;
    if (widget.editId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadExisting());
    } else if (widget.duplicateFromId != null) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _loadForDuplicate());
    } else if (widget.bucketListItemId != null) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _loadFromBucketItem());
    }
  }

  /// Prefills from the bucket-list item being ticked off: its name becomes the
  /// description and its estimate becomes the starting amount, so the common
  /// case is "check the figure, hit save".
  Future<void> _loadFromBucketItem() async {
    final db = ref.read(databaseProvider);
    final item = await db.bucketListDao.getItemById(widget.bucketListItemId!);
    if (item == null || !mounted) return;
    setState(() {
      _type = 'EXPENSE';
      _descriptionController.text = item.name;
      if (item.estimatedCost > 0) {
        _amountController.text = formatNumber(item.estimatedCost);
      }
    });
  }

  Future<void> _loadExisting() async {
    final db = ref.read(databaseProvider);
    final tx = await db.transactionDao.getById(widget.editId!);
    if (tx == null || !mounted) return;
    setState(() {
      _type = tx.type;
      _date = DateTime.parse(tx.transactionDate);
      _categoryId = tx.categoryId;
      _subcategoryId = tx.subcategoryId;
      _descriptionController.text = tx.description ?? '';
      _amountController.text = formatNumber(tx.amount);
      _notesController.text = tx.notes ?? '';
      _bucketListId = tx.bucketListId;
      _spendingBucket = tx.spendingBucket;
    });
  }

  Future<void> _loadForDuplicate() async {
    final db = ref.read(databaseProvider);
    final tx = await db.transactionDao.getById(widget.duplicateFromId!);
    if (tx == null || !mounted) return;
    setState(() {
      _type = tx.type;
      // Keep today as the default date, not the original
      _categoryId = tx.categoryId;
      _subcategoryId = tx.subcategoryId;
      _descriptionController.text = tx.description ?? '';
      _amountController.text = formatNumber(tx.amount);
      _notesController.text = tx.notes ?? '';
      _bucketListId = tx.bucketListId;
    });
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(appSettingsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
        title: Text(
          _isEditing
              ? 'Edit Transaction'
              : widget.duplicateFromId != null
                  ? 'Duplicate Transaction'
                  : 'Add Transaction',
        ),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _save,
            child: Text(_isEditing ? 'Update' : 'Save'),
          ),
        ],
      ),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (settings) => _buildForm(settings),
      ),
    );
  }

  Widget _buildForm(AppSettings settings) {
    final periodCode = financialPeriodCode(_date, settings.cutoffDay);
    final startDate = periodStartDate(_date, settings.cutoffDay);
    final endDate = periodEndDate(_date, settings.cutoffDay);

    final catsAsync = ref.watch(categoriesByTypeProvider(_type));

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Type selector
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
              _subcategoryId = null;
            }),
          ),
          const SizedBox(height: 20),

          // Date (single or multi)
          Row(
            children: [
              const Expanded(child: _SectionLabel(label: 'Date')),
              if (!_isEditing)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Multiple dates',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withOpacity(0.6),
                          ),
                    ),
                    Switch(
                      value: _multiDateMode,
                      onChanged: (v) => setState(() {
                        _multiDateMode = v;
                        if (v && _multiDates.isEmpty) {
                          _multiDates = [_date];
                        }
                      }),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 6),
          if (_multiDateMode)
            _MultiDateField(
              dates: _multiDates,
              onDatesChanged: (d) => setState(() => _multiDates = d),
            )
          else
            _DateField(
              date: _date,
              onChanged: (d) => setState(() => _date = d),
            ),
          const SizedBox(height: 20),

          // Category
          _SectionLabel(label: 'Category'),
          const SizedBox(height: 6),
          catsAsync.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text('Error loading categories: $e'),
            data: (cats) => _DropdownField<CategoryItem>(
              items: cats,
              value: cats.where((c) => c.categoryId == _categoryId).firstOrNull,
              labelFor: (c) => c.name,
              hint: 'Select category',
              onChanged: (c) => setState(() {
                _categoryId = c?.categoryId;
                _subcategoryId = null;
              }),
              validator: (v) => v == null ? 'Please select a category' : null,
            ),
          ),
          const SizedBox(height: 16),

          // Sub-category (shown only if category has subcategories)
          if (_categoryId != null)
            Consumer(
              builder: (context, ref, _) {
                final subsAsync =
                    ref.watch(subcategoriesForCategoryProvider(_categoryId!));
                return subsAsync.when(
                  loading: () => const SizedBox.shrink(),
                  error: (e, _) => const SizedBox.shrink(),
                  data: (subs) {
                    if (subs.isEmpty) return const SizedBox.shrink();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SectionLabel(label: 'Sub-category'),
                        const SizedBox(height: 6),
                        _DropdownField<SubcategoryItem>(
                          items: subs,
                          value: subs
                              .where((s) => s.subcategoryId == _subcategoryId)
                              .firstOrNull,
                          labelFor: (s) => s.name,
                          hint: 'Select sub-category (optional)',
                          onChanged: (s) =>
                              setState(() => _subcategoryId = s?.subcategoryId),
                        ),
                        const SizedBox(height: 16),
                      ],
                    );
                  },
                );
              },
            ),

          // Needs/wants, asked only when the category chain classifies
          // nothing. Income is never bucketed, so it never appears there.
          if (_type == 'EXPENSE')
            _SpendingBucketField(
              categoryId: _categoryId,
              subcategoryId: _subcategoryId,
              value: _spendingBucket,
              onChanged: (v) => setState(() => _spendingBucket = v),
            ),

          // Bucket list tag. A tag, not a category: the transaction keeps its
          // real category everywhere else and merely also rolls up here.
          _BucketListField(
            value: _bucketListId,
            locked: widget.bucketListItemId != null,
            onChanged: (v) => setState(() => _bucketListId = v),
          ),

          // Description
          _SectionLabel(label: 'Description (Optional)'),
          const SizedBox(height: 6),
          TextFormField(
            controller: _descriptionController,
            decoration: _inputDecoration(
              hint: 'Enter description...',
              icon: Icons.edit_note_outlined,
            ),
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: 20),

          // Amount
          _SectionLabel(label: 'Amount'),
          const SizedBox(height: 6),
          TextFormField(
            // Keyed so a test can reach this field by name. Finding it by
            // position broke the moment the form grew another field.
            key: const Key('transaction-amount'),
            controller: _amountController,
            keyboardType: TextInputType.number,
            inputFormatters: [ThousandsSeparatorInputFormatter()],
            decoration: _inputDecoration(
              hint: '0',
              prefix: 'Rp',
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Please enter an amount';
              final n = int.tryParse(v.replaceAll('.', ''));
              if (n == null || n <= 0) return 'Amount must be greater than 0';
              return null;
            },
          ),
          const SizedBox(height: 20),

          // Financial Period (read-only, auto-derived)
          _SectionLabel(label: 'Financial Period'),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_month_outlined, size: 18),
                const SizedBox(width: 8),
                Text(
                  _multiDateMode
                      ? 'Varies by selected dates'
                      : '$periodCode  (${formatTableDate(startDate)} – ${formatTableDate(endDate)})',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Notes
          _SectionLabel(label: 'Notes (Optional)'),
          const SizedBox(height: 6),
          TextFormField(
            controller: _notesController,
            maxLines: 3,
            decoration: _inputDecoration(
              hint: 'Add notes...',
              icon: Icons.notes_outlined,
            ),
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: 32),

          // Save button
          FilledButton(
            onPressed: _isLoading ? null : _save,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(
              _isEditing
                  ? 'Update Transaction'
                  : _multiDateMode && _multiDates.length > 1
                      ? 'Save ${_multiDates.length} Transactions'
                      : 'Save Transaction',
              style: const TextStyle(fontSize: 16),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => context.pop(),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Cancel'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration({
    String? hint,
    IconData? icon,
    String? prefix,
  }) =>
      InputDecoration(
        hintText: hint,
        prefixIcon: icon != null ? Icon(icon, size: 18) : null,
        prefixText: prefix != null ? '$prefix  ' : null,
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      );

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (await guardOpeningBalanceDate(context, ref, _date) ==
        OpeningBalanceChoice.cancel) {
      return;
    }
    if (!mounted) return;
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

      // Resolve or create the financial period for the chosen date.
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

      if (period == null) throw Exception('Could not resolve period $periodCode');

      final desc = _descriptionController.text.trim();
      final notes = _notesController.text.trim();

      if (_isEditing) {
        final existing = await db.transactionDao.getById(widget.editId!);
        if (existing != null) {
          await db.transactionDao.updateTransaction(
            TransactionsTableCompanion(
              transactionId: Value(widget.editId!),
              transactionDate: Value(dateStr),
              type: Value(_type),
              categoryId: Value(_categoryId),
              subcategoryId: Value(_subcategoryId),
              description: Value(desc.isEmpty ? null : desc),
              amount: Value(amount),
              periodCode: Value(period.periodCode),
              notes: Value(notes.isEmpty ? null : notes),
              createdAt: Value(existing.createdAt),
              updatedAt: Value(now),
              recurringId: Value(existing.recurringId),
              bucketListId: Value(_bucketListId),
              spendingBucket: Value(_spendingBucket),
            ),
          );
        }
      } else if (_multiDateMode && _multiDates.isNotEmpty) {
        // Insert one transaction per selected date
        for (final d in _multiDates) {
          final dStr = toIsoDate(d);
          final dPeriodCode = financialPeriodCode(d, cutoffDay);
          var dPeriod = await db.financialPeriodDao.getPeriodByCode(dPeriodCode);
          if (dPeriod == null) {
            final start = periodStartDate(d, cutoffDay);
            final end = periodEndDate(d, cutoffDay);
            await db.financialPeriodDao.insertPeriod(
              FinancialPeriodsTableCompanion.insert(
                periodCode: dPeriodCode,
                startDate: toIsoDate(start),
                endDate: toIsoDate(end),
                financialYear: financialYearFromCode(dPeriodCode),
                cutoffDay: cutoffDay,
              ),
            );
            dPeriod = await db.financialPeriodDao.getPeriodByCode(dPeriodCode);
          }
          if (dPeriod == null) continue;
          await db.transactionDao.insertTransaction(
            TransactionsTableCompanion.insert(
              transactionId: _uuid.v4(),
              transactionDate: dStr,
              type: _type,
              amount: amount,
              periodCode: dPeriod.periodCode,
              categoryId: Value(_categoryId),
              subcategoryId: Value(_subcategoryId),
              description: Value(desc.isEmpty ? null : desc),
              notes: Value(notes.isEmpty ? null : notes),
              createdAt: now,
              updatedAt: now,
              bucketListId: Value(_bucketListId),
              spendingBucket: Value(_spendingBucket),
            ),
          );
        }
      } else {
        final newId = _uuid.v4();
        await db.transactionDao.insertTransaction(
          TransactionsTableCompanion.insert(
            transactionId: newId,
            transactionDate: dateStr,
            type: _type,
            amount: amount,
            periodCode: period.periodCode,
            categoryId: Value(_categoryId),
            subcategoryId: Value(_subcategoryId),
            description: Value(desc.isEmpty ? null : desc),
            notes: Value(notes.isEmpty ? null : notes),
            createdAt: now,
            updatedAt: now,
            bucketListId: Value(_bucketListId),
            spendingBucket: Value(_spendingBucket),
          ),
        );

        // Close the loop: the bucket-list item now points at the expense that
        // fulfilled it, and is ticked off.
        if (widget.bucketListItemId != null) {
          await db.bucketListDao
              .linkItemToTransaction(widget.bucketListItemId!, newId);
        }
      }

      ref.invalidate(transactionsForPeriodProvider);
      ref.invalidate(transactionKpisProvider);
      ref.invalidate(allBudgetProgressProvider);
      // The needs/wants split is derived from these rows.
      ref.invalidate(spendingAllocationProvider);
      ref.invalidate(spendingAllocationForYearProvider);
      ref.invalidate(spendingBreakdownProvider);
      ref.invalidate(spendingBreakdownForYearProvider);
      if (_bucketListId != null || widget.bucketListId != null) {
        ref.invalidate(bucketListsProvider);
        ref.invalidate(bucketListDetailProvider);
        ref.invalidate(bucketListItemsProvider);
        ref.invalidate(bucketListCategorySpendProvider);
        ref.invalidate(bucketListTransactionsProvider);
      }

      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving transaction: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}

// ── Spending Bucket Field ─────────────────────────────────────────────────────

/// Asks "needs or wants?" — but only when nothing else can answer it.
///
/// Renders nothing at all when the chosen category or subcategory already
/// carries a bucket, which is the overwhelming majority of entries. The cost
/// of this control is paid on every transaction; the benefit arrives rarely,
/// so it has to earn its place each time.
///
/// Deliberately offers no way to override a category that *does* classify.
/// Wanting that repeatedly means the category's default is wrong, and the fix
/// belongs in Settings → Categories, once, rather than on every transaction.
class _SpendingBucketField extends ConsumerWidget {
  final String? categoryId;
  final String? subcategoryId;
  final String? value;
  final ValueChanged<String?> onChanged;

  const _SpendingBucketField({
    required this.categoryId,
    required this.subcategoryId,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (categoryId == null) return const SizedBox.shrink();

    final inherited = ref.watch(
      inheritedBucketProvider(
        categoryId: categoryId,
        subcategoryId: subcategoryId,
      ),
    );

    return inherited.maybeWhen(
      orElse: () => const SizedBox.shrink(),
      data: (bucket) {
        // The category chain already answers it — stay out of the way.
        if (bucket != null) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionLabel(label: 'Needs or Wants?'),
            const SizedBox(height: 6),
            SegmentedButton<String?>(
              segments: const [
                ButtonSegment(value: null, label: Text('Skip')),
                ButtonSegment(value: 'NEEDS', label: Text('Needs')),
                ButtonSegment(value: 'WANTS', label: Text('Wants')),
              ],
              selected: {value},
              onSelectionChanged: (s) => onChanged(s.first),
              showSelectedIcon: false,
            ),
            const SizedBox(height: 6),
            Text(
              value == null
                  ? 'This category has no default, so this will show as '
                      'Unclassified until you choose.'
                  : 'Applies to this transaction only.',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.55),
                  ),
            ),
            const SizedBox(height: 20),
          ],
        );
      },
    );
  }
}

// ── Spending Plan Field ───────────────────────────────────────────────────────

/// Optional "part of" tag. Renders nothing at all when the user has no active
/// spending plans, so the form stays as short as it was for everyone who does
/// not use the feature.
///
/// When [locked] the list is fixed — the form was opened from that list's own
/// checklist, so letting the user retag it here would orphan the item link.
class _BucketListField extends ConsumerWidget {
  final String? value;
  final bool locked;
  final ValueChanged<String?> onChanged;

  const _BucketListField({
    required this.value,
    required this.locked,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Archived lists are included only so an already-tagged transaction can
    // still show the list it belongs to.
    final listsAsync = ref.watch(bucketListsProvider());

    return listsAsync.maybeWhen(
      orElse: () => const SizedBox.shrink(),
      data: (all) {
        final selectable = all
            .where((l) => l.status == 'ACTIVE' || l.bucketListId == value)
            .toList();
        if (selectable.isEmpty) return const SizedBox.shrink();

        final current =
            selectable.any((l) => l.bucketListId == value) ? value : null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionLabel(label: 'Part of (Optional)'),
            const SizedBox(height: 6),
            DropdownButtonFormField<String?>(
              initialValue: current,
              isExpanded: true,
              decoration: InputDecoration(
                filled: true,
                fillColor:
                    Theme.of(context).colorScheme.surfaceContainerHighest,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                prefixIcon: const Icon(Icons.local_offer_outlined, size: 18),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                helperText: locked
                    ? 'Set by the spending plan this came from'
                    : 'Groups this under a trip or project',
              ),
              hint: const Text('Not part of a list'),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('Not part of a list'),
                ),
                ...selectable.map(
                  (l) => DropdownMenuItem<String?>(
                    value: l.bucketListId,
                    child: Text(l.name, overflow: TextOverflow.ellipsis),
                  ),
                ),
              ],
              onChanged: locked ? null : onChanged,
            ),
            const SizedBox(height: 20),
          ],
        );
      },
    );
  }
}

// ── Multi-Date Field ──────────────────────────────────────────────────────────

class _MultiDateField extends StatelessWidget {
  final List<DateTime> dates;
  final ValueChanged<List<DateTime>> onDatesChanged;

  const _MultiDateField({required this.dates, required this.onDatesChanged});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sorted = [...dates]..sort();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final d in sorted)
              Chip(
                label: Text(formatTableDate(d)),
                deleteIcon: const Icon(Icons.close, size: 16),
                onDeleted: dates.length > 1
                    ? () {
                        final next = dates.where((x) => x != d).toList();
                        onDatesChanged(next);
                      }
                    : null,
                visualDensity: VisualDensity.compact,
              ),
            ActionChip(
              avatar: const Icon(Icons.add, size: 16),
              label: const Text('Add date'),
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: sorted.lastOrNull ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );
                if (picked != null) {
                  final alreadyIn =
                      dates.any((d) => toIsoDate(d) == toIsoDate(picked));
                  if (!alreadyIn) onDatesChanged([...dates, picked]);
                }
              },
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
        if (dates.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              '${dates.length} transactions will be created',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
      ],
    );
  }
}

// ── Date Field ────────────────────────────────────────────────────────────────

class _DateField extends StatelessWidget {
  final DateTime date;
  final ValueChanged<DateTime> onChanged;

  const _DateField({required this.date, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: DateTime(2020),
          lastDate: DateTime(2100),
        );
        if (picked != null) onChanged(picked);
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_outlined, size: 18),
            const SizedBox(width: 10),
            Text(
              formatTableDate(date),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const Spacer(),
            Icon(
              Icons.arrow_drop_down,
              color:
                  Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Dropdown Field ────────────────────────────────────────────────────────────

class _DropdownField<T> extends StatelessWidget {
  final List<T> items;
  final T? value;
  final String Function(T) labelFor;
  final String hint;
  final ValueChanged<T?> onChanged;
  final String? Function(T?)? validator;

  const _DropdownField({
    required this.items,
    required this.value,
    required this.labelFor,
    required this.hint,
    required this.onChanged,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      value: value,
      decoration: InputDecoration(
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
      hint: Text(hint),
      items: items
          .map(
            (item) => DropdownMenuItem<T>(
              value: item,
              child: Text(
                labelFor(item),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          )
          .toList(),
      onChanged: onChanged,
      validator: validator,
      isExpanded: true,
    );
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
              color:
                  Theme.of(context).colorScheme.onSurface.withOpacity(0.65),
              fontWeight: FontWeight.w600,
            ),
      );
}
