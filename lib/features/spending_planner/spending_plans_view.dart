import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/views/bucket_list_progress_view.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../providers/database_provider.dart';
import 'spending_planner_providers.dart';
import 'spending_plan_shared.dart';

/// The Spending Plans tab body, rendered inside the Goals screen.
/// Headerless on purpose — the Goals screen owns the page header and the tab
/// switch, so this contributes only the list itself.
class SpendingPlansView extends ConsumerStatefulWidget {
  const SpendingPlansView({super.key});

  @override
  ConsumerState<SpendingPlansView> createState() => _SpendingPlansViewState();
}

class _SpendingPlansViewState extends ConsumerState<SpendingPlansView> {
  bool _showArchived = false;

  @override
  Widget build(BuildContext context) {
    final listsAsync = ref.watch(bucketListsProvider());

    return listsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (all) {
        if (all.isEmpty) return const _EmptyState();

        final lists =
            _showArchived ? all : all.where((l) => l.status == 'ACTIVE').toList();
        final archivedCount = all.length - all.where((l) => l.status == 'ACTIVE').length;

        return Column(
          children: [
            _SummaryRow(lists: all.where((l) => l.status == 'ACTIVE').toList()),
            if (archivedCount > 0)
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 16, 0),
                  child: FilterChip(
                    label: Text(
                      'Show finished ($archivedCount)',
                      style: const TextStyle(fontSize: 12),
                    ),
                    selected: _showArchived,
                    onSelected: (v) => setState(() => _showArchived = v),
                  ),
                ),
              ),
            Expanded(
              child: lists.isEmpty
                  ? Center(
                      child: Text(
                        'No active plans.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.5),
                            ),
                      ),
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth >= 600) {
                          return GridView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 1.6,
                            ),
                            itemCount: lists.length,
                            itemBuilder: (_, i) => _ListCard(
                              list: lists[i],
                              onOpen: () => _open(lists[i]),
                              onEdit: () => _edit(lists[i]),
                              onComplete: () => _complete(lists[i]),
                              onDelete: () => _delete(lists[i]),
                            ),
                          );
                        }
                        return ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                          itemCount: lists.length,
                          itemBuilder: (_, i) => _ListCard(
                            list: lists[i],
                            onOpen: () => _open(lists[i]),
                            onEdit: () => _edit(lists[i]),
                            onComplete: () => _complete(lists[i]),
                            onDelete: () => _delete(lists[i]),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  void _open(BucketListProgress l) =>
      context.push('/goals/plan/view/${l.bucketListId}');

  void _edit(BucketListProgress l) =>
      context.push('/goals/plan/edit/${l.bucketListId}');

  Future<void> _complete(BucketListProgress l) async {
    await ref.read(databaseProvider).bucketListDao.setListStatus(
          l.bucketListId,
          l.status == 'COMPLETED' ? 'ACTIVE' : 'COMPLETED',
        );
    ref.invalidate(bucketListsProvider);
  }

  Future<void> _delete(BucketListProgress l) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete plan?'),
        content: Text(
          '"${l.name}" and its ${l.itemCount} item(s) will be deleted.\n\n'
          'The ${formatRupiah(l.spentAmount)} you spent stays in your '
          'transactions — only the grouping is removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.expense),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(databaseProvider).bucketListDao.deleteList(l.bucketListId);
    ref.invalidate(bucketListsProvider);
  }
}

// ── Summary ─────────────────────────────────────────────────────────────────

class _SummaryRow extends StatelessWidget {
  final List<BucketListProgress> lists;

  const _SummaryRow({required this.lists});

  @override
  Widget build(BuildContext context) {
    // effectiveBudget, not plannedAmount: a plan with a lump sum is judged
    // against that sum, and summing the itemised totals instead would under-
    // report every plan whose items do not yet cover its budget.
    final planned = lists.fold<int>(0, (s, l) => s + l.effectiveBudget);
    final spent = lists.fold<int>(0, (s, l) => s + l.spentAmount);
    final left = planned - spent;

    final cards = [
      _StatCard(
        label: 'Active plans',
        value: '${lists.length}',
        accent: AppColors.investment,
        icon: Icons.checklist_outlined,
      ),
      _StatCard(
        label: 'Budgeted',
        value: formatRupiah(planned),
        accent: AppColors.lightPrimaryText,
        icon: Icons.event_note_outlined,
      ),
      _StatCard(
        label: left < 0 ? 'Over budget' : 'Still to spend',
        value: formatRupiah(left.abs()),
        accent: left < 0 ? AppColors.expense : AppColors.income,
        icon: left < 0 ? Icons.warning_amber_outlined : Icons.savings_outlined,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 500) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SizedBox(
              height: 84,
              child: Row(
                children: [
                  Expanded(child: cards[0]),
                  const SizedBox(width: 10),
                  Expanded(child: cards[1]),
                  const SizedBox(width: 10),
                  Expanded(child: cards[2]),
                ],
              ),
            ),
          );
        }
        return SizedBox(
          height: 100,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: [
              SizedBox(width: 160, child: cards[0]),
              const SizedBox(width: 10),
              SizedBox(width: 170, child: cards[1]),
              const SizedBox(width: 10),
              SizedBox(width: 170, child: cards[2]),
            ],
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.accent,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: accent, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: cs.onSurface.withValues(alpha: 0.55),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Flexible(
                    child: Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: accent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── List card ───────────────────────────────────────────────────────────────

class _ListCard extends StatelessWidget {
  final BucketListProgress list;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onComplete;
  final VoidCallback onDelete;

  const _ListCard({
    required this.list,
    required this.onOpen,
    required this.onEdit,
    required this.onComplete,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final over = list.isOverBudget;
    final barColor = over ? AppColors.expense : cs.primary;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${formatRupiah(list.spentAmount)} of '
                          '${formatRupiah(list.effectiveBudget)}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: cs.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (list.status != 'ACTIVE')
                    PlanStatusChip(status: list.status),
                  PopupMenuButton<String>(
                    icon: Icon(
                      Icons.more_vert,
                      size: 18,
                      color: cs.onSurface.withValues(alpha: 0.5),
                    ),
                    onSelected: (a) {
                      switch (a) {
                        case 'edit':
                          onEdit();
                        case 'complete':
                          onComplete();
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
                        value: 'complete',
                        child: ListTile(
                          leading: Icon(
                            list.status == 'COMPLETED'
                                ? Icons.refresh
                                : Icons.check_circle_outline,
                          ),
                          title: Text(
                            list.status == 'COMPLETED'
                                ? 'Reopen'
                                : 'Mark complete',
                          ),
                          dense: true,
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: ListTile(
                          leading: Icon(
                            Icons.delete_outline,
                            color: AppColors.expense,
                          ),
                          title: Text(
                            'Delete',
                            style: TextStyle(color: AppColors.expense),
                          ),
                          dense: true,
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: (list.spentPct / 100).clamp(0.0, 1.0),
                        minHeight: 6,
                        backgroundColor: cs.surfaceContainerHighest,
                        valueColor: AlwaysStoppedAnimation(barColor),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${list.spentPct.toStringAsFixed(0)}%',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: barColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                [
                  '${list.purchasedCount}/${list.itemCount} bought',
                  if (over)
                    '${formatRupiah(list.remainingAmount.abs())} over'
                  else if (list.effectiveBudget > 0)
                    '${formatRupiah(list.remainingAmount)} left',
                  if (list.targetDate != null)
                    formatTableDate(fromIsoDate(list.targetDate!)),
                ].join(' · '),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: over
                      ? AppColors.expense
                      : cs.onSurface.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Empty state ─────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.checklist_outlined,
              size: 64,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.25),
            ),
            const SizedBox(height: 16),
            Text(
              'No spending plans yet.',
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Planning a trip or a big purchase? Set the budget, list what you need '
              'to buy, then tick items off as you go — every expense you log '
              'against it rolls up here.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
