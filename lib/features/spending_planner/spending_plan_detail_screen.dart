import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../core/database/app_database.dart';
import '../../core/database/views/bucket_list_progress_view.dart';
import '../../core/models/provider_types.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../providers/database_provider.dart';
import 'spending_planner_providers.dart';
import 'spending_plan_shared.dart';

class SpendingPlanDetailScreen extends ConsumerWidget {
  final String listId;

  const SpendingPlanDetailScreen({super.key, required this.listId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listAsync = ref.watch(bucketListDetailProvider(listId));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go('/goals'),
        ),
        title: Text(listAsync.value?.name ?? 'Spending Plan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit plan',
            onPressed: () => context.push('/goals/plan/edit/$listId'),
          ),
        ],
      ),
      body: listAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (list) {
          if (list == null) {
            return const Center(child: Text('This plan no longer exists.'));
          }
          return _Body(list: list);
        },
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  final BucketListProgress list;

  const _Body({required this.list});

  void _refresh(WidgetRef ref) {
    ref.invalidate(bucketListDetailProvider(list.bucketListId));
    ref.invalidate(bucketListItemsProvider(list.bucketListId));
    ref.invalidate(bucketListCategorySpendProvider(list.bucketListId));
    ref.invalidate(bucketListTransactionsProvider(list.bucketListId));
    ref.invalidate(bucketListsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(bucketListItemsProvider(list.bucketListId));
    final spendAsync =
        ref.watch(bucketListCategorySpendProvider(list.bucketListId));
    final txAsync = ref.watch(bucketListTransactionsProvider(list.bucketListId));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        _MoneyHeader(list: list),
        const SizedBox(height: 20),

        _SectionTitle(
          title: 'Items',
          trailing: TextButton.icon(
            onPressed: () => _editItem(context, ref, null),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add item'),
          ),
        ),
        itemsAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => Text('Error: $e'),
          data: (items) {
            if (items.isEmpty) {
              return _InlineEmpty(
                icon: Icons.checklist_outlined,
                message: 'No items yet.\nAdd what you plan to buy for this.',
              );
            }
            return Column(
              children: [
                for (final item in items)
                  _ItemRow(
                    item: item,
                    onToggle: () => _toggleItem(context, ref, item),
                    onEdit: () => _editItem(context, ref, item),
                    onDelete: () => _deleteItem(context, ref, item),
                    onLogExpense: () => _logExpense(context, item),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),

        spendAsync.maybeWhen(
          data: (spend) => spend.isEmpty
              ? const SizedBox.shrink()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _SectionTitle(title: 'Spending by category'),
                    _CategoryBreakdown(
                      spend: spend,
                      total: list.spentAmount,
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
          orElse: () => const SizedBox.shrink(),
        ),

        _SectionTitle(
          title: 'Tagged transactions',
          trailing: TextButton.icon(
            onPressed: () => _tagExisting(context, ref),
            icon: const Icon(Icons.local_offer_outlined, size: 18),
            label: const Text('Tag existing'),
          ),
        ),
        txAsync.when(
          loading: () => const SizedBox(
            height: 60,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => Text('Error: $e'),
          data: (txs) {
            if (txs.isEmpty) {
              return _InlineEmpty(
                icon: Icons.receipt_long_outlined,
                message: 'Nothing spent on this yet.\n'
                    'Tick an item off, or tag an expense you already entered.',
              );
            }
            return Column(
              children: [
                for (final tx in txs)
                  _TransactionRow(
                    tx: tx,
                    onUntag: () async {
                      await ref
                          .read(databaseProvider)
                          .bucketListDao
                          .tagTransaction(tx.transactionId, null);
                      _refresh(ref);
                    },
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  // ── Item actions ──────────────────────────────────────────────────────────

  /// Ticking an unbought item offers to record the expense, because that is
  /// the whole point of the tick — but "just tick it" stays available for
  /// things that cost nothing (a gift, something already owned).
  Future<void> _toggleItem(
    BuildContext context,
    WidgetRef ref,
    BucketListItem item,
  ) async {
    final dao = ref.read(databaseProvider).bucketListDao;

    if (item.purchased) {
      await dao.setItemPurchased(item.bucketListItemId, false);
      _refresh(ref);
      return;
    }

    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Bought "${item.name}"?'),
        content: const Text(
          'Record what it cost so it counts towards this list, or just tick it '
          'off if no money changed hands.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'tick'),
            child: const Text('Just tick it'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, 'expense'),
            child: const Text('Record expense'),
          ),
        ],
      ),
    );

    if (choice == 'tick') {
      await dao.setItemPurchased(item.bucketListItemId, true);
      _refresh(ref);
    } else if (choice == 'expense' && context.mounted) {
      await _logExpense(context, item);
    }
  }

  /// Opens the transaction form, which tags the expense to this list and links
  /// it back to the item on save.
  Future<void> _logExpense(BuildContext context, BucketListItem item) async {
    await context.push(
      '/goals/plan/view/${list.bucketListId}/log/${item.bucketListItemId}',
    );
  }

  Future<void> _editItem(
    BuildContext context,
    WidgetRef ref,
    BucketListItem? item,
  ) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _ItemDialog(listId: list.bucketListId, item: item),
    );
    if (saved == true) _refresh(ref);
  }

  Future<void> _deleteItem(
    BuildContext context,
    WidgetRef ref,
    BucketListItem item,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove item?'),
        content: Text(
          item.transactionId == null
              ? '"${item.name}" will be removed from this list.'
              : '"${item.name}" will be removed from the list. The expense you '
                  'recorded for it stays in your transactions, still tagged to '
                  'this list.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.expense),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref
        .read(databaseProvider)
        .bucketListDao
        .deleteItem(item.bucketListItemId);
    _refresh(ref);
  }

  /// Tags an expense the user already entered, for spending that was never on
  /// the plan.
  Future<void> _tagExisting(BuildContext context, WidgetRef ref) async {
    final db = ref.read(databaseProvider);
    final candidates = await db.customSelect(
      '''
      SELECT t.transaction_id, t.transaction_date, t.amount, t.description,
             c.name AS category_name
      FROM transactions t
      LEFT JOIN categories c ON c.category_id = t.category_id
      WHERE t.type = 'EXPENSE'
        AND t.bucket_list_id IS NULL
      ORDER BY t.transaction_date DESC
      LIMIT 60
      ''',
    ).get();

    if (!context.mounted) return;

    if (candidates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No untagged expenses to choose from.')),
      );
      return;
    }

    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Tag an expense to "${list.name}"',
                      style: Theme.of(ctx).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: candidates.length,
                itemBuilder: (_, i) {
                  final r = candidates[i];
                  final desc = r.read<String?>('description');
                  final cat = r.read<String?>('category_name');
                  return ListTile(
                    dense: true,
                    title: Text(
                      desc == null || desc.isEmpty
                          ? (cat ?? 'Expense')
                          : desc,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '${formatTableDate(fromIsoDate(r.read<String>('transaction_date')))}'
                      '${cat == null ? '' : ' · $cat'}',
                    ),
                    trailing: Text(
                      formatRupiah(r.read<int>('amount')),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    onTap: () =>
                        Navigator.pop(ctx, r.read<String>('transaction_id')),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );

    if (picked == null) return;
    await db.bucketListDao.tagTransaction(picked, list.bucketListId);
    _refresh(ref);
  }
}

// ── Money header ────────────────────────────────────────────────────────────

class _MoneyHeader extends StatelessWidget {
  final BucketListProgress list;

  const _MoneyHeader({required this.list});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final over = list.isOverBudget;
    final barColor = over ? AppColors.expense : cs.primary;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: cs.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    bucketIconFor(list.bucketType, list.name),
                    color: cs.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        list.name,
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        [
                          if (list.bucketType != null) list.bucketType!,
                          if (list.targetDate != null)
                            formatTableDate(fromIsoDate(list.targetDate!)),
                          '${list.purchasedCount} of ${list.itemCount} bought',
                        ].join(' · '),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: cs.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
                PlanStatusChip(status: list.status),
              ],
            ),
            const SizedBox(height: 16),
            _FigureGrid(
              figures: [
                // "Budget" only when a lump sum was actually set. Without one
                // the itemised total IS the plan, and showing the same number
                // twice under two labels would read as a reconciliation
                // problem rather than as the same figure.
                if (list.hasBudget)
                  _Figure(label: 'Budget', value: list.budgetAmount!),
                _Figure(
                  label: list.hasBudget ? 'Itemised' : 'Planned',
                  value: list.plannedAmount,
                ),
                _Figure(
                  label: 'Spent',
                  value: list.spentAmount,
                  accent: cs.primary,
                ),
                _Figure(
                  label: over ? 'Over by' : 'Left',
                  value: list.remainingAmount.abs(),
                  accent: over ? AppColors.expense : AppColors.income,
                ),
              ],
            ),
            if (list.hasBudget && list.unallocatedAmount != 0) ...[
              const SizedBox(height: 10),
              _AllocationNote(list: list),
            ],
            if (list.effectiveBudget > 0) ...[
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (list.spentPct / 100).clamp(0.0, 1.0),
                  minHeight: 6,
                  backgroundColor: cs.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation(barColor),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${list.spentPct.toStringAsFixed(0)}% of '
                '${list.hasBudget ? 'budget' : 'plan'} spent',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: over
                      ? AppColors.expense
                      : cs.onSurface.withValues(alpha: 0.55),
                  fontWeight: over ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
            if (list.notes != null && list.notes!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                list.notes!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: cs.onSurface.withValues(alpha: 0.7),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Lays the money figures out in one row, or two rows of two when the width
/// would squeeze them.
///
/// A rupiah figure needs roughly 110px before the thousands separators start
/// getting ellipsed, and the fourth figure only appears once a lump sum is
/// set — so the same card is three-up on a phone and four-up on a desktop.
class _FigureGrid extends StatelessWidget {
  final List<Widget> figures;

  const _FigureGrid({required this.figures});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth >= figures.length * 110) {
          return Row(children: figures);
        }
        final half = (figures.length / 2).ceil();
        return Column(
          children: [
            Row(children: figures.sublist(0, half)),
            const SizedBox(height: 12),
            Row(
              children: [
                ...figures.sublist(half),
                // Keeps the second row's columns aligned with the first when
                // an odd count leaves a gap.
                for (var i = figures.length - half; i < half; i++)
                  const Expanded(child: SizedBox.shrink()),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// The gap between the lump sum and what the items account for.
///
/// Two different messages, because the two directions mean opposite things:
/// money left to allocate is slack the user can still spend deliberately,
/// while items estimating past the budget is an overrun that has not happened
/// yet — the one moment it can still be planned away.
class _AllocationNote extends StatelessWidget {
  final BucketListProgress list;

  const _AllocationNote({required this.list});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final over = list.isOverAllocated;
    final color = over ? AppColors.expense : theme.colorScheme.primary;
    final amount = formatRupiah(list.unallocatedAmount.abs());

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            over ? Icons.warning_amber_rounded : Icons.savings_outlined,
            size: 16,
            color: color,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              over
                  ? 'Items add up to $amount more than the budget.'
                  : '$amount of the budget is not itemised yet.',
              style: theme.textTheme.labelSmall?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  final String label;
  final int value;
  final Color? accent;

  const _Figure({required this.label, required this.value, this.accent});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: cs.onSurface.withValues(alpha: 0.55),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            formatRupiah(value),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Item row ────────────────────────────────────────────────────────────────

class _ItemRow extends StatelessWidget {
  final BucketListItem item;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onLogExpense;

  const _ItemRow({
    required this.item,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    required this.onLogExpense,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final variance = item.variance;

    final subtitleParts = <String>[
      if (item.estimatedCost > 0) 'est. ${formatRupiah(item.estimatedCost)}',
      if (item.actualAmount != null)
        'paid ${formatRupiah(item.actualAmount!)}',
    ];

    return Card(
      elevation: 0,
      color: cs.surfaceContainerHighest.withValues(alpha: 0.4),
      margin: const EdgeInsets.only(bottom: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        contentPadding: const EdgeInsets.only(left: 4, right: 4),
        leading: Checkbox(
          value: item.purchased,
          onChanged: (_) => onToggle(),
        ),
        title: Text(
          item.name,
          style: theme.textTheme.bodyMedium?.copyWith(
            decoration: item.purchased ? TextDecoration.lineThrough : null,
            color: item.purchased
                ? cs.onSurface.withValues(alpha: 0.5)
                : null,
          ),
        ),
        subtitle: subtitleParts.isEmpty && item.notes == null
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (subtitleParts.isNotEmpty)
                    Row(
                      children: [
                        Text(
                          subtitleParts.join(' → '),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: cs.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                        if (variance != null && variance != 0) ...[
                          const SizedBox(width: 6),
                          Text(
                            variance > 0
                                ? '+${formatNumber(variance)}'
                                : formatNumber(variance),
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: variance > 0
                                  ? AppColors.expense
                                  : AppColors.income,
                            ),
                          ),
                        ],
                      ],
                    ),
                  if (item.notes != null && item.notes!.isNotEmpty)
                    Text(
                      item.notes!,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: cs.onSurface.withValues(alpha: 0.5),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
        trailing: PopupMenuButton<String>(
          icon: Icon(
            Icons.more_vert,
            size: 18,
            color: cs.onSurface.withValues(alpha: 0.5),
          ),
          onSelected: (a) {
            switch (a) {
              case 'edit':
                onEdit();
              case 'expense':
                onLogExpense();
              case 'delete':
                onDelete();
            }
          },
          itemBuilder: (_) => [
            const PopupMenuItem(
              value: 'edit',
              child: ListTile(
                leading: Icon(Icons.edit_outlined),
                title: Text('Edit'),
                dense: true,
                visualDensity: VisualDensity.compact,
              ),
            ),
            PopupMenuItem(
              value: 'expense',
              child: ListTile(
                leading: const Icon(Icons.receipt_long_outlined),
                title: Text(
                  item.transactionId == null
                      ? 'Record expense'
                      : 'Record another expense',
                ),
                dense: true,
                visualDensity: VisualDensity.compact,
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: ListTile(
                leading: Icon(Icons.delete_outline, color: AppColors.expense),
                title: Text(
                  'Remove',
                  style: TextStyle(color: AppColors.expense),
                ),
                dense: true,
                visualDensity: VisualDensity.compact,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Add / edit item dialog ──────────────────────────────────────────────────

class _ItemDialog extends ConsumerStatefulWidget {
  final String listId;
  final BucketListItem? item;

  const _ItemDialog({required this.listId, this.item});

  @override
  ConsumerState<_ItemDialog> createState() => _ItemDialogState();
}

class _ItemDialogState extends ConsumerState<_ItemDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _costCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  bool _saving = false;

  bool get _isEditing => widget.item != null;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    if (item != null) {
      _nameCtrl.text = item.name;
      _costCtrl.text = item.estimatedCost == 0
          ? ''
          : formatNumber(item.estimatedCost);
      _notesCtrl.text = item.notes ?? '';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _costCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final dao = ref.read(databaseProvider).bucketListDao;
      final now = DateTime.now().toIso8601String();
      final name = _nameCtrl.text.trim();
      final cost = parseRupiah(_costCtrl.text) ?? 0;
      final notes = _notesCtrl.text.trim();

      if (_isEditing) {
        await dao.updateItem(
          widget.item!.bucketListItemId,
          BucketListItemsTableCompanion(
            name: Value(name),
            estimatedCost: Value(cost),
            notes: Value(notes.isEmpty ? null : notes),
            updatedAt: Value(now),
          ),
        );
      } else {
        await dao.insertItem(
          BucketListItemsTableCompanion.insert(
            bucketListItemId: const Uuid().v4(),
            bucketListId: widget.listId,
            name: name,
            estimatedCost: Value(cost),
            notes: Value(notes.isEmpty ? null : notes),
            sortOrder: Value(await dao.nextSortOrder(widget.listId)),
            createdAt: now,
            updatedAt: now,
          ),
        );
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'Edit Item' : 'Add Item'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameCtrl,
              autofocus: !_isEditing,
              decoration: const InputDecoration(
                labelText: 'What do you need? *',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Name is required'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _costCtrl,
              decoration: const InputDecoration(
                labelText: 'Estimated cost',
                prefixText: 'Rp ',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [ThousandsSeparatorInputFormatter()],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesCtrl,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_isEditing ? 'Save' : 'Add'),
        ),
      ],
    );
  }
}

// ── Category breakdown ──────────────────────────────────────────────────────

class _CategoryBreakdown extends StatelessWidget {
  final List<BucketListCategorySpend> spend;
  final int total;

  const _CategoryBreakdown({required this.spend, required this.total});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Column(
      children: [
        for (var i = 0; i < spend.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: AppColors
                        .chartPalette[i % AppColors.chartPalette.length],
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    spend[i].categoryName,
                    style: theme.textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  formatRupiah(spend[i].total),
                  style: theme.textTheme.bodySmall
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                if (total > 0) ...[
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 38,
                    child: Text(
                      '${(100 * spend[i].total / total).toStringAsFixed(0)}%',
                      textAlign: TextAlign.right,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: cs.onSurface.withValues(alpha: 0.55),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

// ── Transaction row ─────────────────────────────────────────────────────────

class _TransactionRow extends StatelessWidget {
  final TransactionItem tx;
  final VoidCallback onUntag;

  const _TransactionRow({required this.tx, required this.onUntag});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isRefund = tx.type == 'INCOME';
    final desc = tx.description;

    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(
        desc == null || desc.isEmpty ? tx.type : desc,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodySmall,
      ),
      subtitle: Text(
        formatTableDate(fromIsoDate(tx.transactionDate)),
        style: theme.textTheme.labelSmall?.copyWith(
          color: cs.onSurface.withValues(alpha: 0.5),
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${isRefund ? '−' : ''}${formatRupiah(tx.amount)}',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: isRefund ? AppColors.income : null,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.link_off, size: 16),
            tooltip: 'Remove from this list',
            onPressed: onUntag,
          ),
        ],
      ),
    );
  }
}

// ── Small shared bits ───────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const _SectionTitle({required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class _InlineEmpty extends StatelessWidget {
  final IconData icon;
  final String message;

  const _InlineEmpty({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Icon(
            icon,
            size: 36,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.22),
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
            ),
          ),
        ],
      ),
    );
  }
}
