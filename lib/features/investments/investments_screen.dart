import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/provider_types.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../dashboard/dashboard_providers.dart';
import 'investment_providers.dart';
import 'package:drift/drift.dart' show Variable;
import '../../providers/database_provider.dart';

class InvestmentsScreen extends ConsumerStatefulWidget {
  const InvestmentsScreen({super.key});

  @override
  ConsumerState<InvestmentsScreen> createState() => _InvestmentsScreenState();
}

class _InvestmentsScreenState extends ConsumerState<InvestmentsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  String? _selectedPeriodCode;
  bool _isYearly = false;
  int _selectedYear = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final periodAsync = ref.watch(currentPeriodCodeProvider);
    final effectivePeriod =
        _selectedPeriodCode ?? (periodAsync.value ?? '');

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/investments/new'),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          _InvPageHeader(tabController: _tabController),
          _KpiRow(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _InstrumentsTab(),
                _RecordsTab(
                  periodCode: effectivePeriod,
                  isYearly: _isYearly,
                  selectedYear: _selectedYear,
                  onPeriodChanged: (v) =>
                      setState(() => _selectedPeriodCode = v),
                  onViewToggled: (yearly) =>
                      setState(() => _isYearly = yearly),
                  onYearChanged: (y) =>
                      setState(() => _selectedYear = y),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Page Header ───────────────────────────────────────────────────────────────

class _InvPageHeader extends StatelessWidget {
  final TabController tabController;
  const _InvPageHeader({required this.tabController});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Material(
      color: cs.surfaceContainer,
      elevation: 0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Investments',
                        style: theme.textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Track your investment portfolio',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurface.withValues(alpha: 0.72),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          TabBar(
            controller: tabController,
            dividerColor: Colors.transparent,
            labelColor: cs.onSurface,
            unselectedLabelColor: cs.onSurface.withValues(alpha: 0.6),
            tabs: const [
              Tab(text: 'Instruments'),
              Tab(text: 'Records'),
            ],
          ),
        ],
      ),
    );
  }
}

// ── KPI Row ───────────────────────────────────────────────────────────────────

class _KpiRow extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalAsync = ref.watch(investmentKpiTotalProvider);
    final allocatedAsync = ref.watch(investmentKpiAllocatedProvider);

    final total = totalAsync.value ?? 0;
    final allocated = allocatedAsync.value ?? 0;
    final unallocated = total - allocated;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cards = [
          _KpiCard(title: 'Total Investment', value: formatRupiah(total), accent: AppColors.investment, icon: Icons.trending_up_rounded),
          _KpiCard(title: 'Goal-Allocated', value: formatRupiah(allocated), accent: AppColors.income, icon: Icons.flag_outlined),
          _KpiCard(title: 'Unallocated', value: formatRupiah(unallocated), accent: AppColors.warning, icon: Icons.account_balance_wallet_outlined),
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

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final Color accent;
  final IconData icon;

  const _KpiCard({
    required this.title,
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
                    title,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: cs.onSurface.withValues(alpha: 0.55),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: accent,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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

// ── Instruments Tab ───────────────────────────────────────────────────────────

class _InstrumentsTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(instrumentSummaryProvider);

    return summaryAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (items) {
        if (items.isEmpty) {
          return _EmptyState(
            icon: Icons.trending_up_outlined,
            message: 'No instruments yet.\nTap + to add your first investment.',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          itemBuilder: (_, i) => _InstrumentCard(item: items[i]),
        );
      },
    );
  }
}

class _InstrumentCard extends ConsumerStatefulWidget {
  final InstrumentSummaryItem item;

  const _InstrumentCard({required this.item});

  @override
  ConsumerState<_InstrumentCard> createState() => _InstrumentCardState();
}

class _GoalAllocation {
  final String goalName;
  final int amount;
  const _GoalAllocation({required this.goalName, required this.amount});
}

class _InstrumentCardState extends ConsumerState<_InstrumentCard> {
  bool _expanded = false;
  Future<List<_GoalAllocation>>? _goalBreakdownFuture;

  void _toggleExpanded() {
    setState(() {
      _expanded = !_expanded;
      if (_expanded && _goalBreakdownFuture == null) {
        _goalBreakdownFuture = _loadGoalBreakdown();
      }
    });
  }

  Future<List<_GoalAllocation>> _loadGoalBreakdown() async {
    final db = ref.read(databaseProvider);
    final rows = await db.customSelect(
      'SELECT g.goal_name, SUM(ir.amount) AS total_amount '
      'FROM investment_records ir '
      'JOIN goals g ON ir.goal_id = g.goal_id '
      'WHERE ir.investment_id = ? '
      'GROUP BY g.goal_id, g.goal_name '
      'ORDER BY total_amount DESC',
      variables: [Variable(widget.item.investmentId)],
    ).get();
    return rows
        .map((r) => _GoalAllocation(
              goalName: r.read<String>('goal_name'),
              amount: r.read<int>('total_amount'),
            ))
        .toList();
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final item = widget.item;
    final hasRecords = item.contributions > 0 || item.withdrawals > 0;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Instrument'),
        content: Text(
          hasRecords
              ? 'Delete "${item.investmentName}" and all its investment records?\n\nThis cannot be undone.'
              : 'Delete "${item.investmentName}"?\n\nThis cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final db = ref.read(databaseProvider);
    // Delete all linked records and their transactions first
    final records = await db.customSelect(
      'SELECT investment_record_id, transaction_id FROM investment_records WHERE investment_id = ?',
      variables: [Variable(item.investmentId)],
    ).get();
    for (final r in records) {
      await db.customStatement(
        'DELETE FROM investment_records WHERE investment_record_id = ?',
        [r.read<String>('investment_record_id')],
      );
      // Null for OPENING_BALANCE records, which have no linked transaction.
      final txId = r.readNullable<String>('transaction_id');
      if (txId != null) {
        await db.customStatement(
          'DELETE FROM transactions WHERE transaction_id = ?',
          [txId],
        );
      }
    }
    await db.customStatement(
      'DELETE FROM investments WHERE investment_id = ?',
      [item.investmentId],
    );
    ref.invalidate(instrumentSummaryProvider);
    ref.invalidate(allRecordsProvider);
    ref.invalidate(recordsForPeriodProvider);
    ref.invalidate(investmentKpiTotalProvider);
    ref.invalidate(investmentKpiAllocatedProvider);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final item = widget.item;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: _toggleExpanded,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _InstrumentIcon(type: item.investmentType),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.investmentName,
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Chip(
                          label: Text(item.investmentType),
                          labelStyle: const TextStyle(fontSize: 11),
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                          backgroundColor:
                              theme.colorScheme.surfaceContainerHighest,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatRupiah(item.investedAmount),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.investment,
                        ),
                      ),
                      if (item.goalLinked > 0) ...[
                        const SizedBox(height: 2),
                        Text(
                          '${formatRupiah(item.goalLinked)} goal-linked',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color:
                                theme.colorScheme.onSurface.withOpacity(0.55),
                          ),
                        ),
                      ],
                    ],
                  ),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    size: 18,
                    color: theme.colorScheme.onSurface.withOpacity(0.4),
                  ),
                ],
              ),
              if (_expanded) ...[
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _DetailStat(
                        label: 'Contributions',
                        value: formatRupiah(item.contributions),
                        color: AppColors.income),
                    _DetailStat(
                        label: 'Withdrawals',
                        value: formatRupiah(item.withdrawals),
                        color: AppColors.expense),
                    _DetailStat(
                        label: 'Net Invested',
                        value: formatRupiah(item.investedAmount),
                        color: AppColors.investment),
                  ],
                ),
                const SizedBox(height: 10),
                if (_goalBreakdownFuture != null)
                  FutureBuilder<List<_GoalAllocation>>(
                    future: _goalBreakdownFuture,
                    builder: (ctx, snap) {
                      if (!snap.hasData || snap.data!.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      final goals = snap.data!;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Divider(height: 16),
                          Text(
                            'Goal Allocations',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onSurface.withOpacity(0.6),
                            ),
                          ),
                          const SizedBox(height: 6),
                          ...goals.map((g) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.flag_outlined,
                                  size: 14,
                                  color: AppColors.investment.withOpacity(0.7),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    g.goalName,
                                    style: theme.textTheme.bodySmall,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  formatRupiah(g.amount),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.investment,
                                  ),
                                ),
                              ],
                            ),
                          )),
                          const SizedBox(height: 4),
                        ],
                      );
                    },
                  ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      icon: const Icon(Icons.delete_outline, size: 16),
                      label: const Text('Delete'),
                      style: TextButton.styleFrom(
                          foregroundColor: AppColors.error),
                      onPressed: () => _confirmDelete(context),
                    ),
                    const SizedBox(width: 4),
                    TextButton.icon(
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text('Edit'),
                      onPressed: () => context.push(
                          '/investments/instrument/edit/${item.investmentId}'),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _DetailStat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.55),
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodySmall
              ?.copyWith(fontWeight: FontWeight.w600, color: color),
        ),
      ],
    );
  }
}

// ── Records Tab ───────────────────────────────────────────────────────────────

class _RecordsTab extends ConsumerStatefulWidget {
  final String periodCode;
  final bool isYearly;
  final int selectedYear;
  final ValueChanged<String> onPeriodChanged;
  final ValueChanged<bool> onViewToggled;
  final ValueChanged<int> onYearChanged;

  const _RecordsTab({
    required this.periodCode,
    required this.isYearly,
    required this.selectedYear,
    required this.onPeriodChanged,
    required this.onViewToggled,
    required this.onYearChanged,
  });

  @override
  ConsumerState<_RecordsTab> createState() => _RecordsTabState();
}

class _RecordsTabState extends ConsumerState<_RecordsTab> {
  bool _selectMode = false;
  final Set<String> _selected = {};

  void _enterSelect(String firstId) =>
      setState(() { _selectMode = true; _selected.add(firstId); });

  void _exitSelect() =>
      setState(() { _selectMode = false; _selected.clear(); });

  void _toggle(String id) => setState(() {
        _selected.contains(id) ? _selected.remove(id) : _selected.add(id);
      });

  Future<void> _deleteSelected(List<InvestmentRecordItem> all) async {
    final toDelete =
        all.where((r) => _selected.contains(r.investmentRecordId)).toList();
    if (toDelete.isEmpty) return;
    final count = toDelete.length;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Records'),
        content: Text(
          'Delete $count investment record${count == 1 ? '' : 's'}?\nThis cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final db = ref.read(databaseProvider);
    for (final record in toDelete) {
      await db.customStatement(
        'DELETE FROM investment_records WHERE investment_record_id = ?',
        [record.investmentRecordId],
      );
      final txId = record.transactionId;
      if (txId != null) {
        await db.customStatement(
          'DELETE FROM transactions WHERE transaction_id = ?',
          [txId],
        );
      }
    }
    ref.invalidate(allRecordsProvider);
    ref.invalidate(recordsForPeriodProvider);
    ref.invalidate(instrumentSummaryProvider);
    ref.invalidate(investmentKpiTotalProvider);
    ref.invalidate(investmentKpiAllocatedProvider);
    if (mounted) _exitSelect();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isYearly && widget.periodCode.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    final recordsAsync = widget.isYearly
        ? ref.watch(recordsForYearProvider(widget.selectedYear))
        : ref.watch(recordsForPeriodProvider(widget.periodCode));
    final investmentsAsync = ref.watch(allInvestmentsProvider);

    final emptyMessage = widget.isYearly
        ? 'No investment records\nfor ${widget.selectedYear}.'
        : 'No investment records\nfor ${widget.periodCode}.';

    return Column(
      children: [
        _InvScopeSelectorRow(
          isYearly: widget.isYearly,
          selectedPeriodCode: widget.periodCode,
          selectedYear: widget.selectedYear,
          onViewToggled: widget.onViewToggled,
          onPeriodChanged: widget.onPeriodChanged,
          onYearChanged: widget.onYearChanged,
        ),
        Expanded(
          child: recordsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
            data: (records) {
              if (records.isEmpty) {
                return _EmptyState(
                  icon: Icons.receipt_long_outlined,
                  message: emptyMessage,
                );
              }

              final instruments = investmentsAsync.value ?? [];
              final nameMap = {
                for (final inv in instruments)
                  inv.investmentId: inv.investmentName
              };

              _selected.retainWhere(
                records.map((r) => r.investmentRecordId).toSet().contains,
              );

              return Stack(
                children: [
                  ListView.separated(
                    padding: EdgeInsets.fromLTRB(
                        16, 8, 16, _selectMode ? 72 : 16),
                    itemCount: records.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final record = records[i];
                      return _RecordRow(
                        key: ValueKey(record.investmentRecordId),
                        record: record,
                        instrumentName: nameMap[record.investmentId] ?? '—',
                        isSelectMode: _selectMode,
                        isSelected:
                            _selected.contains(record.investmentRecordId),
                        onToggle: () => _toggle(record.investmentRecordId),
                        onLongPress: _selectMode
                            ? null
                            : () => _enterSelect(record.investmentRecordId),
                      );
                    },
                  ),
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                    bottom: _selectMode ? 0 : -80,
                    left: 0,
                    right: 0,
                    child: _BulkActionBar(
                      selectedCount: _selected.length,
                      totalCount: records.length,
                      onCancel: _exitSelect,
                      onDelete: () => _deleteSelected(records),
                      onSelectAll: () => setState(() {
                        if (_selected.length == records.length) {
                          _selected.clear();
                        } else {
                          _selected
                            ..clear()
                            ..addAll(
                                records.map((r) => r.investmentRecordId));
                        }
                      }),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _RecordRow extends StatelessWidget {
  final InvestmentRecordItem record;
  final String instrumentName;
  final bool isSelectMode;
  final bool isSelected;
  final VoidCallback? onToggle;
  final VoidCallback? onLongPress;

  const _RecordRow({
    super.key,
    required this.record,
    required this.instrumentName,
    this.isSelectMode = false,
    this.isSelected = false,
    this.onToggle,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isContribution = record.recordType == 'CONTRIBUTION';
    final color = isContribution ? AppColors.income : AppColors.expense;
    final sign = isContribution ? '+' : '-';

    final leadingWidget = CircleAvatar(
      radius: 18,
      backgroundColor: color.withOpacity(0.12),
      child: Icon(
        isContribution ? Icons.arrow_downward : Icons.arrow_upward,
        color: color,
        size: 16,
      ),
    );
    final titleWidget = Text(
      instrumentName,
      style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
    );
    final subtitleWidget = Row(
      children: [
        Text(
          formatTableDate(DateTime.parse(record.investmentDate)),
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.55),
          ),
        ),
        if (record.goalId != null) ...[
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              'Goal-linked',
              style: theme.textTheme.labelSmall
                  ?.copyWith(color: theme.colorScheme.primary),
            ),
          ),
        ],
      ],
    );
    final trailingWidget = Text(
      '$sign${formatRupiah(record.amount)}',
      style: theme.textTheme.bodyMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: color,
      ),
    );

    if (isSelectMode) {
      return ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        leading: Checkbox(
          value: isSelected,
          onChanged: (_) => onToggle?.call(),
        ),
        title: titleWidget,
        subtitle: subtitleWidget,
        trailing: trailingWidget,
        onTap: onToggle,
      );
    }

    return GestureDetector(
      onLongPress: onLongPress,
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        leading: leadingWidget,
        title: titleWidget,
        subtitle: subtitleWidget,
        trailing: trailingWidget,
        onTap: () =>
            context.push('/investments/edit/${record.investmentRecordId}'),
      ),
    );
  }
}

// ── Shared helpers ────────────────────────────────────────────────────────────

class _InstrumentIcon extends StatelessWidget {
  final String type;

  const _InstrumentIcon({required this.type});

  @override
  Widget build(BuildContext context) {
    final IconData icon;
    final Color color;
    switch (type) {
      case 'Mutual Fund':
        icon = Icons.account_balance_outlined;
        color = AppColors.chartPalette[0];
      case 'Gold':
        icon = Icons.diamond_outlined;
        color = AppColors.warning;
      case 'Deposit':
        icon = Icons.savings_outlined;
        color = AppColors.income;
      case 'Stock':
        icon = Icons.show_chart;
        color = AppColors.chartPalette[4];
      case 'Bond':
        icon = Icons.receipt_outlined;
        color = AppColors.chartPalette[5];
      default:
        icon = Icons.attach_money;
        color = AppColors.investment;
    }

    return CircleAvatar(
      radius: 20,
      backgroundColor: color.withOpacity(0.12),
      child: Icon(icon, color: color, size: 18),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;

  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 64,
              color: theme.colorScheme.onSurface.withOpacity(0.25)),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.55),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Period Selector Row ───────────────────────────────────────────────────────

class _PeriodSelectorRow extends ConsumerWidget {
  final String selectedPeriodCode;
  final ValueChanged<String> onPeriodChanged;

  const _PeriodSelectorRow({
    required this.selectedPeriodCode,
    required this.onPeriodChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final periodsAsync = ref.watch(availablePeriodsProvider);
    final theme = Theme.of(context);

    return periodsAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (periods) {
        if (periods.isEmpty) return const SizedBox.shrink();
        final effectiveCode =
            periods.any((p) => p.periodCode == selectedPeriodCode)
                ? selectedPeriodCode
                : periods.first.periodCode;
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(
            children: [
              Icon(
                Icons.calendar_month_outlined,
                size: 16,
                color: theme.colorScheme.onSurface.withOpacity(0.55),
              ),
              const SizedBox(width: 6),
              Text(
                'Period:',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: effectiveCode,
                    isExpanded: true,
                    isDense: true,
                    items: periods.map((p) {
                      return DropdownMenuItem(
                        value: p.periodCode,
                        child: Text(
                          '${p.periodCode}  (${_fmtRange(p)})',
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      );
                    }).toList(),
                    onChanged: (v) {
                      if (v != null) onPeriodChanged(v);
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _fmtRange(PeriodEntry p) {
    final s = DateTime.parse(p.startDate);
    final e = DateTime.parse(p.endDate);
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${s.day} ${months[s.month - 1]} – ${e.day} ${months[e.month - 1]}';
  }
}

// ── Scope Selector Row (Monthly / Yearly toggle + picker) ────────────────────

class _InvScopeSelectorRow extends ConsumerWidget {
  final bool isYearly;
  final String selectedPeriodCode;
  final int selectedYear;
  final ValueChanged<bool> onViewToggled;
  final ValueChanged<String> onPeriodChanged;
  final ValueChanged<int> onYearChanged;

  const _InvScopeSelectorRow({
    required this.isYearly,
    required this.selectedPeriodCode,
    required this.selectedYear,
    required this.onViewToggled,
    required this.onPeriodChanged,
    required this.onYearChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          // Monthly / Yearly toggle
          Container(
            height: 32,
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ScopeChip(label: 'Monthly', selected: !isYearly,
                    onTap: () => onViewToggled(false)),
                _ScopeChip(label: 'Yearly', selected: isYearly,
                    onTap: () => onViewToggled(true)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          // Period or Year picker
          Expanded(
            child: isYearly
                ? _buildYearPicker(context, ref, cs, theme)
                : _buildPeriodPicker(context, ref, theme),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodPicker(BuildContext context, WidgetRef ref, ThemeData theme) {
    final periodsAsync = ref.watch(availablePeriodsProvider);
    return periodsAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (periods) {
        if (periods.isEmpty) return const SizedBox.shrink();
        final effectiveCode =
            periods.any((p) => p.periodCode == selectedPeriodCode)
                ? selectedPeriodCode
                : periods.first.periodCode;
        return DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: effectiveCode,
            isExpanded: true,
            isDense: true,
            items: periods.map((p) {
              final s = DateTime.parse(p.startDate);
              final e = DateTime.parse(p.endDate);
              const months = [
                'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
              ];
              final range = '${s.day} ${months[s.month - 1]} – ${e.day} ${months[e.month - 1]}';
              return DropdownMenuItem(
                value: p.periodCode,
                child: Text('${p.periodCode}  ($range)',
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall),
              );
            }).toList(),
            onChanged: (v) { if (v != null) onPeriodChanged(v); },
          ),
        );
      },
    );
  }

  Widget _buildYearPicker(BuildContext context, WidgetRef ref, ColorScheme cs, ThemeData theme) {
    final yearsAsync = ref.watch(availableFinancialYearsProvider);
    return yearsAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (years) {
        if (years.isEmpty) return const SizedBox.shrink();
        final effectiveYear =
            years.contains(selectedYear) ? selectedYear : years.first;
        return DropdownButtonHideUnderline(
          child: DropdownButton<int>(
            value: effectiveYear,
            isExpanded: true,
            isDense: true,
            items: years.map((y) => DropdownMenuItem(
              value: y,
              child: Text('Full Year $y', style: theme.textTheme.bodySmall),
            )).toList(),
            onChanged: (v) { if (v != null) onYearChanged(v); },
          ),
        );
      },
    );
  }
}

class _ScopeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ScopeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? cs.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: selected ? cs.onPrimary : cs.onSurface.withValues(alpha: 0.7),
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
        ),
      ),
    );
  }
}

// ── Bulk Action Bar ───────────────────────────────────────────────────────────

class _BulkActionBar extends StatelessWidget {
  final int selectedCount;
  final int totalCount;
  final VoidCallback onCancel;
  final VoidCallback onDelete;
  final VoidCallback onSelectAll;

  const _BulkActionBar({
    required this.selectedCount,
    required this.totalCount,
    required this.onCancel,
    required this.onDelete,
    required this.onSelectAll,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final allSelected = selectedCount == totalCount;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            TextButton(onPressed: onCancel, child: const Text('Cancel')),
            const SizedBox(width: 4),
            TextButton(
              onPressed: onSelectAll,
              child: Text(allSelected ? 'Deselect All' : 'Select All'),
            ),
            const Spacer(),
            FilledButton.icon(
              style: selectedCount > 0
                  ? FilledButton.styleFrom(
                      backgroundColor: AppColors.error)
                  : null,
              onPressed: selectedCount > 0 ? onDelete : null,
              icon: const Icon(Icons.delete_outline, size: 18),
              label: Text(
                selectedCount > 0
                    ? 'Delete ($selectedCount)'
                    : 'Delete',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
