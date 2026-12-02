import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/provider_types.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../providers/database_provider.dart';
import 'budget_providers.dart';

class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgetsAsync = ref.watch(allBudgetProgressProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Budget', style: TextStyle(fontWeight: FontWeight.bold)),
            Text(
              'Track your spending limits',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.6),
                  ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/budget/new'),
        child: const Icon(Icons.add),
      ),
      body: budgetsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (budgets) {
          if (budgets.isEmpty) {
            return _EmptyState(
              onAdd: () => context.push('/budget/new'),
            );
          }

          // Group by categoryName — null category goes in "No category" at end.
          final grouped = <String?, List<BudgetProgressItem>>{};
          for (final b in budgets) {
            final key = b.categoryName; // null = ungrouped
            grouped.putIfAbsent(key, () => []).add(b);
          }

          // Sort items within each group by urgency.
          void sortGroup(List<BudgetProgressItem> g) => g.sort((a, b) {
                if (a.isOverBudget != b.isOverBudget) {
                  return a.isOverBudget ? -1 : 1;
                }
                return b.progressRatio.compareTo(a.progressRatio);
              });
          grouped.values.forEach(sortGroup);

          // Keys: named categories alphabetically, then null last.
          final keys = grouped.keys.toList()
            ..sort((a, b) {
              if (a == null) return 1;
              if (b == null) return -1;
              return a.compareTo(b);
            });

          // Build a flat list of section headers + budget cards.
          final items = <_ListItem>[];
          for (final key in keys) {
            final label = key ?? 'No category';
            items.add(_ListItem.header(label));
            for (final b in grouped[key]!) {
              items.add(_ListItem.budget(b));
            }
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
            itemCount: items.length,
            itemBuilder: (_, i) {
              final item = items[i];
              if (item.isHeader) {
                return _CategoryHeader(label: item.headerLabel!);
              }
              final b = item.budget!;
              return _BudgetCard(
                budget: b,
                onEdit: () => context.push('/budget/edit/${b.budgetId}'),
                onDelete: () => _confirmDelete(context, ref, b),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    BudgetProgressItem budget,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Budget'),
        content: Text(
            'Delete "${budget.name}"?\nThis cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style:
                FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final db = ref.read(databaseProvider);
    await db.budgetDao.deleteBudget(budget.budgetId);
    ref.invalidate(allBudgetProgressProvider);
  }
}

// ── List item discriminated union ─────────────────────────────────────────────

class _ListItem {
  final bool isHeader;
  final String? headerLabel;
  final BudgetProgressItem? budget;

  const _ListItem.header(String label)
      : isHeader = true,
        headerLabel = label,
        budget = null;

  const _ListItem.budget(BudgetProgressItem b)
      : isHeader = false,
        headerLabel = null,
        budget = b;
}

// ── Category header ───────────────────────────────────────────────────────────

class _CategoryHeader extends StatelessWidget {
  final String label;
  const _CategoryHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 6),
      child: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: theme.colorScheme.primary,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

// ── Budget Card ───────────────────────────────────────────────────────────────

class _BudgetCard extends StatelessWidget {
  final BudgetProgressItem budget;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _BudgetCard({
    required this.budget,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ratio = budget.progressRatio;
    final isOver = budget.isOverBudget;
    final isWarning = !isOver && ratio >= 0.8;

    final barColor = isOver
        ? AppColors.error
        : isWarning
            ? AppColors.warning
            : AppColors.income;

    final statusColor = isOver
        ? AppColors.error
        : isWarning
            ? AppColors.warning
            : theme.colorScheme.onSurface.withOpacity(0.55);

    final periodEnd = DateTime.parse(budget.currentPeriodEnd);
    final today = DateTime.now();
    final daysLeft = periodEnd.difference(DateTime(today.year, today.month, today.day)).inDays;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        budget.name,
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          if (budget.subcategoryName != null) ...[
                            Text(
                              budget.subcategoryName!,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.primary.withOpacity(0.8),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '  ·  ',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurface.withOpacity(0.3),
                              ),
                            ),
                          ],
                          Text(
                            _periodLabel(budget),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurface.withOpacity(0.55),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      onPressed: onEdit,
                      visualDensity: VisualDensity.compact,
                    ),
                    IconButton(
                      icon: Icon(Icons.delete_outline,
                          size: 18, color: AppColors.error),
                      onPressed: onDelete,
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 8,
                backgroundColor:
                    theme.colorScheme.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation<Color>(barColor),
              ),
            ),
            const SizedBox(height: 8),

            // Amount row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${formatRupiah(budget.spentAmount)} of ${formatRupiah(budget.targetAmount)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  isOver
                      ? 'Over by ${formatRupiah(-budget.remaining)}'
                      : daysLeft <= 7
                          ? '$daysLeft day${daysLeft == 1 ? '' : 's'} left'
                          : '${formatRupiah(budget.remaining)} left',
                  style: theme.textTheme.labelSmall
                      ?.copyWith(color: statusColor),
                ),
              ],
            ),

          ],
        ),
      ),
    );
  }

  String _periodLabel(BudgetProgressItem b) {
    final end = DateTime.parse(b.currentPeriodEnd);
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final reset = '${end.day} ${months[end.month - 1]} ${end.year}';
    switch (b.periodType) {
      case 'MONTHLY':
        return 'Monthly · resets $reset';
      case 'QUARTERLY':
        return 'Quarterly · ends $reset';
      case 'YEARLY':
        return 'Yearly · ends $reset';
      default:
        return b.periodType;
    }
  }
}

// ── Empty State ───────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.pie_chart_outline,
            size: 64,
            color: theme.colorScheme.onSurface.withOpacity(0.25),
          ),
          const SizedBox(height: 16),
          Text(
            'No budgets yet',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Set limits for your spending categories\nor recurring expenses like car service.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.4),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add Budget'),
          ),
        ],
      ),
    );
  }
}
