import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/provider_types.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_ui.dart';
import '../../core/utils/currency_formatter.dart';
import '../../providers/database_provider.dart';
import 'budget_providers.dart';

/// Which budgets the pill filters let through.
enum BudgetFilter { all, within, nearLimit, over }

class BudgetScreen extends ConsumerStatefulWidget {
  const BudgetScreen({super.key});

  @override
  ConsumerState<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends ConsumerState<BudgetScreen> {
  final _searchCtrl = TextEditingController();
  String _search = '';
  BudgetFilter _filter = BudgetFilter.all;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  /// The band a budget falls in. Shared by the pill filters and the badge on
  /// each card so the two can never disagree about what "near limit" means.
  static BudgetFilter bandOf(BudgetProgressItem b) {
    if (b.isOverBudget) return BudgetFilter.over;
    if (b.progressRatio >= 0.85) return BudgetFilter.nearLimit;
    return BudgetFilter.within;
  }

  @override
  Widget build(BuildContext context) {
    final budgetsAsync = ref.watch(allBudgetProgressProvider);

    return Scaffold(
      body: SafeArea(
        child: budgetsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: _buildBody,
        ),
      ),
    );
  }

  Widget _buildBody(List<BudgetProgressItem> budgets) {
    final theme = Theme.of(context);

    final planned = budgets.fold<int>(0, (sum, b) => sum + b.targetAmount);
    final spent = budgets.fold<int>(0, (sum, b) => sum + b.spentAmount);
    final left = planned - spent;
    final used = planned > 0 ? spent / planned : 0.0;

    var visible = budgets
        .where((b) => _filter == BudgetFilter.all || bandOf(b) == _filter)
        .toList();
    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      visible = visible
          .where((b) =>
              b.name.toLowerCase().contains(q) ||
              (b.categoryName ?? '').toLowerCase().contains(q))
          .toList();
    }
    // Most urgent first: over budget, then closest to the limit.
    visible.sort((a, b) {
      if (a.isOverBudget != b.isOverBudget) return a.isOverBudget ? -1 : 1;
      return b.progressRatio.compareTo(a.progressRatio);
    });

    return PageBody(
      children: [
        PageHeader(
          title: 'Budget',
          subtitle: 'Plan your spending. Make room for what matters.',
          actions: [
            FilledButton.icon(
              onPressed: () => context.push('/budget/new'),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add budget'),
            ),
          ],
        ),
        const SizedBox(height: kGutter),
        if (budgets.isEmpty) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 56),
              child: _EmptyState(onAdd: () => context.push('/budget/new')),
            ),
          ),
        ] else ...[
          _BudgetSummary(
            left: left,
            planned: planned,
            spent: spent,
            used: used,
          ),
          const SizedBox(height: 14),
          _InsightStrip(used: used, overCount: budgets.where((b) => b.isOverBudget).length),
          const SizedBox(height: kGutter),
          _FilterBar(
            controller: _searchCtrl,
            hasText: _search.isNotEmpty,
            onSearch: (v) => setState(() => _search = v.trim()),
            onClear: () {
              _searchCtrl.clear();
              setState(() => _search = '');
            },
            selected: _filter,
            onSelect: (f) => setState(() => _filter = f),
          ),
          const SizedBox(height: 16),
          if (visible.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 44),
                child: Center(
                  child: Text(
                    'No budgets match that filter.',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ),
            )
          else
            _BudgetGrid(
              budgets: visible,
              onEdit: (b) => context.push('/budget/edit/${b.budgetId}'),
              onDelete: (b) => _confirmDelete(context, ref, b),
            ),
        ],
        const SizedBox(height: kGutter),
        TipStrip(
          icon: Icons.lightbulb_outline,
          title: 'A budget is simply a spending plan.',
          body: 'Choose a limit that fits your life. You can adjust it as '
              'your needs change.',
        ),
      ],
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

/// The headline block: what is left, against what was planned and spent.
class _BudgetSummary extends StatelessWidget {
  final int left;
  final int planned;
  final int spent;
  final double used;

  const _BudgetSummary({
    required this.left,
    required this.planned,
    required this.spent,
    required this.used,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final over = left < 0;

    final headline = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          over ? 'Over by' : 'Left to spend',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            formatRupiah(left.abs()),
            style: theme.textTheme.displaySmall?.copyWith(
              color: over ? AppColors.error : null,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Across your category budgets this period.',
          style: theme.textTheme.bodySmall,
        ),
      ],
    );

    final figures = Wrap(
      spacing: 32,
      runSpacing: 16,
      children: [
        StatTile(
          bare: true,
          icon: Icons.savings_outlined,
          label: 'Planned budget',
          value: formatRupiah(planned),
        ),
        StatTile(
          bare: true,
          icon: Icons.account_balance_wallet_outlined,
          label: 'Spent so far',
          value: formatRupiah(spent),
        ),
      ],
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: theme.brightness == Brightness.light
              ? const [Color(0xFFFDEDF3), Color(0xFFFBF2EC)]
              : const [Color(0xFF2E1B29), Color(0xFF261A22)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, c) => c.maxWidth < 680
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      headline,
                      const SizedBox(height: 20),
                      figures,
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(child: headline),
                      const SizedBox(width: 24),
                      figures,
                    ],
                  ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: MetricBar(
                  value: used,
                  color: MetricBar.toneFor(used),
                  height: 10,
                ),
              ),
              const SizedBox(width: 16),
              Text(
                '${(used * 100).round()}% used',
                style: theme.textTheme.titleSmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One line of plain-language reading of the figures above it.
class _InsightStrip extends StatelessWidget {
  final double used;
  final int overCount;

  const _InsightStrip({required this.used, required this.overCount});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final light = theme.brightness == Brightness.light;

    final (String title, String body, Color tint, Color ink) = switch (null) {
      _ when overCount > 0 => (
          '$overCount ${overCount == 1 ? "budget is" : "budgets are"} over '
              'the limit.',
          'The cards below are sorted with those first.',
          AppColors.expenseSoft,
          AppColors.expense,
        ),
      _ when used >= 0.85 => (
          'You are close to your overall limit.',
          'There is still room, but not much — check the details below.',
          AppColors.warningSoft,
          AppColors.warning,
        ),
      _ => (
          'You still have room in your plan.',
          'Spending is tracking comfortably against your limits.',
          AppColors.incomeSoft,
          AppColors.income,
        ),
    };

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      decoration: BoxDecoration(
        color: light ? tint : ink.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.spa_outlined, size: 20, color: ink),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 1),
                Text(body, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  final TextEditingController controller;
  final bool hasText;
  final ValueChanged<String> onSearch;
  final VoidCallback onClear;
  final BudgetFilter selected;
  final ValueChanged<BudgetFilter> onSelect;

  const _FilterBar({
    required this.controller,
    required this.hasText,
    required this.onSearch,
    required this.onClear,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final heading = Text(
      'Your category budgets',
      style: theme.textTheme.headlineSmall,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    final field = SizedBox(
      width: 280,
      child: TextField(
        controller: controller,
        onChanged: onSearch,
        decoration: InputDecoration(
          hintText: 'Search budgets…',
          prefixIcon: const Icon(Icons.search, size: 20),
          suffixIcon: hasText
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  onPressed: onClear,
                )
              : null,
        ),
      ),
    );
    const filters = [
      (BudgetFilter.all, 'All'),
      (BudgetFilter.within, 'Within budget'),
      (BudgetFilter.nearLimit, 'Near limit'),
      (BudgetFilter.over, 'Over budget'),
    ];
    final pills = PillFilters<BudgetFilter>(
      options: filters,
      selected: selected,
      onSelected: onSelect,
    );

    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < 980) {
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
        // Bounded on purpose: a Wrap given unbounded width lays its children
        // out on one line and overflows rather than wrapping.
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

/// Budget cards, three across on a wide window.
class _BudgetGrid extends StatelessWidget {
  final List<BudgetProgressItem> budgets;
  final ValueChanged<BudgetProgressItem> onEdit;
  final ValueChanged<BudgetProgressItem> onDelete;

  const _BudgetGrid({
    required this.budgets,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, c) {
          // Below ~330px a card cannot hold a nine-figure rupiah amount at
          // display size next to a status badge, so the count drops instead.
          final columns = c.maxWidth >= 1040
              ? 3
              : c.maxWidth >= 700
                  ? 2
                  : 1;
          const gap = kGutter;
          final width = (c.maxWidth - gap * (columns - 1)) / columns;

          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final b in budgets)
                SizedBox(
                  width: width,
                  child: _BudgetCard(
                    budget: b,
                    onEdit: () => onEdit(b),
                    onDelete: () => onDelete(b),
                  ),
                ),
            ],
          );
        },
      );
}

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
    final ratio = budget.targetAmount > 0
        ? budget.spentAmount / budget.targetAmount
        : 0.0;
    final band = _BudgetScreenState.bandOf(budget);
    final (String label, StatusTone tone) = switch (band) {
      BudgetFilter.over => ('Over budget', StatusTone.negative),
      BudgetFilter.nearLimit => ('Near limit', StatusTone.warning),
      _ => ('Within budget', StatusTone.positive),
    };
    final name = budget.categoryName ?? budget.name;

    return Card(
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 14, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  IconChip.forName(
                    name,
                    icon: Icons.local_offer_outlined,
                    size: 38,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      name,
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
                    onSelected: (v) => v == 'edit' ? onEdit() : onDelete(),
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  formatRupiah(budget.remaining.abs()),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: budget.isOverBudget ? AppColors.error : null,
                  ),
                ),
              ),
              Text(
                budget.isOverBudget ? 'over the limit' : 'left to spend',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: MetricBar(
                      value: ratio,
                      color: MetricBar.toneFor(ratio),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${(ratio * 100).round()}% used',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Divider(height: 1, color: theme.colorScheme.outline),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _Figure(
                      label: 'Spent',
                      value: formatRupiah(budget.spentAmount),
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 22,
                    color: theme.colorScheme.outline,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _Figure(
                      label: 'Budget',
                      value: formatRupiah(budget.targetAmount),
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

class _Figure extends StatelessWidget {
  final String label;
  final String value;

  const _Figure({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Text('$label ', style: theme.textTheme.bodySmall),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: theme.textTheme.titleSmall),
          ),
        ),
      ],
    );
  }
}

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
