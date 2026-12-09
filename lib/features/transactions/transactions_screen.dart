import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/provider_types.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_ui.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../features/budget/budget_providers.dart';
import '../../features/dashboard/dashboard_providers.dart';
import 'flow_breakdown_sheet.dart';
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
              isYearly: isYearly,
              selectedYear: selectedYear,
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
            padding: const EdgeInsets.fromLTRB(kGutter, 10, kGutter, 0),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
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
              ),
              onChanged: onSearchChanged,
                ),
              ),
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
  final bool isYearly;
  final int selectedYear;

  const _KpiRow({
    required this.income,
    required this.expense,
    required this.savings,
    required this.periodCode,
    required this.isYearly,
    required this.selectedYear,
  });

  @override
  Widget build(BuildContext context) {
    final periodLabel = isYearly ? 'Full Year $selectedYear' : periodCode;
    void openBreakdown(FlowDirection direction) => showFlowBreakdown(
          context,
          direction: direction,
          periodCode: periodCode,
          isYearly: isYearly,
          selectedYear: selectedYear,
          periodLabel: periodLabel,
        );

    // No "tap for more" caption on the two tappable tiles: a third line of
    // text under each pushes the row ~5px taller, and the list card below it
    // is already laid out to the pixel. The chevron carries the affordance.
    final tiles = [
      StatTile(
        icon: Icons.arrow_downward_rounded,
        iconBackground: AppColors.incomeSoft,
        iconForeground: AppColors.income,
        label: 'Total income',
        value: formatRupiah(income),
        onTap: () => openBreakdown(FlowDirection.moneyIn),
      ),
      StatTile(
        icon: Icons.arrow_upward_rounded,
        iconBackground: AppColors.expenseSoft,
        iconForeground: AppColors.expense,
        label: 'Total expenses',
        value: formatRupiah(expense),
        onTap: () => openBreakdown(FlowDirection.moneyOut),
      ),
      StatTile(
        icon: Icons.savings_outlined,
        label: 'Money saved',
        value: formatRupiah(savings),
        caption: 'Income minus expenses',
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(kGutter, 16, kGutter, 4),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
          child: LayoutBuilder(
            builder: (context, c) {
              if (c.maxWidth < 700) {
                return Column(
                  // Stretched: stacked tiles should be one column of equal
                  // width, not three cards of three widths centred under
                  // each other.
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final tile in tiles) ...[
                      tile,
                      if (tile != tiles.last) const SizedBox(height: 10),
                    ],
                  ],
                );
              }
              // IntrinsicHeight, because the tiles should match heights but
              // this Row sits in a Column with no height to stretch into —
              // CrossAxisAlignment.stretch alone asks for an infinite one.
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final tile in tiles) ...[
                      Expanded(child: tile),
                      if (tile != tiles.last) const SizedBox(width: kGutter),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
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
            Padding(
              padding: EdgeInsets.fromLTRB(
                  kGutter, 4, kGutter, _selectMode ? 72 : 20),
              child: Center(
                child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(maxWidth: kMaxContentWidth),
                  // One card holding a column header and the rows, rather
                  // than rows floating on the page background: the reference
                  // reads these as a ledger, and a ledger needs an edge.
                  child: LayoutBuilder(
                    builder: (context, c) {
                      // Below this the four columns cannot hold their
                      // minimum widths, so each row folds onto two lines
                      // and the column headings go away with them.
                      final compact = c.maxWidth < _kTableMinWidth;
                      return TableCard(
                        header: compact ? null : const _TxTableHeader(),
                        child: ListView.separated(
                          padding: EdgeInsets.zero,
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) => Divider(
                            height: 1,
                            color: Theme.of(context).colorScheme.outline,
                          ),
                          itemBuilder: (ctx, i) {
                            final tx = filtered[i];
                            return _TransactionRow(
                              key: ValueKey(tx.transactionId),
                              tx: tx,
                              compact: compact,
                              isSelectMode: _selectMode,
                              isSelected:
                                  _selected.contains(tx.transactionId),
                              onToggle: () => _toggle(tx.transactionId),
                              onLongPress: _selectMode
                                  ? null
                                  : () => _enterSelect(tx.transactionId),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ),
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

/// Column geometry shared by [_TxTableHeader] and [_TransactionRow].
///
/// Two widgets drawing the same table have to agree on this or the headings
/// stop sitting over their columns, so the numbers live in one place.
const double _kDateCol = 64;

/// Below this a row folds onto two lines instead of keeping its columns.
const double _kTableMinWidth = 720;
const double _kCategoryCol = 190;
const double _kAmountCol = 160;

/// The column headings above the ledger.
class _TxTableHeader extends StatelessWidget {
  const _TxTableHeader();

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium;
    return Row(
      children: [
        SizedBox(width: _kDateCol, child: Text('Date', style: style)),
        const SizedBox(width: 12),
        Expanded(child: Text('Description', style: style)),
        SizedBox(width: _kCategoryCol, child: Text('Category', style: style)),
        SizedBox(
          width: _kAmountCol,
          child: Text('Amount', style: style, textAlign: TextAlign.end),
        ),
      ],
    );
  }
}

class _TransactionRow extends ConsumerWidget {
  final TransactionItem tx;

  /// Two lines instead of four columns, for a narrow window.
  final bool compact;

  final bool isSelectMode;
  final bool isSelected;
  final VoidCallback? onToggle;
  final VoidCallback? onLongPress;

  const _TransactionRow({
    super.key,
    required this.tx,
    this.compact = false,
    this.isSelectMode = false,
    this.isSelected = false,
    this.onToggle,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Resolved here rather than inside the chip so the row's icon and its
    // category pill hash the same string, and so come out the same colour.
    final categoryName = tx.categoryId == null
        ? null
        : _categoryName(ref, tx.categoryId!);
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

    final nameLabel = tx.description ?? _typeLabel(tx.type);

    final dateCell = SizedBox(
      width: compact ? null : _kDateCol,
      child: Text(
        dateLabel,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              fontWeight: FontWeight.w600,
            ),
      ),
    );

    final nameCell = Row(
      children: [
        IconChip.forName(
          categoryName ?? _typeLabel(tx.type),
          icon: _typeIcon(tx.type),
          size: 34,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            nameLabel,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(fontWeight: FontWeight.w600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    final categoryCell = SizedBox(
      width: compact ? null : _kCategoryCol,
      child: Align(
        alignment: Alignment.centerLeft,
        child: categoryName != null
            ? _CategoryPill(name: categoryName)
            : StatusBadge(
                _typeLabel(tx.type),
                tone: isInvestment ? StatusTone.brand : StatusTone.neutral,
              ),
      ),
    );

    final amountCell = SizedBox(
      width: compact ? null : _kAmountCol,
      child: Text(
        '$amountPrefix${formatRupiah(tx.amount)}',
        textAlign: TextAlign.end,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: amountColor,
              fontWeight: FontWeight.w700,
            ),
      ),
    );

    final checkbox = isSelectMode
        ? [
            SizedBox(
              width: 32,
              child: Checkbox(
                value: isSelected,
                onChanged: (_) => onToggle?.call(),
              ),
            ),
            const SizedBox(width: 8),
          ]
        : const <Widget>[];

    final row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: compact
          // Date and category drop under the description rather than
          // competing with it for a width neither can have.
          ? Row(
              children: [
                ...checkbox,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      nameCell,
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          dateCell,
                          const SizedBox(width: 8),
                          Flexible(child: categoryCell),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                // Not Flexible: that would make it share the free space with
                // the Expanded beside it and leave the figure floating in
                // the middle of its half instead of flush right.
                amountCell,
              ],
            )
          : Row(
              children: [
                ...checkbox,
                dateCell,
                const SizedBox(width: 12),
                Expanded(child: nameCell),
                categoryCell,
                amountCell,
              ],
            ),
    );

    if (isSelectMode) {
      return InkWell(onTap: onToggle, child: row);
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
        child: InkWell(
          onTap: isInvestment
              ? null
              : () => context.push('/transactions/edit/${tx.transactionId}'),
          child: row,
        ),
      ),
    );
  }

  /// A glyph for the kind of movement, not for the category: the category
  /// already has its own chip one column over, and repeating it twice in a
  /// row reads as noise.
  IconData _typeIcon(String type) {
    switch (type) {
      case 'INCOME':
        return Icons.south_west_rounded;
      case 'INVESTMENT_CONTRIBUTION':
        return Icons.trending_up_rounded;
      case 'INVESTMENT_WITHDRAWAL':
        return Icons.trending_down_rounded;
      default:
        return Icons.north_east_rounded;
    }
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

/// Looks a category id up in the seeded taxonomy.
///
/// Both lists are watched because a transaction row does not know whether the
/// id belongs to an income or an expense category.
String? _categoryName(WidgetRef ref, String categoryId) {
  final all = [
    ...?ref.watch(categoriesByTypeProvider('EXPENSE')).value,
    ...?ref.watch(categoriesByTypeProvider('INCOME')).value,
  ];
  return all.where((c) => c.categoryId == categoryId).firstOrNull?.name;
}

/// The category column's pill.
///
/// Tinted with the category's own accent rather than Material's default grey
/// chip, so one category is one colour here, in the dashboard breakdown and
/// on its budget card.
class _CategoryPill extends StatelessWidget {
  final String name;

  const _CategoryPill({required this.name});

  @override
  Widget build(BuildContext context) {
    final i = AppColors.accentIndexFor(name);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.categorySoft[i],
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppColors.categoryInk[i],
              fontWeight: FontWeight.w600,
            ),
      ),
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
        return Padding(
          padding: const EdgeInsets.fromLTRB(kGutter, 4, kGutter, 20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
              child: LayoutBuilder(
                builder: (context, c) {
                  final compact = c.maxWidth < _kTableMinWidth;
                  return TableCard(
                    header: compact ? null : const _RecurringTableHeader(),
                    child: ListView.separated(
                      padding: EdgeInsets.zero,
                      itemCount: rules.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        color: Theme.of(context).colorScheme.outline,
                      ),
                      itemBuilder: (context, i) =>
                          _RecurringRow(rule: rules[i], compact: compact),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Column geometry shared by [_RecurringTableHeader] and the rows below it.
const double _kNextRunCol = 96;
const double _kFrequencyCol = 140;
const double _kRuleAmountCol = 150;
const double _kRuleSwitchCol = 64;

class _RecurringTableHeader extends StatelessWidget {
  const _RecurringTableHeader();

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium;
    return Row(
      children: [
        SizedBox(width: _kNextRunCol, child: Text('Next run', style: style)),
        const SizedBox(width: 12),
        Expanded(child: Text('Rule', style: style)),
        SizedBox(width: _kFrequencyCol, child: Text('Repeats', style: style)),
        SizedBox(
          width: _kRuleAmountCol,
          child: Text('Amount', style: style, textAlign: TextAlign.end),
        ),
        SizedBox(
          width: _kRuleSwitchCol,
          child: Text('Active', style: style, textAlign: TextAlign.end),
        ),
      ],
    );
  }
}

class _RecurringRow extends ConsumerWidget {
  final dynamic rule; // RecurringTransactionsTableData

  /// Two lines instead of five columns, for a narrow window.
  final bool compact;

  const _RecurringRow({required this.rule, this.compact = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isIncome = rule.type == 'INCOME';
    final isInvestment = rule.type == 'INVESTMENT_CONTRIBUTION';
    final amountColor = isIncome
        ? AppColors.income
        : isInvestment
            ? AppColors.investment
            : AppColors.expense;

    final theme = Theme.of(context);
    final nextDate = fromIsoDate(rule.nextRunDate);
    final nextLabel = formatTableDate(nextDate);

    final nextCell = SizedBox(
      width: compact ? null : _kNextRunCol,
      child: Text(
        nextLabel,
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.onSurface.withOpacity(0.6),
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    final ruleCell = Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: amountColor.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(
            isIncome
                ? Icons.arrow_downward
                : isInvestment
                    ? Icons.trending_up
                    : Icons.arrow_upward,
            color: amountColor,
            size: 16,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            rule.description,
            style:
                theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    final freqCell = SizedBox(
      width: compact ? null : _kFrequencyCol,
      child: Align(
        alignment: Alignment.centerLeft,
        child: StatusBadge(_freqLabel(rule.frequency)),
      ),
    );

    final amountCell = SizedBox(
      width: compact ? null : _kRuleAmountCol,
      child: Text(
        formatRupiah(rule.amount),
        textAlign: TextAlign.end,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: amountColor,
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    final activeSwitch = Switch.adaptive(
      value: rule.isActive == 1,
      onChanged: (v) {},
    );

    return InkWell(
      onTap: () =>
          context.push('/transactions/recurring/edit/${rule.recurringId}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: compact
            ? Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ruleCell,
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            nextCell,
                            const SizedBox(width: 8),
                            Flexible(child: freqCell),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [amountCell, activeSwitch],
                  ),
                ],
              )
            : Row(
                children: [
                  nextCell,
                  const SizedBox(width: 12),
                  Expanded(child: ruleCell),
                  freqCell,
                  amountCell,
                  SizedBox(
                    width: _kRuleSwitchCol,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: activeSwitch,
                    ),
                  ),
                ],
              ),
      ),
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
    return Container(
      color: theme.scaffoldBackgroundColor,
      padding: const EdgeInsets.fromLTRB(kGutter, kGutter, kGutter, 0),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // The actions follow the tab: "New rule" belongs to Recurring
              // and would be the wrong verb on All Transactions. They sit up
              // here rather than in a floating button because the reference
              // puts every page's primary action beside its title — and a
              // FAB over a table covers the last row.
              AnimatedBuilder(
                animation: tabController,
                builder: (context, _) => PageHeader(
                  title: 'Transactions',
                  subtitle: 'A clear view of your everyday money.',
                  actions: tabController.index == 1
                      ? [
                          FilledButton.icon(
                            onPressed: () =>
                                context.push('/transactions/recurring/new'),
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('New rule'),
                          ),
                        ]
                      : [
                          OutlinedButton.icon(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const BatchEntryScreen(),
                              ),
                            ),
                            icon: const Icon(Icons.edit_calendar_outlined,
                                size: 18),
                            label: const Text('Batch entry'),
                          ),
                          FilledButton.icon(
                            onPressed: () => context.push('/transactions/new'),
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('New transaction'),
                          ),
                        ],
                ),
              ),
              const SizedBox(height: 14),
              TabBar(
                controller: tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: const [
                  Tab(text: 'All Transactions'),
                  Tab(text: 'Recurring'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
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
