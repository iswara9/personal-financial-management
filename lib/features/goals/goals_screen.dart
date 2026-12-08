import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/views/goal_progress_view.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_ui.dart';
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
      body: SafeArea(
        child: PageBody(
          children: [
            PageHeader(
              title: 'Goals',
              subtitle: 'Make room for the things that matter to you.',
              actions: [
                FilledButton.icon(
                  onPressed: () => context.push(
                    _tab == _GoalsTab.savings
                        ? '/goals/new'
                        : '/goals/plan/new',
                  ),
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(
                    _tab == _GoalsTab.savings ? 'Create goal' : 'New List',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _TabStrip(
              tab: _tab,
              onChanged: (t) => setState(() => _tab = t),
            ),
            const SizedBox(height: kGutter),
            if (_tab == _GoalsTab.savings)
              ..._savingsChildren()
            else
              // Still its own widget: the spending-plans view brings its own
              // scrolling and layout, and nesting it inside PageBody's
              // scroll view would give the page two.
              const SizedBox(
                height: 900,
                child: SpendingPlansView(),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _savingsChildren() {
    final summaryAsync = ref.watch(goalSummaryProvider);
    final goalsAsync = ref.watch(
      allGoalProgressProvider(includeCompleted: true),
    );
    final theme = Theme.of(context);

    return [
      summaryAsync.when(
        loading: () => const HeroBanner(
          headline: 'Small steps. Meaningful milestones.',
          body: 'Give your savings a purpose, one goal at a time.',
        ),
        error: (_, __) => const HeroBanner(
          headline: 'Small steps. Meaningful milestones.',
          body: 'Give your savings a purpose, one goal at a time.',
        ),
        data: (summary) => HeroBanner(
          headline: 'Small steps. Meaningful milestones.',
          body: 'Give your savings a purpose, one goal at a time.',
          quote: 'A brighter tomorrow, with intention.',
          stats: [
            StatTile(
              bare: true,
              icon: Icons.flag_outlined,
              label: 'In progress',
              value: '${summary.inProgressCount}',
              caption: summary.inProgressCount == 1 ? 'goal' : 'goals',
            ),
            StatTile(
              bare: true,
              icon: Icons.check_circle_outline,
              label: 'Completed',
              value: '${summary.completedCount}',
              caption: summary.completedCount == 1 ? 'goal' : 'goals',
              iconBackground: AppColors.incomeSoft,
              iconForeground: AppColors.income,
            ),
            StatTile(
              bare: true,
              icon: Icons.savings_outlined,
              label: 'Total target',
              value: formatRupiah(summary.totalTarget),
              iconBackground: AppColors.warningSoft,
              iconForeground: AppColors.warning,
            ),
          ],
        ),
      ),
      const SizedBox(height: kGutter),
      goalsAsync.when(
        loading: () => const Center(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 60),
            child: CircularProgressIndicator(),
          ),
        ),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (goals) {
          if (goals.isEmpty) {
            return const Card(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 56),
                child: _EmptyState(),
              ),
            );
          }

          final filtered = goals.where((g) {
            if (_filterStatus != 'ALL' && g.status != _filterStatus) {
              return false;
            }
            if (_searchText.isNotEmpty &&
                !g.goalName
                    .toLowerCase()
                    .contains(_searchText.toLowerCase())) {
              return false;
            }
            return true;
          }).toList();

          // Completed goals move to a full-width strip under the grid: they
          // need far less room than one in progress, and a row of finished
          // goals at the top buries the ones still being worked on.
          final active =
              filtered.where((g) => g.status != 'COMPLETED').toList();
          final done = filtered.where((g) => g.status == 'COMPLETED').toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _FilterRow(
                filterStatus: _filterStatus,
                searchText: _searchText,
                count: filtered.length,
                onFilterChanged: (v) => setState(() => _filterStatus = v),
                onSearchChanged: (v) => setState(() => _searchText = v),
              ),
              const SizedBox(height: 16),
              if (filtered.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 44),
                    child: Center(
                      child: Text(
                        'No goals match that filter.',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ),
                ),
              if (active.isNotEmpty)
                LayoutBuilder(
                  builder: (context, c) {
                    final columns = c.maxWidth >= 1040
                        ? 3
                        : c.maxWidth >= 700
                            ? 2
                            : 1;
                    final width =
                        (c.maxWidth - kGutter * (columns - 1)) / columns;
                    return Wrap(
                      spacing: kGutter,
                      runSpacing: kGutter,
                      children: [
                        for (final g in active)
                          SizedBox(
                            width: width,
                            child: _GoalCard(
                              goal: g,
                              onEdit: () =>
                                  context.push('/goals/edit/${g.goalId}'),
                              onReopen: () => _handleReopen(g.goalId),
                              onCancel: () => _handleCancel(g.goalId),
                              onDelete: () => _handleDelete(g.goalId),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              if (done.isNotEmpty) ...[
                const SizedBox(height: kGutter),
                for (final g in done) ...[
                  _CompletedGoalRow(
                    goal: g,
                    onReopen: () => _handleReopen(g.goalId),
                    onDelete: () => _handleDelete(g.goalId),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
              const SizedBox(height: 8),
              TipStrip(
                title: 'Start with something that matters to you.',
                body: 'A goal is simply an amount you want to save for a '
                    'purpose.',
                action: TextButton.icon(
                  onPressed: () => context.push('/goals/new'),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Create goal'),
                ),
              ),
            ],
          );
        },
      ),
    ];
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

// ── Components ────────────────────────────────────────────────────────────────

/// Savings goals / Spending plans. An underlined tab strip rather than a
/// segmented button, because these are two views of a page rather than two
/// values of one setting.
class _TabStrip extends StatelessWidget {
  final _GoalsTab tab;
  final ValueChanged<_GoalsTab> onChanged;

  const _TabStrip({required this.tab, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final light = theme.brightness == Brightness.light;

    Widget item(_GoalsTab value, String label) {
      final selected = value == tab;
      return InkWell(
        onTap: () => onChanged(value),
        child: Container(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 11),
          margin: const EdgeInsets.only(right: 26),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color:
                    selected ? theme.colorScheme.primary : Colors.transparent,
                width: 2.5,
              ),
            ),
          ),
          child: Text(
            label,
            style: theme.textTheme.titleMedium?.copyWith(
              color: selected
                  ? (light
                      ? AppColors.lightPrimaryText
                      : AppColors.darkPrimary)
                  : theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outline),
        ),
      ),
      child: Row(
        children: [
          // Title case, as the reference has them: these read as the names
          // of two sections rather than as sentences.
          item(_GoalsTab.savings, 'Savings Goals'),
          item(_GoalsTab.bucketLists, 'Spending Plans'),
        ],
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  final String filterStatus;
  final String searchText;
  final int count;
  final ValueChanged<String> onFilterChanged;
  final ValueChanged<String> onSearchChanged;

  const _FilterRow({
    required this.filterStatus,
    required this.searchText,
    required this.count,
    required this.onFilterChanged,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final heading = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            'Your savings goals',
            style: theme.textTheme.headlineSmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          '$count ${count == 1 ? "goal" : "goals"}',
          style: theme.textTheme.bodySmall,
        ),
      ],
    );

    final field = SizedBox(
      width: 280,
      child: TextField(
        onChanged: onSearchChanged,
        decoration: const InputDecoration(
          hintText: 'Search goals…',
          prefixIcon: Icon(Icons.search, size: 20),
        ),
      ),
    );

    final pills = PillFilters<String>(
      selected: filterStatus,
      onSelected: onFilterChanged,
      options: const [
        ('ALL', 'All'),
        ('IN_PROGRESS', 'In progress'),
        ('COMPLETED', 'Completed'),
        ('CANCELLED', 'Cancelled'),
      ],
    );

    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < 1000) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              heading,
              const SizedBox(height: 12),
              SizedBox(width: double.infinity, child: field),
              const SizedBox(height: 12),
              pills,
            ],
          );
        }
        // Every child is bounded: `pills` is a Wrap, and a Wrap handed an
        // unbounded width lays out on one line and overflows instead of
        // wrapping, which is exactly what it is there to avoid.
        return Row(
          children: [
            Expanded(child: heading),
            const SizedBox(width: 16),
            field,
            const SizedBox(width: 14),
            Flexible(child: pills),
          ],
        );
      },
    );
  }
}

/// A finished goal, as a single quiet full-width row.
class _CompletedGoalRow extends StatelessWidget {
  final GoalProgress goal;
  final VoidCallback onReopen;
  final VoidCallback onDelete;

  const _CompletedGoalRow({
    required this.goal,
    required this.onReopen,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final light = theme.brightness == Brightness.light;

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 10, 14),
      decoration: BoxDecoration(
        color: light
            ? AppColors.incomeSoft.withValues(alpha: 0.5)
            : AppColors.income.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const IconChip(
            icon: Icons.check_circle_outline,
            background: AppColors.incomeSoft,
            foreground: AppColors.income,
            size: 38,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        goal.goalName,
                        style: theme.textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const StatusBadge('Completed',
                        tone: StatusTone.positive),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${formatRupiah(goal.currentAmount)} of '
                  '${formatRupiah(goal.targetAmount)} saved',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text('Goal reached', style: theme.textTheme.titleSmall),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_horiz, size: 20),
            tooltip: 'More',
            onSelected: (v) => v == 'reopen' ? onReopen() : onDelete(),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'reopen', child: Text('Reopen')),
              PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ],
      ),
    );
  }
}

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

  /// Guesses an icon from the goal's name, in English and Indonesian. A
  /// wrong guess costs nothing — the name is right beside it — and a page of
  /// identical flags tells the eye nothing.
  static IconData goalIcon(String name) {
    final n = name.toLowerCase();
    if (n.contains('house') || n.contains('home') || n.contains('rumah')) {
      return Icons.home_outlined;
    }
    if (n.contains('car') || n.contains('mobil') || n.contains('motor')) {
      return Icons.directions_car_outlined;
    }
    if (n.contains('travel') ||
        n.contains('trip') ||
        n.contains('vacation') ||
        n.contains('liburan') ||
        n.contains('japan')) {
      return Icons.flight_outlined;
    }
    if (n.contains('education') ||
        n.contains('school') ||
        n.contains('college') ||
        n.contains('kuliah')) {
      return Icons.school_outlined;
    }
    if (n.contains('emergency') || n.contains('darurat')) {
      return Icons.shield_outlined;
    }
    if (n.contains('retire') || n.contains('pensiun')) {
      return Icons.elderly_outlined;
    }
    if (n.contains('health') ||
        n.contains('medical') ||
        n.contains('kesehatan')) {
      return Icons.favorite_outline;
    }
    if (n.contains('business') ||
        n.contains('bisnis') ||
        n.contains('usaha')) {
      return Icons.business_center_outlined;
    }
    if (n.contains('laptop') || n.contains('phone') || n.contains('gadget')) {
      return Icons.laptop_mac_outlined;
    }
    return Icons.flag_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cancelled = goal.status == 'CANCELLED';
    final completed = goal.status == 'COMPLETED';
    final fraction = (goal.progressPct / 100).clamp(0.0, 1.0);

    final (String label, StatusTone tone) = completed
        ? ('Completed', StatusTone.positive)
        : cancelled
            ? ('Cancelled', StatusTone.neutral)
            : ('In progress', StatusTone.brand);

    // Gold, as in the reference, for a goal still being filled; sage once it
    // is met. A cancelled goal's ring is muted so it recedes.
    final ringColor = completed
        ? AppColors.income
        : cancelled
            ? theme.colorScheme.outline
            : AppColors.warning;

    return Card(
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 10, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  IconChip.forName(
                    goal.goalName,
                    icon: goalIcon(goal.goalName),
                    size: 38,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      goal.goalName,
                      style: theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(label, tone: tone),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_horiz, size: 20),
                    tooltip: 'More',
                    onSelected: (v) => switch (v) {
                      'edit' => onEdit(),
                      'reopen' => onReopen(),
                      'cancel' => onCancel(),
                      _ => onDelete(),
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(value: 'edit', child: Text('Edit')),
                      if (completed || cancelled)
                        const PopupMenuItem(
                            value: 'reopen', child: Text('Reopen'))
                      else
                        const PopupMenuItem(
                            value: 'cancel', child: Text('Cancel goal')),
                      const PopupMenuItem(
                          value: 'delete', child: Text('Delete')),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  ProgressRing(value: fraction, color: ringColor),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                formatRupiah(goal.currentAmount),
                                style: theme.textTheme.headlineSmall,
                              ),
                              const SizedBox(width: 6),
                              Text('saved',
                                  style: theme.textTheme.bodySmall),
                            ],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'of ${formatRupiah(goal.targetAmount)}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.6),
                          ),
                        ),
                        if (!completed && goal.remainingAmount > 0) ...[
                          const SizedBox(height: 6),
                          Text(
                            '${formatRupiah(goal.remainingAmount)} to go',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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
