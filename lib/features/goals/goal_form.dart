import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../domain/services/goal_auto_complete_service.dart';
import '../../providers/database_provider.dart';
import 'goal_providers.dart';

const _uuid = Uuid();

class GoalForm extends ConsumerStatefulWidget {
  final String? editId;

  const GoalForm({super.key, this.editId});

  @override
  ConsumerState<GoalForm> createState() => _GoalFormState();
}

const _goalCategories = [
  'Emergency Fund',
  'Travel',
  'Housing / Property',
  'Vehicle',
  'Education',
  'Health',
  'Retirement',
  'Business',
  'Wedding',
  'Other',
];

class _GoalFormState extends ConsumerState<GoalForm> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  String? _selectedCategory;
  final _amountCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  DateTime _startDate = DateTime.now();
  DateTime? _targetDate;
  bool _saving = false;

  // Set when editing an existing goal
  String? _existingStatus;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    if (widget.editId != null) {
      _loadExisting();
    }
  }

  Future<void> _loadExisting() async {
    final db = ref.read(databaseProvider);
    final goal = await db.goalDao.getGoalById(widget.editId!);
    if (goal == null || !mounted) return;

    setState(() {
      _nameCtrl.text = goal.goalName;
      final cat = goal.goalCategory;
      _selectedCategory = (cat != null && _goalCategories.contains(cat)) ? cat : null;
      _amountCtrl.text = formatNumber(goal.targetAmount);
      _notesCtrl.text = goal.notes ?? '';
      _startDate = DateTime.parse(goal.startDate);
      _targetDate =
          goal.targetDate != null ? DateTime.parse(goal.targetDate!) : null;
      _existingStatus = goal.status;
      _loaded = true;
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _amountCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  bool get _isEditing => widget.editId != null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isEditing && !_loaded) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Goal')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Goal' : 'New Goal'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ── Goal Name ────────────────────────────────────────────────────
            Text('Goal Name *', style: theme.textTheme.labelMedium),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'e.g. Emergency Fund, House Down Payment',
              ),
              textCapitalization: TextCapitalization.words,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Name is required' : null,
            ),
            const SizedBox(height: 16),

            // ── Category ─────────────────────────────────────────────────────
            Text('Category (optional)', style: theme.textTheme.labelMedium),
            const SizedBox(height: 8),
            DropdownButtonFormField<String?>(
              value: _selectedCategory,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text('— No category —'),
                ),
                ..._goalCategories.map(
                  (c) => DropdownMenuItem(value: c, child: Text(c)),
                ),
              ],
              onChanged: (v) => setState(() => _selectedCategory = v),
            ),
            const SizedBox(height: 16),

            // ── Target Amount ────────────────────────────────────────────────
            Text('Target Amount (Rp) *', style: theme.textTheme.labelMedium),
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
                if (n == null || n <= 0) {
                  return 'Enter a valid amount greater than 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // ── Start Date ───────────────────────────────────────────────────
            Text('Start Date *', style: theme.textTheme.labelMedium),
            const SizedBox(height: 8),
            InkWell(
              onTap: _pickStartDate,
              borderRadius: BorderRadius.circular(8),
              child: InputDecorator(
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today_outlined),
                ),
                child: Text(formatTableDate(_startDate)),
              ),
            ),
            const SizedBox(height: 16),

            // ── Target Date ──────────────────────────────────────────────────
            Text('Target Date (optional)', style: theme.textTheme.labelMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _pickTargetDate,
                    borderRadius: BorderRadius.circular(8),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.event_outlined),
                      ),
                      child: Text(
                        _targetDate != null
                            ? formatTableDate(_targetDate!)
                            : 'No target date',
                        style: _targetDate == null
                            ? TextStyle(
                                color: theme.colorScheme.onSurface
                                    .withOpacity(0.45))
                            : null,
                      ),
                    ),
                  ),
                ),
                if (_targetDate != null) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: 'Clear target date',
                    onPressed: () => setState(() => _targetDate = null),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),

            // ── Notes ────────────────────────────────────────────────────────
            Text('Notes (optional)', style: theme.textTheme.labelMedium),
            const SizedBox(height: 8),
            TextFormField(
              controller: _notesCtrl,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Add notes...',
              ),
              maxLines: 3,
            ),

            // ── Status section (edit mode only) ──────────────────────────────
            if (_isEditing && _existingStatus != null) ...[
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 8),
              Text('Goal Status', style: theme.textTheme.titleSmall),
              const SizedBox(height: 10),
              Row(
                children: [
                  _StatusChip(status: _existingStatus!),
                  const Spacer(),
                  if (_existingStatus == 'COMPLETED')
                    OutlinedButton.icon(
                      icon: const Icon(Icons.refresh, size: 16),
                      label: const Text('Reopen'),
                      onPressed: _saving ? null : _handleReopen,
                    ),
                  if (_existingStatus == 'IN_PROGRESS' ||
                      _existingStatus == 'COMPLETED') ...[
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      icon: Icon(Icons.cancel_outlined,
                          size: 16, color: AppColors.expense),
                      label: Text('Cancel Goal',
                          style: TextStyle(color: AppColors.expense)),
                      style: OutlinedButton.styleFrom(
                          side: BorderSide(color: AppColors.expense)),
                      onPressed: _saving ? null : _handleCancel,
                    ),
                  ],
                ],
              ),
            ],

            const SizedBox(height: 28),

            // ── Save Button ──────────────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : Text(_isEditing ? 'Update Goal' : 'Save Goal'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _startDate = picked);
  }

  Future<void> _pickTargetDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate ?? _startDate.add(const Duration(days: 30)),
      firstDate: _startDate.add(const Duration(days: 1)),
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
      final amount = int.parse(_amountCtrl.text.replaceAll('.', ''));
      final startIso = toIsoDate(_startDate);
      final targetIso =
          _targetDate != null ? toIsoDate(_targetDate!) : null;
      final category = _selectedCategory;
      final notes =
          _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim();

      if (_isEditing) {
        // Update existing goal
        await db.customStatement(
          '''UPDATE goals SET
               goal_name = ?,
               goal_category = ?,
               target_amount = ?,
               start_date = ?,
               target_date = ?,
               notes = ?,
               updated_at = ?
             WHERE goal_id = ?''',
          [
            _nameCtrl.text.trim(),
            category,
            amount,
            startIso,
            targetIso,
            notes,
            now,
            widget.editId,
          ],
        );

        // Handle target change auto-complete evaluation
        final service = GoalAutoCompleteService(db);
        await service.handleTargetChange(widget.editId!);
      } else {
        // Insert new goal
        await db.customStatement(
          '''INSERT INTO goals
             (goal_id, goal_name, goal_category, target_amount,
              start_date, target_date, status, auto_complete_suspended,
              notes, created_at, updated_at)
             VALUES (?, ?, ?, ?, ?, ?, 'IN_PROGRESS', 0, ?, ?, ?)''',
          [
            _uuid.v4(),
            _nameCtrl.text.trim(),
            category,
            amount,
            startIso,
            targetIso,
            notes,
            now,
            now,
          ],
        );
      }

      ref.invalidate(allGoalProgressProvider);
      ref.invalidate(goalSummaryProvider);

      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _handleReopen() async {
    setState(() => _saving = true);
    try {
      final db = ref.read(databaseProvider);
      final service = GoalAutoCompleteService(db);
      await service.handleReopen(widget.editId!);
      setState(() => _existingStatus = 'IN_PROGRESS');
      ref.invalidate(allGoalProgressProvider);
      ref.invalidate(goalSummaryProvider);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _handleCancel() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Goal?'),
        content:
            const Text('This will mark the goal as cancelled.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Keep')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
                backgroundColor: AppColors.expense),
            child: const Text('Cancel Goal'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _saving = true);
    try {
      final db = ref.read(databaseProvider);
      final now = DateTime.now().toIso8601String();
      await db.customStatement(
        "UPDATE goals SET status = 'CANCELLED', updated_at = ? WHERE goal_id = ?",
        [now, widget.editId],
      );
      setState(() => _existingStatus = 'CANCELLED');
      ref.invalidate(allGoalProgressProvider);
      ref.invalidate(goalSummaryProvider);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

// ── Status Chip ───────────────────────────────────────────────────────────────

class _StatusChip extends StatelessWidget {
  final String status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    final String label;

    switch (status) {
      case 'IN_PROGRESS':
        bg = AppColors.investment.withOpacity(0.12);
        fg = AppColors.investment;
        label = 'In Progress';
      case 'COMPLETED':
        bg = AppColors.income.withOpacity(0.12);
        fg = AppColors.income;
        label = 'Completed';
      default:
        bg = Colors.grey.withOpacity(0.12);
        fg = Colors.grey.shade600;
        label = 'Cancelled';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
            fontSize: 12, fontWeight: FontWeight.w600, color: fg),
      ),
    );
  }
}
