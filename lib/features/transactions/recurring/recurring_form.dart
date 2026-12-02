import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/app_database.dart';
import '../../../core/models/provider_types.dart';
import '../../../core/utils/currency_formatter.dart';
// ThousandsSeparatorInputFormatter is exported from currency_formatter.dart
import '../../../core/utils/date_formatter.dart';
import '../../../providers/database_provider.dart';
import '../transaction_providers.dart';

class RecurringForm extends ConsumerStatefulWidget {
  final String? editId;

  const RecurringForm({super.key, this.editId});

  @override
  ConsumerState<RecurringForm> createState() => _RecurringFormState();
}

class _RecurringFormState extends ConsumerState<RecurringForm> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();

  String _type = 'EXPENSE';
  String? _categoryId;
  String? _subcategoryId;
  String? _investmentId;
  String? _goalId;
  String _frequency = 'MONTHLY';
  DateTime _startDate = DateTime.now();
  DateTime? _endDate;
  bool _isActive = true;
  bool _isLoading = false;

  bool get _isEditing => widget.editId != null;
  bool get _isInvestmentContribution => _type == 'INVESTMENT_CONTRIBUTION';

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
        title: Text(_isEditing ? 'Edit Recurring Rule' : 'New Recurring Rule'),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _save,
            child: Text(_isEditing ? 'Update' : 'Save'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Type selector
            _SectionLabel(label: 'Type'),
            const SizedBox(height: 6),
            _buildTypeSelector(),
            const SizedBox(height: 20),

            // Description
            _SectionLabel(label: 'Description'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _descriptionController,
              decoration: _inputDecoration(
                hint: 'e.g. Monthly Salary, Netflix',
                icon: Icons.edit_note_outlined,
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 20),

            // Category + Subcategory (Income / Expense)
            if (!_isInvestmentContribution) ...[
              _SectionLabel(label: 'Category'),
              const SizedBox(height: 6),
              _buildCategoryDropdown(),
              const SizedBox(height: 16),
              if (_categoryId != null) ...[
                _SectionLabel(label: 'Sub-category (Optional)'),
                const SizedBox(height: 6),
                _buildSubcategoryDropdown(),
                const SizedBox(height: 16),
              ],
            ],

            // Investment instrument + goal (Investment Contribution)
            if (_isInvestmentContribution) ...[
              _SectionLabel(label: 'Investment Instrument'),
              const SizedBox(height: 6),
              _buildInvestmentDropdown(),
              const SizedBox(height: 16),
              _SectionLabel(label: 'Goal (Optional)'),
              const SizedBox(height: 6),
              _buildGoalDropdown(),
              const SizedBox(height: 16),
            ],

            // Amount
            _SectionLabel(label: 'Amount'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              inputFormatters: [ThousandsSeparatorInputFormatter()],
              decoration: _inputDecoration(hint: '0', prefix: 'Rp'),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Required';
                final n = int.tryParse(v.replaceAll('.', ''));
                if (n == null || n <= 0) return 'Must be greater than 0';
                return null;
              },
            ),
            const SizedBox(height: 20),

            // Frequency
            _SectionLabel(label: 'Frequency'),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: _frequency,
              decoration: _inputDecoration(icon: Icons.repeat_outlined),
              items: const [
                DropdownMenuItem(value: 'DAILY', child: Text('Daily')),
                DropdownMenuItem(
                  value: 'WEEKDAYS',
                  child: Text('Weekdays (Mon–Fri)'),
                ),
                DropdownMenuItem(value: 'WEEKLY', child: Text('Weekly')),
                DropdownMenuItem(value: 'MONTHLY', child: Text('Monthly')),
                DropdownMenuItem(value: 'YEARLY', child: Text('Yearly')),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _frequency = v);
              },
            ),
            const SizedBox(height: 20),

            // Start Date
            _SectionLabel(label: 'Start Date'),
            const SizedBox(height: 6),
            _DateField(
              date: _startDate,
              onChanged: (d) => setState(() => _startDate = d),
            ),
            const SizedBox(height: 16),

            // End Date (optional)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const _SectionLabel(label: 'End Date (Optional)'),
                if (_endDate != null)
                  TextButton(
                    onPressed: () => setState(() => _endDate = null),
                    child: const Text('Clear'),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            _DateField(
              date: _endDate,
              hint: 'No end date',
              onChanged: (d) => setState(() => _endDate = d),
            ),
            const SizedBox(height: 20),

            // Active toggle
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              child: SwitchListTile.adaptive(
                title: const Text('Active'),
                subtitle: const Text('Generates transactions on schedule'),
                value: _isActive,
                onChanged: (v) => setState(() => _isActive = v),
              ),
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
                _isEditing ? 'Update Rule' : 'Save Rule',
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
      ),
    );
  }

  Widget _buildTypeSelector() {
    return SegmentedButton<String>(
      segments: const [
        ButtonSegment(value: 'INCOME', label: Text('Income')),
        ButtonSegment(value: 'EXPENSE', label: Text('Expense')),
        ButtonSegment(
            value: 'INVESTMENT_CONTRIBUTION', label: Text('Investment')),
      ],
      selected: {_type},
      onSelectionChanged: (s) => setState(() {
        _type = s.first;
        _categoryId = null;
        _subcategoryId = null;
        _investmentId = null;
        _goalId = null;
      }),
    );
  }

  Widget _buildCategoryDropdown() {
    final catsAsync = ref.watch(categoriesByTypeProvider(_type));
    return catsAsync.when(
      loading: () => const LinearProgressIndicator(),
      error: (e, _) => Text('Error: $e'),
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
    );
  }

  Widget _buildSubcategoryDropdown() {
    final subsAsync =
        ref.watch(subcategoriesForCategoryProvider(_categoryId!));
    return subsAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (e, _) => const SizedBox.shrink(),
      data: (subs) {
        if (subs.isEmpty) return const SizedBox.shrink();
        return _DropdownField<SubcategoryItem>(
          items: subs,
          value: subs
              .where((s) => s.subcategoryId == _subcategoryId)
              .firstOrNull,
          labelFor: (s) => s.name,
          hint: 'Select sub-category (optional)',
          onChanged: (s) => setState(() => _subcategoryId = s?.subcategoryId),
        );
      },
    );
  }

  Widget _buildInvestmentDropdown() {
    final db = ref.watch(databaseProvider);
    return FutureBuilder<List<InvestmentsTableData>>(
      future: db.investmentDao.getAllInvestments(),
      builder: (context, snap) {
        if (!snap.hasData) return const LinearProgressIndicator();
        final investments = snap.data!;
        return _DropdownField<InvestmentsTableData>(
          items: investments,
          value: investments
              .where((i) => i.investmentId == _investmentId)
              .firstOrNull,
          labelFor: (i) => '${i.investmentName} (${i.investmentType})',
          hint: 'Select instrument',
          onChanged: (i) => setState(() => _investmentId = i?.investmentId),
          validator: (v) =>
              v == null ? 'Please select an investment instrument' : null,
        );
      },
    );
  }

  Widget _buildGoalDropdown() {
    final db = ref.watch(databaseProvider);
    return FutureBuilder<List<GoalsTableData>>(
      future: db.goalDao.getInProgressGoals(),
      builder: (context, snap) {
        if (!snap.hasData) return const SizedBox.shrink();
        final goals = snap.data!;
        if (goals.isEmpty) return const SizedBox.shrink();
        return _DropdownField<GoalsTableData>(
          items: goals,
          value: goals.where((g) => g.goalId == _goalId).firstOrNull,
          labelFor: (g) => g.goalName,
          hint: 'No goal (optional)',
          onChanged: (g) => setState(() => _goalId = g?.goalId),
        );
      },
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
    if (!_isInvestmentContribution && _categoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category')),
      );
      return;
    }
    if (_isInvestmentContribution && _investmentId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an investment instrument')),
      );
      return;
    }
    setState(() => _isLoading = true);
    // Domain layer insertion would go here
    setState(() => _isLoading = false);
    if (mounted) context.pop();
  }
}

// ── Date Field ────────────────────────────────────────────────────────────────

class _DateField extends StatelessWidget {
  final DateTime? date;
  final String? hint;
  final ValueChanged<DateTime> onChanged;

  const _DateField({this.date, this.hint, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date ?? DateTime.now(),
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
              date != null ? formatTableDate(date!) : (hint ?? 'Select date'),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: date == null
                        ? Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.4)
                        : null,
                  ),
            ),
            const Spacer(),
            Icon(
              Icons.arrow_drop_down,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withOpacity(0.5),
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
              child: Text(labelFor(item), overflow: TextOverflow.ellipsis),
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
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withOpacity(0.65),
              fontWeight: FontWeight.w600,
            ),
      );
}
