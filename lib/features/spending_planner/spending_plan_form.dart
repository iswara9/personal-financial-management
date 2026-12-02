import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../core/database/app_database.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../providers/database_provider.dart';
import '../goals/goal_providers.dart';
import 'spending_planner_providers.dart';

/// Starter types offered when the user has not created any of their own yet.
const kBucketTypeSuggestions = [
  'Holiday',
  'Wedding',
  'Home',
  'Gadget',
  'Education',
  'Vehicle',
];

class SpendingPlanForm extends ConsumerStatefulWidget {
  final String? editId;

  const SpendingPlanForm({super.key, this.editId});

  @override
  ConsumerState<SpendingPlanForm> createState() => _SpendingPlanFormState();
}

class _SpendingPlanFormState extends ConsumerState<SpendingPlanForm> {
  final _formKey = GlobalKey<FormState>();
  final _uuid = const Uuid();

  final _nameCtrl = TextEditingController();
  final _typeCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _budgetCtrl = TextEditingController();

  DateTime? _targetDate;
  String? _goalId;
  String _status = 'ACTIVE';
  bool _loading = false;
  bool _saving = false;

  bool get _isEditing => widget.editId != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) _load();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _typeCtrl.dispose();
    _notesCtrl.dispose();
    _budgetCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final list =
        await ref.read(databaseProvider).bucketListDao.getProgress(widget.editId!);
    if (list == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    _nameCtrl.text = list.name;
    _typeCtrl.text = list.bucketType ?? '';
    _notesCtrl.text = list.notes ?? '';
    _budgetCtrl.text = list.hasBudget ? formatNumber(list.budgetAmount!) : '';
    _targetDate =
        list.targetDate != null ? fromIsoDate(list.targetDate!) : null;
    _goalId = list.goalId;
    _status = list.status;
    if (mounted) setState(() => _loading = false);
  }

  /// Leaves the form. Navigating here with `go` leaves no back stack, so fall
  /// back to the lists tab rather than popping nothing.
  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/goals');
    }
  }

  Future<void> _pickTargetDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _targetDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      final db = ref.read(databaseProvider);
      final now = DateTime.now().toIso8601String();
      final type = _typeCtrl.text.trim();
      final notes = _notesCtrl.text.trim();
      final name = _nameCtrl.text.trim();
      final target = _targetDate == null ? null : toIsoDate(_targetDate!);
      // Blank means "no ceiling", which is a different thing from zero: the
      // plan then falls back to the sum of its items.
      final budgetText = _budgetCtrl.text.replaceAll('.', '').trim();
      final budget = budgetText.isEmpty ? null : int.tryParse(budgetText);

      if (_isEditing) {
        await db.bucketListDao.updateList(
          widget.editId!,
          BucketListsTableCompanion(
            name: Value(name),
            bucketType: Value(type.isEmpty ? null : type),
            targetDate: Value(target),
            budgetAmount: Value(budget),
            goalId: Value(_goalId),
            status: Value(_status),
            notes: Value(notes.isEmpty ? null : notes),
            updatedAt: Value(now),
          ),
        );
      } else {
        await db.bucketListDao.insertList(
          BucketListsTableCompanion.insert(
            bucketListId: _uuid.v4(),
            name: name,
            bucketType: Value(type.isEmpty ? null : type),
            targetDate: Value(target),
            budgetAmount: Value(budget),
            goalId: Value(_goalId),
            status: Value(_status),
            notes: Value(notes.isEmpty ? null : notes),
            createdAt: now,
            updatedAt: now,
          ),
        );
      }

      ref.invalidate(bucketListsProvider);
      ref.invalidate(bucketListTypesProvider);
      if (_isEditing) ref.invalidate(bucketListDetailProvider(widget.editId!));
      if (mounted) _close();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final typesAsync = ref.watch(bucketListTypesProvider);
    // Default is in-progress only — offering a completed goal as the funder
    // of a new plan would almost always be a mistake.
    final goalsAsync = ref.watch(allGoalProgressProvider());

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Spending Plan' : 'New Spending Plan'),
        backgroundColor: theme.colorScheme.surface,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
          onPressed: _saving ? null : _close,
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Plan name *',
                      hintText: 'e.g. Bali Trip — June 2027',
                      border: OutlineInputBorder(),
                    ),
                    textCapitalization: TextCapitalization.sentences,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Name is required'
                        : null,
                  ),
                  const SizedBox(height: 16),

                  // The lump sum. First field after the name because it is
                  // the number the whole plan is judged against — the items
                  // underneath divide it up rather than define it.
                  TextFormField(
                    controller: _budgetCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Total budget (optional)',
                      hintText: '0',
                      prefixText: 'Rp ',
                      helperText:
                          'The lump sum set aside for this purpose. Leave '
                          'blank to let the items add up to the plan instead.',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [ThousandsSeparatorInputFormatter()],
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _typeCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Type (optional)',
                      helperText: 'Groups similar plans and picks the icon',
                      border: OutlineInputBorder(),
                    ),
                    textCapitalization: TextCapitalization.sentences,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final t in {
                        ...typesAsync.value ?? const <String>[],
                        ...kBucketTypeSuggestions,
                      })
                        ActionChip(
                          label: Text(t, style: const TextStyle(fontSize: 12)),
                          onPressed: () =>
                              setState(() => _typeCtrl.text = t),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  InkWell(
                    onTap: _pickTargetDate,
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Target date (optional)',
                        helperText: 'When the trip or project happens',
                        border: const OutlineInputBorder(),
                        suffixIcon: _targetDate == null
                            ? const Icon(Icons.calendar_today, size: 18)
                            : IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () =>
                                    setState(() => _targetDate = null),
                              ),
                      ),
                      child: Text(
                        _targetDate == null
                            ? 'Not set'
                            : formatTableDate(_targetDate!),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  goalsAsync.when(
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                    data: (goals) {
                      if (goals.isEmpty) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: DropdownButtonFormField<String?>(
                          initialValue: goals.any((g) => g.goalId == _goalId)
                              ? _goalId
                              : null,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Funded by goal (optional)',
                            helperText:
                                'Links the plan to the savings paying for it',
                            border: OutlineInputBorder(),
                          ),
                          items: [
                            const DropdownMenuItem<String?>(
                              value: null,
                              child: Text('None'),
                            ),
                            ...goals.map(
                              (g) => DropdownMenuItem<String?>(
                                value: g.goalId,
                                child: Text(
                                  g.goalName,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                          onChanged: (v) => setState(() => _goalId = v),
                        ),
                      );
                    },
                  ),

                  if (_isEditing) ...[
                    DropdownButtonFormField<String>(
                      initialValue: _status,
                      decoration: const InputDecoration(
                        labelText: 'Status',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'ACTIVE', child: Text('Active')),
                        DropdownMenuItem(
                            value: 'COMPLETED', child: Text('Completed')),
                        DropdownMenuItem(
                            value: 'CANCELLED', child: Text('Cancelled')),
                      ],
                      onChanged: (v) =>
                          setState(() => _status = v ?? 'ACTIVE'),
                    ),
                    const SizedBox(height: 16),
                  ],

                  TextFormField(
                    controller: _notesCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Notes (optional)',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _saving ? null : _close,
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: FilledButton(
                          onPressed: _saving ? null : _save,
                          child: _saving
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2),
                                )
                              : Text(
                                  _isEditing ? 'Save Changes' : 'Create List',
                                ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}
