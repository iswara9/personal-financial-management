import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/provider_types.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../features/budget/budget_providers.dart';
import '../../features/dashboard/dashboard_providers.dart';
import 'transaction_providers.dart';
import '../../providers/database_provider.dart';
import 'batch_entry_screen.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _searchController = TextEditingController();
  final _selectModeNotifier = ValueNotifier<bool>(false);
  String _searchText = '';
  String? _filterType;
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
    _searchController.dispose();
    _selectModeNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final periodAsync = ref.watch(currentPeriodCodeProvider);

    return periodAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) =>
          Scaffold(body: Center(child: Text('Error loading period: $e'))),
      data: (periodCode) => _TransactionsScaffold(
        periodCode: _selectedPeriodCode ?? periodCode,
        tabController: _tabController,
        searchController: _searchController,
        searchText: _searchText,
        selectModeNotifier: _selectModeNotifier,
        filterType: _filterType,
        isYearly: _isYearly,
        selectedYear: _selectedYear,
        onSearchChanged: (v) => setState(() => _searchText = v),
        onFilterChanged: (v) => setState(() => _filterType = v),
        onPeriodChanged: (v) => setState(() => _selectedPeriodCode = v),
        onViewToggled: (yearly) => setState(() => _isYearly = yearly),
        onYearChanged: (y) => setState(() => _selectedYear = y),
      ),
    );
  }
}

class _TransactionsScaffold extends ConsumerWidget {
  final String periodCode;
  final TabController tabController;
  final TextEditingController searchController;
  final String searchText;
  final ValueNotifier<bool> selectModeNotifier;
  final String? filterType;
  final bool isYearly;
  final int selectedYear;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String?> onFilterChanged;
  final ValueChanged<String> onPeriodChanged;
  final ValueChanged<bool> onViewToggled;
  final ValueChanged<int> onYearChanged;

  const _TransactionsScaffold({
    required this.periodCode,
    required this.tabController,
    required this.searchController,
    required this.searchText,
    required this.selectModeNotifier,
    required this.onSearchChanged,
    required this.onFilterChanged,
    required this.onPeriodChanged,
    required this.onViewToggled,
    required this.onYearChanged,
    required this.isYearly,
    required this.selectedYear,
    this.filterType,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kpisAsync = isYearly
        ? ref.watch(transactionKpisForYearProvider(selectedYear))
        : ref.watch(transactionKpisProvider(periodCode));

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      floatingActionButton: ValueListenableBuilder<bool>(
        valueListenable: selectModeNotifier,
        builder: (context, isSelectMode, _) {
          if (isSelectMode) return const SizedBox.shrink();
          return AnimatedBuilder(
            animation: tabController,
            builder: (context, _) {
              final isWide = MediaQuery.of(context).size.width >= 600;
              final isRecurring = tabController.index == 1;

              // On the Recurring tab, keep a single FAB.
              if (isRecurring) {
                return isWide
                    ? FloatingActionButton.extended(
                        heroTag: 'fab_recurring',
                        onPressed: () =>
                            context.push('/transactions/recurring/new'),
                        icon: const Icon(Icons.add),
                        label: const Text('New Rule'),
                      )
                    : FloatingActionButton(
                        heroTag: 'fab_recurring',
                        onPressed: () =>
                            context.push('/transactions/recurring/new'),
                        child: const Icon(Icons.add),
                      );
              }

              // On the All Transactions tab: primary FAB + secondary Batch Entry.
              if (isWide) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    FloatingActionButton.small(
                      heroTag: 'fab_batch',
                      tooltip: 'Batch Entry',
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const BatchEntryScreen(),
                        ),
                      ),
                      child: const Icon(Icons.edit_calendar_outlined),
                    ),
                    const SizedBox(height: 10),
                    FloatingActionButton.extended(
                      heroTag: 'fab_new',
                      onPressed: () => context.push('/transactions/new'),
                      icon: const Icon(Icons.add),
                      label: const Text('New Transaction'),
                    ),
                  ],
                );
              }

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  FloatingActionButton.small(
                    heroTag: 'fab_batch',
                    tooltip: 'Batch Entry',
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const BatchEntryScreen(),
                      ),
                    ),
                    child: const Icon(Icons.edit_calendar_outlined),
                  ),
                  const SizedBox(height: 10),
                  FloatingActionButton(
                    heroTag: 'fab_new',
                    onPressed: () => context.push('/transactions/new'),
                    child: const Icon(Icons.add),
                  ),
                ],
              );
            },
          );
        },
      ),
      body: Column(
        children: [
          _TxPageHeader(tabController: tabController),
          // KPI Cards
          kpisAsync.when(
            loading: () => const SizedBox(
              height: 90,
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => const SizedBox.shrink(),
            data: (kpis) => _KpiRow(
              income: kpis.income,
              expense: kpis.expense,
              savings: kpis.savings,
              periodCode: periodCode,
            ),
          ),
          // Period / Year selector
          _ScopeSelectorRow(
            isYearly: isYearly,
            selectedPeriodCode: periodCode,
            selectedYear: selectedYear,
            onViewToggled: onViewToggled,
            onPeriodChanged: onPeriodChanged,
            onYearChanged: onYearChanged,
          ),
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'Search transactions...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: IconButton(
                  icon: Badge(
                    isLabelVisible: filterType != null,
                    smallSize: 8,
                    child: Icon(
                      Icons.tune,
                      size: 20,
                      color: filterType != null
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                  ),
                  onPressed: () => showModalBottomSheet(
                    context: context,
                    shape: const RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(16)),
                    ),
                    builder: (ctx) => _FilterSheet(
                      current: filterType,
                      onChanged: (v) {
                        onFilterChanged(v);
                        Navigator.pop(ctx);
                      },
                    ),
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
              ),
              onChanged: onSearchChanged,
            ),
          ),
          const SizedBox(height: 8),
          // Tab content
          Expanded(
            child: TabBarView(
              controller: tabController,
              children: [
                _AllTransactionsTab(
                  periodCode: periodCode,
                  searchText: searchText,
                  selectModeNotifier: selectModeNotifier,
                  filterType: filterType,
                  isYearly: isYearly,
                  selectedYear: selectedYear,
                ),
                const _RecurringTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── KPI Row ───────────────────────────────────────────────────────────────────

class _KpiRow extends StatelessWidget {
  final int income;
  final int expense;
  final int savings;
  final String periodCode;

  const _KpiRow({
    required this.income,
    required this.expense,
    required this.savings,
    required this.periodCode,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cards = [
          _KpiCard(label: 'Total Income', value: formatRupiah(income), accent: AppColors.income, period: periodCode, icon: Icons.arrow_downward_rounded),
          _KpiCard(label: 'Total Expense', value: formatRupiah(expense), accent: AppColors.expense, period: periodCode, icon: Icons.arrow_upward_rounded),
          _KpiCard(label: 'Total Savings', value: formatRupiah(savings), accent: AppColors.investment, period: periodCode, icon: Icons.savings_outlined),
        ];
        if (constraints.maxWidth >= 500) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SizedBox(
              height: 74,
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
          height: 90,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: [
              SizedBox(width: 150, child: cards[0]),
              const SizedBox(width: 10),
              SizedBox(width: 150, child: cards[1]),
              const SizedBox(width: 10),
              SizedBox(width: 150, child: cards[2]),
            ],
          ),
        );
      },
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;
  final String period;
  final IconData icon;

  const _KpiCard({
    required this.label,
    required this.value,
    required this.accent,
    required this.period,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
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
                    color: cs.onSurface.withValues(alpha: 0.6),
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
    );
  }
}

// ── All Transactions Tab ──────────────────────────────────────────────────────

class _AllTransactionsTab extends ConsumerStatefulWidget {
  final String periodCode;
  final String searchText;
  final ValueNotifier<bool> selectModeNotifier;
  final String? filterType;
  final bool isYearly;
  final int selectedYear;

  const _AllTransactionsTab({
    required this.periodCode,
    required this.searchText,
    required this.selectModeNotifier,
    this.filterType,
    required this.isYearly,
    required this.selectedYear,
  });

  @override
  ConsumerState<_AllTransactionsTab> createState() =>
      _AllTransactionsTabState();
}

class _AllTransactionsTabState extends ConsumerState<_AllTransactionsTab> {
  final Set<String> _selected = {};

  bool get _selectMode => widget.selectModeNotifier.value;

  void _enterSelect(String firstId) {
    widget.selectModeNotifier.value = true;
    setState(() { _selected.add(firstId); });
  }

  void _exitSelect() {
    widget.selectModeNotifier.value = false;
    setState(() { _selected.clear(); });
  }

  void _toggle(String id) {
    setState(() {
      _selected.contains(id) ? _selected.remove(id) : _selected.add(id);
    });
  }

  Future<void> _deleteSelected(List<TransactionItem> all) async {
    final toDelete =
        all.where((t) => _selected.contains(t.transactionId)).toList();
    if (toDelete.isEmpty) return;
    final count = toDelete.length;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Transactions'),
        content: Text(
          'Delete $count transaction${count == 1 ? '' : 's'}?\nThis cannot be undone.',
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
    for (final tx in toDelete) {
      if (tx.type.startsWith('INVESTMENT')) {
        await db.customStatement(
          'DELETE FROM investment_records WHERE transaction_id = ?',
          [tx.transactionId],
        );
      }
      await db.transactionDao.deleteTransaction(tx.transactionId);
    }
    ref.invalidate(transactionsForPeriodProvider);
    ref.invalidate(transactionsForYearProvider);
    ref.invalidate(transactionKpisProvider);
    ref.invalidate(transactionKpisForYearProvider);
    ref.invalidate(allBudgetProgressProvider);
    if (mounted) _exitSelect();
  }

  @override
  Widget build(BuildContext context) {
    final txAsync = widget.isYearly
        ? ref.watch(transactionsForYearProvider(
            widget.selectedYear,
            searchText: widget.searchText.isEmpty ? null : widget.searchText,
          ))
        : ref.watch(transactionsForPeriodProvider(
            widget.periodCode,
            searchText: widget.searchText.isEmpty ? null : widget.searchText,
          ));

    final emptyLabel = widget.isYearly
        ? 'No transactions for ${widget.selectedYear}'
        : 'No transactions for ${widget.periodCode}';

    return txAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (transactions) {
        final filtered = widget.filterType == null
            ? transactions
            : transactions.where((t) {
                if (widget.filterType == 'INVESTMENT') {
                  return t.type.startsWith('INVESTMENT');
                }
                return t.type == widget.filterType;
              }).toList();

        if (transactions.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.receipt_long_outlined,
                  size: 48,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withOpacity(0.3),
                ),
                const SizedBox(height: 12),
                Text(
                  emptyLabel,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.5),
                      ),
                ),
              ],
            ),
          );
        }

        if (filtered.isEmpty) {
          return Center(
            child: Text(
              'No transactions match the filter',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.5),
                  ),
            ),
          );
        }

        _selected.retainWhere(
          filtered.map((t) => t.transactionId).toSet().contains,
        );

        return Stack(
          children: [
            ListView.separated(
              padding:
                  EdgeInsets.fromLTRB(16, 4, 16, _selectMode ? 72 : 88),
              itemCount: filtered.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, indent: 56),
              itemBuilder: (ctx, i) {
                final tx = filtered[i];
                return _TransactionRow(
                  key: ValueKey(tx.transactionId),
                  tx: tx,
                  isSelectMode: _selectMode,
                  isSelected: _selected.contains(tx.transactionId),
                  onToggle: () => _toggle(tx.transactionId),
                  onLongPress: _selectMode
                      ? null
                      : () => _enterSelect(tx.transactionId),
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
                totalCount: filtered.length,
                onCancel: _exitSelect,
                onDelete: () => _deleteSelected(filtered),
                onSelectAll: () => setState(() {
                  if (_selected.length == filtered.length) {
                    _selected.clear();
                  } else {
                    _selected
                      ..clear()
                      ..addAll(filtered.map((t) => t.transactionId));
                  }
                }),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TransactionRow extends ConsumerWidget {
  final TransactionItem tx;
  final bool isSelectMode;
  final bool isSelected;
  final VoidCallback? onToggle;
  final VoidCallback? onLongPress;

  const _TransactionRow({
    super.key,
    required this.tx,
    this.isSelectMode = false,
    this.isSelected = false,
    this.onToggle,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isIncome = tx.type == 'INCOME';
    final isInvestment = tx.type.startsWith('INVESTMENT');
    final amountColor = isIncome
        ? AppColors.income
        : isInvestment
            ? AppColors.investment
            : AppColors.expense;
    final amountPrefix = isIncome ? '+' : '-';

    final date = fromIsoDate(tx.transactionDate);
    final dateLabel =
        '${date.day.toString().padLeft(2, '0')} ${_monthAbbr(date.month)}';

    final titleWidget = Text(
      tx.description ?? _typeLabel(tx.type),
      style: Theme.of(context)
          .textTheme
          .bodyMedium
          ?.copyWith(fontWeight: FontWeight.w500),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    final subtitleWidget = tx.categoryId != null
        ? _CategoryChip(categoryId: tx.categoryId!)
        : tx.type.startsWith('INVESTMENT')
            ? Chip(
                label: Text(_typeLabel(tx.type)),
                padding: EdgeInsets.zero,
                labelPadding: const EdgeInsets.symmetric(horizontal: 6),
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              )
            : Text(
                _typeLabel(tx.type),
                style: Theme.of(context).textTheme.labelSmall,
              );
    final trailingWidget = Text(
      '$amountPrefix${formatRupiah(tx.amount)}',
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: amountColor,
            fontWeight: FontWeight.w600,
          ),
    );

    if (isSelectMode) {
      return ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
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
      child: Dismissible(
        key: ValueKey(tx.transactionId),
        direction: isInvestment
            ? DismissDirection.none
            : DismissDirection.horizontal,
        // startToEnd = Duplicate
        background: Container(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.85),
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.only(left: 20),
          child: const Icon(Icons.copy_outlined, color: Colors.white),
        ),
        // endToStart = Delete
        secondaryBackground: Container(
          color: AppColors.error,
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          child: const Icon(Icons.delete_outline, color: Colors.white),
        ),
        confirmDismiss: (direction) async {
          if (direction == DismissDirection.startToEnd) {
            context.push('/transactions/duplicate/${tx.transactionId}');
            return false; // keep the item in the list
          }
          return _confirmDelete(context, tx);
        },
        onDismissed: (_) => _doDelete(ref, tx),
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          leading: SizedBox(
            width: 40,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  dateLabel,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          title: titleWidget,
          subtitle: subtitleWidget,
          trailing: trailingWidget,
          onTap: isInvestment
              ? null
              : () =>
                  context.push('/transactions/edit/${tx.transactionId}'),
        ),
      ),
    );
  }

  Future<bool> _confirmDelete(
      BuildContext context, TransactionItem tx) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => _DeleteConfirmDialog(tx: tx),
    );
    return result ?? false;
  }

  Future<void> _doDelete(WidgetRef ref, TransactionItem tx) async {
    final db = ref.read(databaseProvider);
    if (tx.type.startsWith('INVESTMENT')) {
      await db.customStatement(
        'DELETE FROM investment_records WHERE transaction_id = ?',
        [tx.transactionId],
      );
    }
    await db.transactionDao.deleteTransaction(tx.transactionId);
    ref.invalidate(transactionsForPeriodProvider);
    ref.invalidate(transactionsForYearProvider);
    ref.invalidate(transactionKpisProvider);
    ref.invalidate(transactionKpisForYearProvider);
    ref.invalidate(allBudgetProgressProvider);
  }

  String _typeLabel(String type) {
    switch (type) {
      case 'INCOME':
        return 'Income';
      case 'EXPENSE':
        return 'Expense';
      case 'INVESTMENT_CONTRIBUTION':
        return 'Investment';
      case 'INVESTMENT_WITHDRAWAL':
        return 'Withdrawal';
      default:
        return type;
    }
  }

  String _monthAbbr(int month) {
    const abbr = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    return abbr[month - 1];
  }
}

class _CategoryChip extends ConsumerWidget {
  final String categoryId;

  const _CategoryChip({required this.categoryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catsAsync = ref.watch(categoriesByTypeProvider('EXPENSE'));
    final incomeCatsAsync = ref.watch(categoriesByTypeProvider('INCOME'));

    final allCats = [
      ...?catsAsync.value,
      ...?incomeCatsAsync.value,
    ];
    final cat = allCats.where((c) => c.categoryId == categoryId).firstOrNull;

    if (cat == null) return const SizedBox.shrink();

    return Chip(
      label: Text(cat.name),
      padding: EdgeInsets.zero,
      labelPadding: const EdgeInsets.symmetric(horizontal: 6),
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}

// ── Recurring Tab ─────────────────────────────────────────────────────────────

class _RecurringTab extends ConsumerWidget {
  const _RecurringTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rulesAsync = ref.watch(recurringRulesProvider);

    return rulesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (rules) {
        if (rules.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.repeat_outlined,
                    size: 48,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.3)),
                const SizedBox(height: 12),
                Text(
                  'No recurring rules yet',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.5),
                      ),
                ),
              ],
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
          itemCount: rules.length,
          separatorBuilder: (_, __) => const Divider(height: 1, indent: 56),
          itemBuilder: (context, i) => _RecurringRow(rule: rules[i]),
        );
      },
    );
  }
}

class _RecurringRow extends ConsumerWidget {
  final dynamic rule; // RecurringTransactionsTableData

  const _RecurringRow({required this.rule});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isIncome = rule.type == 'INCOME';
    final isInvestment = rule.type == 'INVESTMENT_CONTRIBUTION';
    final amountColor = isIncome
        ? AppColors.income
        : isInvestment
            ? AppColors.investment
            : AppColors.expense;

    final nextDate = fromIsoDate(rule.nextRunDate);
    final nextLabel = formatTableDate(nextDate);

    return ListTile(
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      leading: CircleAvatar(
        radius: 20,
        backgroundColor: amountColor.withOpacity(0.12),
        child: Icon(
          isIncome
              ? Icons.arrow_downward
              : isInvestment
                  ? Icons.trending_up
                  : Icons.arrow_upward,
          color: amountColor,
          size: 18,
        ),
      ),
      title: Text(
        rule.description,
        style: Theme.of(context)
            .textTheme
            .bodyMedium
            ?.copyWith(fontWeight: FontWeight.w500),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '${_freqLabel(rule.frequency)}  ·  Next: $nextLabel',
        style: Theme.of(context).textTheme.labelSmall,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            formatRupiah(rule.amount),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: amountColor,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(width: 8),
          Switch.adaptive(
            value: rule.isActive == 1,
            onChanged: (v) {},
          ),
        ],
      ),
      onTap: () =>
          context.push('/transactions/recurring/edit/${rule.recurringId}'),
    );
  }

  String _freqLabel(String freq) {
    switch (freq) {
      case 'WEEKLY':
        return 'Weekly';
      case 'MONTHLY':
        return 'Monthly';
      case 'YEARLY':
        return 'Yearly';
      default:
        return freq;
    }
  }
}

// ── Delete Confirmation Dialog ────────────────────────────────────────────────

class _DeleteConfirmDialog extends StatelessWidget {
  final TransactionItem tx;

  const _DeleteConfirmDialog({required this.tx});

  @override
  Widget build(BuildContext context) {
    final isIncome = tx.type == 'INCOME';
    final amountColor =
        isIncome ? AppColors.income : AppColors.expense;
    final amountPrefix = isIncome ? '+' : '-';
    final date = fromIsoDate(tx.transactionDate);

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.error.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.delete_outline,
                color: AppColors.error, size: 28),
          ),
          const SizedBox(height: 16),
          Text(
            'Delete Transaction?',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'This action cannot be undone.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withOpacity(0.6),
                ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tx.description ?? _typeLabel(tx.type),
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w500),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        formatTableDate(date),
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
                Text(
                  '$amountPrefix${formatRupiah(tx.amount)}',
                  style: TextStyle(
                    color: amountColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actions: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ),
      ],
    );
  }

  String _typeLabel(String type) {
    switch (type) {
      case 'INCOME':
        return 'Income';
      case 'EXPENSE':
        return 'Expense';
      case 'INVESTMENT_CONTRIBUTION':
        return 'Investment';
      case 'INVESTMENT_WITHDRAWAL':
        return 'Withdrawal';
      default:
        return type;
    }
  }
}

// ── Filter Sheet ─────────────────────────────────────────────────────────────

class _FilterSheet extends StatelessWidget {
  final String? current;
  final ValueChanged<String?> onChanged;

  const _FilterSheet({required this.current, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Filter by Type', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _typeChip(context, label: 'All', value: null),
              _typeChip(context, label: 'Income', value: 'INCOME'),
              _typeChip(context, label: 'Expense', value: 'EXPENSE'),
              _typeChip(context, label: 'Investment', value: 'INVESTMENT'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _typeChip(BuildContext context, {required String label, required String? value}) {
    final selected = current == value;
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onChanged(value),
    );
  }
}

// ── Page Header ───────────────────────────────────────────────────────────────

class _TxPageHeader extends StatelessWidget {
  final TabController tabController;
  const _TxPageHeader({required this.tabController});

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
                        'Transactions',
                        style: theme.textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Manage your financial activities',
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
              Tab(text: 'All Transactions'),
              Tab(text: 'Recurring'),
            ],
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

class _ScopeSelectorRow extends ConsumerWidget {
  final bool isYearly;
  final String selectedPeriodCode;
  final int selectedYear;
  final ValueChanged<bool> onViewToggled;
  final ValueChanged<String> onPeriodChanged;
  final ValueChanged<int> onYearChanged;

  const _ScopeSelectorRow({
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
                _ToggleChip(
                  label: 'Monthly',
                  selected: !isYearly,
                  onTap: () => onViewToggled(false),
                ),
                _ToggleChip(
                  label: 'Yearly',
                  selected: isYearly,
                  onTap: () => onViewToggled(true),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          // Period or Year picker
          Expanded(
            child: isYearly
                ? _YearPickerInline(
                    selectedYear: selectedYear,
                    onYearChanged: onYearChanged,
                  )
                : _PeriodPickerInline(
                    selectedPeriodCode: selectedPeriodCode,
                    onPeriodChanged: onPeriodChanged,
                  ),
          ),
        ],
      ),
    );
  }
}

class _ToggleChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ToggleChip({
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

class _PeriodPickerInline extends ConsumerWidget {
  final String selectedPeriodCode;
  final ValueChanged<String> onPeriodChanged;

  const _PeriodPickerInline({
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
        return DropdownButtonHideUnderline(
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

class _YearPickerInline extends ConsumerWidget {
  final int selectedYear;
  final ValueChanged<int> onYearChanged;

  const _YearPickerInline({
    required this.selectedYear,
    required this.onYearChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final yearsAsync = ref.watch(availableFinancialYearsProvider);
    final theme = Theme.of(context);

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
            items: years.map((y) {
              return DropdownMenuItem(
                value: y,
                child: Text(
                  'Full Year $y',
                  style: theme.textTheme.bodySmall,
                ),
              );
            }).toList(),
            onChanged: (v) {
              if (v != null) onYearChanged(v);
            },
          ),
        );
      },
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
