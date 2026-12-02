import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/views/goal_progress_view.dart';
import '../../core/models/provider_types.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../providers/database_provider.dart';
import '../spending_planner/spending_plans_view.dart';
import 'goal_providers.dart';

class GoalsScreen extends ConsumerStatefulWidget {
  const GoalsScreen({super.key});

  @override
  ConsumerState<GoalsScreen> createState() => _GoalsScreenState();
}

/// The two things this screen holds. Savings goals accumulate money; bucket
/// lists plan and track its spending. Related enough to share a page, distinct
/// enough to keep separate tabs.
enum _GoalsTab { savings, bucketLists }

class _GoalsScreenState extends ConsumerState<GoalsScreen> {
  String _filterStatus = 'ALL'; // ALL | IN_PROGRESS | COMPLETED | CANCELLED
  String _searchText = '';
  _GoalsTab _tab = _GoalsTab.savings;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _GoalsPageHeader(
            tab: _tab,
            onTabChanged: (t) => setState(() => _tab = t),
            onAdd: () => context.push(
              _tab == _GoalsTab.savings ? '/goals/new' : '/goals/plan/new',
            ),
          ),
          Expanded(
            child: _tab == _GoalsTab.savings
                ? _buildSavingsTab()
                : const SpendingPlansView(),
          ),
        ],
      ),
    );
  }

  Widget _buildSavingsTab() {
    final summaryAsync = ref.watch(goalSummaryProvider);
    final goalsAsync = ref.watch(
      allGoalProgressProvider(includeCompleted: true),
    );

    return Column(
        children: [
          _SummaryRow(summaryAsync: summaryAsync),
          _FilterRow(
            filterStatus: _filterStatus,
            searchText: _searchText,
            onFilterChanged: (v) => setState(() => _filterStatus = v),
            onSearchChanged: (v) => setState(() => _searchText = v),
          ),
          Expanded(
            child: goalsAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (goals) {
                final filtered = goals.where((g) {
                  if (_filterStatus != 'ALL' && g.status != _filterStatus) {
                    return false;
                  }
                  if (_searchText.isNotEmpty &&
                      !g.goalName.toLowerCase().contains(_searchText.toLowerCase())) {
                    return false;
                  }
                  return true;
                }).toList();

                if (goals.isEmpty) return const _EmptyState();
                if (filtered.isEmpty) {
                  return Center(
                    child: Text(
                      'No goals match the filter',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                          ),
                    ),
                  );
                }
                return LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth >= 600) {
                      return GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.5,
                        ),
                        itemCount: filtered.length,
                        itemBuilder: (_, i) => _GoalCard(
                          goal: filtered[i],
                          onEdit: () => context.push('/goals/edit/${filtered[i].goalId}'),
                          onReopen: () => _handleReopen(filtered[i].goalId),
                          onCancel: () => _handleCancel(filtered[i].goalId),
                          onDelete: () => _handleDelete(filtered[i].goalId),
                        ),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                      itemCount: filtered.length,
                      itemBuilder: (_, i) => _GoalCard(
                        goal: filtered[i],
                        onEdit: () => context.push('/goals/edit/${filtered[i].goalId}'),
                        onReopen: () => _handleReopen(filtered[i].goalId),
                        onCancel: () => _handleCancel(filtered[i].goalId),
                        onDelete: () => _handleDelete(filtered[i].goalId),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
    );
  }

  void _invalidate() {
    ref.invalidate(allGoalProgressProvider);
    ref.invalidate(goalSummaryProvider);
  }

  Future<void> _handleReopen(String goalId) async {
    final db = ref.read(databaseProvider);
    await db.goalDao.setInProgress(
      goalId,
      suspendAutoComplete: true,
      clearCompletedAt: true,
    );
    _invalidate();
  }

  Future<void> _handleCancel(String goalId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Goal?'),
        content: const Text(
            'This goal will be marked as cancelled. You can reopen it manually later.'),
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

    final db = ref.read(databaseProvider);
    final now = DateTime.now().toIso8601String();
    await db.customStatement(
      "UPDATE goals SET status = 'CANCELLED', updated_at = ? WHERE goal_id = ?",
      [now, goalId],
    );
    _invalidate();
  }

  Future<void> _handleDelete(String goalId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Goal?'),
        content: const Text(
            'Goals with linked investment records cannot be deleted. Unlink or cancel them first.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
                backgroundColor: AppColors.expense),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      final db = ref.read(databaseProvider);
      await db.goalDao.deleteGoal(goalId);
      _invalidate();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'Cannot delete: goal has linked records. Unlink them first.')),
        );
      }
    }
  }
}

// ── Page Header ───────────────────────────────────────────────────────────────

class _GoalsPageHeader extends StatelessWidget {
  final _GoalsTab tab;
  final ValueChanged<_GoalsTab> onTabChanged;
  final VoidCallback onAdd;

  const _GoalsPageHeader({
    required this.tab,
    required this.onTabChanged,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isSavings = tab == _GoalsTab.savings;

    Widget tabButton(String label, _GoalsTab value) {
      final selected = tab == value;
      return GestureDetector(
        onTap: () => onTabChanged(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? cs.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: selected
                  ? cs.primary
                  : cs.onSurface.withValues(alpha: 0.65),
              fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
            ),
          ),
        ),
      );
    }

    return Material(
      color: cs.surfaceContainer,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Goals',
                        style: theme.textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isSavings
                            ? 'Track your savings goals'
                            : 'Plan what you will spend, and on what',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurface.withValues(alpha: 0.72),
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton.icon(
                  onPressed: onAdd,
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(isSavings ? 'Create Goal' : 'New List'),
                  style: FilledButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    textStyle: const TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  tabButton('Savings Goals', _GoalsTab.savings),
                  tabButton('Spending Plans', _GoalsTab.bucketLists),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Filter Row ────────────────────────────────────────────────────────────────

class _FilterRow extends StatelessWidget {
  final String filterStatus;
  final String searchText;
  final ValueChanged<String> onFilterChanged;
  final ValueChanged<String> onSearchChanged;

  const _FilterRow({
    required this.filterStatus,
    required this.searchText,
    required this.onFilterChanged,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    Widget filterTab(String label, String value) {
      final selected = filterStatus == value;
      return GestureDetector(
        onTap: () => onFilterChanged(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: selected ? cs.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: selected ? cs.onPrimary : cs.onSurface.withValues(alpha: 0.65),
              fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              filterTab('All', 'ALL'),
              filterTab('In Progress', 'IN_PROGRESS'),
              filterTab('Completed', 'COMPLETED'),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search goals...',
              prefixIcon: const Icon(Icons.search, size: 20),
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: cs.surfaceContainerHighest,
            ),
            onChanged: onSearchChanged,
          ),
        ),
      ],
    );
  }
}

// ── Summary Row ───────────────────────────────────────────────────────────────

class _SummaryRow extends StatelessWidget {
  final AsyncValue<GoalSummaryData> summaryAsync;

  const _SummaryRow({required this.summaryAsync});

  @override
  Widget build(BuildContext context) {
    final data = summaryAsync.value;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cards = [
          _StatCard(label: 'In Progress', value: '${data?.inProgressCount ?? 0}', suffix: 'goals', accent: AppColors.investment, icon: Icons.pending_outlined),
          _StatCard(label: 'Completed', value: '${data?.completedCount ?? 0}', suffix: 'goals', accent: AppColors.income, icon: Icons.check_circle_outline),
          _StatCard(label: 'Total Target', value: formatRupiah(data?.totalTarget ?? 0), suffix: '', accent: AppColors.lightPinkText, icon: Icons.flag_outlined),
        ];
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
              SizedBox(width: 160, child: cards[1]),
              const SizedBox(width: 10),
              SizedBox(width: 160, child: cards[2]),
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
  final String suffix;
  final Color accent;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.suffix,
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
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Flexible(
                        child: Text(
                          value,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: accent,
                          ),
                        ),
                      ),
                      if (suffix.isNotEmpty) ...[
                        const SizedBox(width: 4),
                        Text(
                          suffix,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: cs.onSurface.withValues(alpha: 0.55),
                          ),
                        ),
                      ],
                    ],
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

// ── Goal Card ─────────────────────────────────────────────────────────────────

class _GoalCard extends StatelessWidget {
  final GoalProgress goal;
  final VoidCallback onEdit;
  final VoidCallback onReopen;
  final VoidCallback onCancel;
  final VoidCallback onDelete;

  const _GoalCard({
    required this.goal,
    required this.onEdit,
    required this.onReopen,
    required this.onCancel,
    required this.onDelete,
  });

  static IconData _goalIcon(String name) {
    final n = name.toLowerCase();
    if (n.contains('house') || n.contains('home') || n.contains('rumah')) return Icons.home_outlined;
    if (n.contains('car') || n.contains('mobil') || n.contains('motor')) return Icons.directions_car_outlined;
    if (n.contains('travel') || n.contains('trip') || n.contains('vacation') || n.contains('liburan')) return Icons.flight_outlined;
    if (n.contains('education') || n.contains('school') || n.contains('college') || n.contains('kuliah')) return Icons.school_outlined;
    if (n.contains('emergency') || n.contains('dana darurat')) return Icons.shield_outlined;
    if (n.contains('retire') || n.contains('pensiun')) return Icons.elderly_outlined;
    if (n.contains('health') || n.contains('medical') || n.contains('kesehatan')) return Icons.favorite_outline;
    if (n.contains('business') || n.contains('bisnis') || n.contains('usaha')) return Icons.business_center_outlined;
    return Icons.flag_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isCompleted = goal.status == 'COMPLETED';
    final isCancelled = goal.status == 'CANCELLED';
    final pct = goal.progressPct.clamp(0.0, 100.0);
    final barColor = isCompleted ? AppColors.income : cs.primary;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon-in-circle
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: cs.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(_goalIcon(goal.goalName), color: cs.primary, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        goal.goalName,
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${formatRupiah(goal.currentAmount)} / ${formatRupiah(goal.targetAmount)}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: cs.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
                _StatusChip(status: goal.status),
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert, size: 18, color: cs.onSurface.withValues(alpha: 0.5)),
                  onSelected: (action) {
                    switch (action) {
                      case 'edit': onEdit();
                      case 'reopen': onReopen();
                      case 'cancel': onCancel();
                      case 'delete': onDelete();
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                        value: 'edit',
                        child: ListTile(leading: Icon(Icons.edit_outlined), title: Text('Edit'), dense: true, visualDensity: VisualDensity.compact)),
                    if (isCompleted)
                      const PopupMenuItem(
                          value: 'reopen',
                          child: ListTile(leading: Icon(Icons.refresh), title: Text('Reopen'), dense: true, visualDensity: VisualDensity.compact)),
                    if (!isCancelled)
                      const PopupMenuItem(
                          value: 'cancel',
                          child: ListTile(leading: Icon(Icons.cancel_outlined), title: Text('Cancel'), dense: true, visualDensity: VisualDensity.compact)),
                    const PopupMenuItem(
                        value: 'delete',
                        child: ListTile(
                            leading: Icon(Icons.delete_outline, color: AppColors.expense),
                            title: Text('Delete', style: TextStyle(color: AppColors.expense)),
                            dense: true,
                            visualDensity: VisualDensity.compact)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Progress bar
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: pct / 100,
                      minHeight: 6,
                      backgroundColor: cs.surfaceContainerHighest,
                      valueColor: AlwaysStoppedAnimation(barColor),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${pct.toStringAsFixed(0)}%',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: barColor,
                  ),
                ),
              ],
            ),

            if (goal.remainingAmount > 0 && !isCompleted) ...[
              const SizedBox(height: 6),
              Text(
                '${formatRupiah(goal.remainingAmount)} remaining',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: cs.onSurface.withValues(alpha: 0.5),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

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
      padding:
          const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
            fontSize: 11, fontWeight: FontWeight.w600, color: fg),
      ),
    );
  }
}

// ── Empty State ───────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.flag_outlined,
            size: 64,
            color: theme.colorScheme.onSurface.withOpacity(0.25),
          ),
          const SizedBox(height: 16),
          Text(
            'No goals yet.\nTap + to add your first goal.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color:
                  theme.colorScheme.onSurface.withOpacity(0.55),
            ),
          ),
        ],
      ),
    );
  }
}
