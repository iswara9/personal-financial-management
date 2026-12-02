import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../core/database/app_database.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../providers/database_provider.dart';
import '../transactions/transaction_providers.dart';
import 'budget_providers.dart';

const _uuid = Uuid();

class BudgetForm extends ConsumerStatefulWidget {
  final String? editId;
  const BudgetForm({super.key, this.editId});

  @override
  ConsumerState<BudgetForm> createState() => _BudgetFormState();
}

class _BudgetFormState extends ConsumerState<BudgetForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();

  String _periodType = 'MONTHLY';
  DateTime _startDate = DateTime.now();
  String? _categoryId;
  String? _subcategoryId;
  bool _isActive = true;
  bool _isLoading = false;

  bool get _isEditing => widget.editId != null;

  @override
  void initState() {
    super.initState();
    if (widget.editId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadExisting());
    }
  }

  Future<void> _loadExisting() async {
    final db = ref.read(databaseProvider);
    final row = await db.budgetDao.getBudgetById(widget.editId!);
    if (row == null || !mounted) return;
    setState(() {
      _nameController.text = row.name;
      _amountController.text = formatNumber(row.targetAmount);
      _notesController.text = row.notes ?? '';
      _periodType = row.periodType;
      _startDate = DateTime.parse(row.startDate);
      _categoryId = row.categoryId;
      _subcategoryId = row.subcategoryId;
      _isActive = row.isActive == 1;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final amountText =
        _amountController.text.replaceAll('.', '').replaceAll(',', '');
    final amount = int.tryParse(amountText) ?? 0;
    final now = DateTime.now().toIso8601String();

    try {
      final db = ref.read(databaseProvider);
      if (_isEditing) {
        await db.budgetDao.updateBudget(
          BudgetsTableCompanion(
            budgetId: Value(widget.editId!),
            name: Value(_nameController.text.trim()),
            categoryId: Value(_categoryId),
            subcategoryId: Value(_subcategoryId),
            targetAmount: Value(amount),
            periodType: Value(_periodType),
            startDate: Value(toIsoDate(_startDate)),
            isActive: Value(_isActive ? 1 : 0),
            notes: Value(
              _notesController.text.trim().isEmpty
                  ? null
                  : _notesController.text.trim(),
            ),
            updatedAt: Value(now),
          ),
        );
      } else {
        await db.budgetDao.insertBudget(
          BudgetsTableCompanion(
            budgetId: Value(_uuid.v4()),
            name: Value(_nameController.text.trim()),
            categoryId: Value(_categoryId),
            subcategoryId: Value(_subcategoryId),
            targetAmount: Value(amount),
            periodType: Value(_periodType),
            startDate: Value(toIsoDate(_startDate)),
            isActive: const Value(1),
            notes: Value(
              _notesController.text.trim().isEmpty
                  ? null
                  : _notesController.text.trim(),
            ),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
      }
      ref.invalidate(allBudgetProgressProvider);
      if (mounted) context.pop();
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) setState(() => _startDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final allCatsAsync = ref.watch(categoriesByTypeProvider('EXPENSE'));

    // Filter to EXPENSE categories for budget tracking
    final categories = allCatsAsync.value ?? [];

    final subsAsync = _categoryId != null
        ? ref.watch(subcategoriesForCategoryProvider(_categoryId!))
        : null;
    final subcategories = subsAsync?.value ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Budget' : 'New Budget'),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              color: theme.colorScheme.error,
              onPressed: _confirmDelete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Name
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Budget Name *',
                hintText: 'e.g. Car Service, Entertainment',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Name is required' : null,
            ),
            const SizedBox(height: 16),

            // Target amount
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(
                labelText: 'Target Amount *',
                prefixText: 'Rp ',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                _ThousandSeparatorFormatter(),
              ],
              validator: (v) {
                final raw =
                    (v ?? '').replaceAll('.', '').replaceAll(',', '');
                final n = int.tryParse(raw);
                if (n == null || n <= 0) return 'Enter a valid amount';
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Period type
            DropdownButtonFormField<String>(
              value: _periodType,
              decoration: const InputDecoration(
                labelText: 'Period Type *',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'MONTHLY', child: Text('Monthly')),
                DropdownMenuItem(
                    value: 'QUARTERLY', child: Text('Quarterly')),
                DropdownMenuItem(value: 'YEARLY', child: Text('Yearly')),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _periodType = v);
              },
            ),
            const SizedBox(height: 16),

            // Start / anchor date
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(4),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Anchor Date *',
                  helperText:
                      'Periods roll forward from this date each cycle',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today_outlined, size: 18),
                ),
                child: Text(formatTableDate(_startDate)),
              ),
            ),
            const SizedBox(height: 16),

            // Optional category
            DropdownButtonFormField<String?>(
              value: _categoryId,
              decoration: const InputDecoration(
                labelText: 'Category (optional)',
                helperText:
                    'Link to auto-track spending from this category',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text('— No category link —'),
                ),
                ...categories.map(
                  (c) => DropdownMenuItem(value: c.categoryId, child: Text(c.name)),
                ),
              ],
              onChanged: (v) =>
                  setState(() {
                    _categoryId = v;
                    _subcategoryId = null;
                  }),
            ),

            // Optional subcategory (shown only when a category is chosen)
            if (_categoryId != null && subcategories.isNotEmpty) ...[
              const SizedBox(height: 16),
              DropdownButtonFormField<String?>(
                value: _subcategoryId,
                decoration: const InputDecoration(
                  labelText: 'Subcategory (optional)',
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem(
                    value: null,
                    child: Text('— All subcategories —'),
                  ),
                  ...subcategories.map(
                    (s) => DropdownMenuItem(
                      value: s.subcategoryId,
                      child: Text(s.name),
                    ),
                  ),
                ],
                onChanged: (v) => setState(() => _subcategoryId = v),
              ),
            ],
            const SizedBox(height: 16),

            // Notes
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),

            // Active toggle (only on edit)
            if (_isEditing)
              SwitchListTile(
                title: const Text('Active'),
                subtitle: const Text('Inactive budgets are hidden from the list'),
                value: _isActive,
                onChanged: (v) => setState(() => _isActive = v),
                contentPadding: EdgeInsets.zero,
              ),
            const SizedBox(height: 24),

            SizedBox(
              height: 48,
              child: FilledButton(
                onPressed: _isLoading ? null : _save,
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_isEditing ? 'Save Changes' : 'Create Budget'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Budget'),
        content: Text('Delete "${_nameController.text}"?\nThis cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final db = ref.read(databaseProvider);
    await db.budgetDao.deleteBudget(widget.editId!);
    ref.invalidate(allBudgetProgressProvider);
    if (mounted) context.pop();
  }
}

// ── Thousand-separator input formatter ───────────────────────────────────────

class _ThousandSeparatorFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return newValue.copyWith(text: '');
    }
    final formatted = _addDots(digits);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  String _addDots(String digits) {
    final buffer = StringBuffer();
    final len = digits.length;
    for (var i = 0; i < len; i++) {
      if (i > 0 && (len - i) % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}
