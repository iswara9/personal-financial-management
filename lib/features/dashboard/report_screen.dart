import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/provider_types.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/file_saver.dart';
import '../../core/utils/period_calculator.dart';
import '../../providers/database_provider.dart';
import '../../providers/settings_provider.dart';
import '../budget/budget_providers.dart';
import '../transactions/transaction_providers.dart';
import 'dashboard_providers.dart';
import 'report_generator.dart';
import 'spending_allocation_providers.dart';

String _fullDate(String isoDate) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final parts = isoDate.split('-');
  if (parts.length < 3) return isoDate;
  final day = int.parse(parts[2]);
  final month = int.parse(parts[1]);
  return '${day.toString().padLeft(2, '0')}-${months[month - 1]}-${parts[0]}';
}

// ── Root screen ───────────────────────────────────────────────────────────────

class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key});

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  String? _selectedPeriodCode;
  bool _isYearly = false;
  int _selectedYear = DateTime.now().year;
  bool _includeSummary = true;
  bool _includeCategories = true;
  bool _includeTransactions = true;
  bool _includeInvestments = true;
  bool _includeGoals = true;
  bool _includeBudgets = true;
  bool _generating = false;

  @override
  Widget build(BuildContext context) {
    final periodsAsync = ref.watch(availablePeriodsProvider);
    // Use user selection if set; fall back to the first period already in cache
    // so the AppBar button is enabled as soon as data is available.
    final effectivePeriod = _selectedPeriodCode ??
        periodsAsync.value?.firstOrNull?.periodCode;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Generate Report'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              onPressed: (_generating || (!_isYearly && effectivePeriod == null))
                  ? null
                  : _generate,
              icon: _generating
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.picture_as_pdf_outlined, size: 18),
              label: Text(_generating ? 'Generating…' : 'Generate PDF'),
            ),
          ),
        ],
      ),
      body: periodsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (periods) {
          _selectedPeriodCode ??=
              periods.isNotEmpty ? periods.first.periodCode : null;
          final pc = _selectedPeriodCode;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: _PeriodBar(
                  periods: periods,
                  selectedPeriodCode: pc,
                  isYearly: _isYearly,
                  selectedYear: _selectedYear,
                  onPeriodChanged: (p) =>
                      setState(() => _selectedPeriodCode = p),
                  onYearChanged: (y) => setState(() => _selectedYear = y),
                  onViewToggled: (yearly) =>
                      setState(() => _isYearly = yearly),
                ),
              ),
              const SizedBox(height: 10),
              if (_isYearly)
                _KpiPreview(isYearly: true, selectedYear: _selectedYear)
              else if (pc != null)
                _KpiPreview(periodCode: pc),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Sections to include',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _SectionGrid(
                  includeSummary: _includeSummary,
                  includeCategories: _includeCategories,
                  includeGoals: _includeGoals,
                  includeBudgets: _includeBudgets,
                  includeInvestments: _includeInvestments,
                  includeTransactions: _includeTransactions,
                  onToggle: (section, value) => setState(() {
                    switch (section) {
                      case 0:
                        _includeSummary = value;
                      case 1:
                        _includeCategories = value;
                      case 2:
                        _includeGoals = value;
                      case 3:
                        _includeBudgets = value;
                      case 4:
                        _includeInvestments = value;
                      case 5:
                        _includeTransactions = value;
                    }
                  }),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _generate() async {
    final pc = _selectedPeriodCode ??
        ref.read(availablePeriodsProvider).value?.firstOrNull?.periodCode;
    if (!_isYearly && pc == null) return;
    final year = _selectedYear;
    setState(() => _generating = true);
    try {
      final db = ref.read(databaseProvider);

      final kpis = _isYearly
          ? await ref.read(dashboardKpisForYearProvider(year).future)
          : await ref.read(dashboardKpisProvider(pc!).future);
      final categories = _isYearly
          ? await ref.read(expenseByCategoryForYearProvider(year).future)
          : await ref.read(expenseByCategoryProvider(pc!).future);
      final transactions = _isYearly
          ? await ref.read(transactionsForYearProvider(year).future)
          : await ref.read(transactionsForPeriodProvider(pc!).future);
      final instruments = await ref.read(investmentSummaryProvider.future);
      final goals = await ref.read(
        dashboardGoalProgressProvider(includeCompleted: true).future,
      );
      final budgets = await ref.read(allBudgetProgressProvider.future);
      final allocation = _isYearly
          ? await ref.read(spendingAllocationForYearProvider(year).future)
          : await ref.read(spendingAllocationProvider(pc!).future);
      final settings = await ref.read(appSettingsProvider.future);
      final categoryNames = await ref.read(categoryNameMapProvider.future);
      final periods = await ref.read(availablePeriodsProvider.future);

      final subRows = await db.customSelect(
        'SELECT subcategory_id, name FROM subcategories WHERE is_active = 1',
      ).get();
      final subcategoryNames = <String, String>{
        for (final r in subRows)
          r.read<String>('subcategory_id'): r.read<String>('name'),
      };

      // Yearly spans every period in the financial year, so take the earliest
      // start and latest end rather than the calendar year — the cutoff day
      // means a year does not begin on 1 January.
      final String reportLabel;
      final String reportStart;
      final String reportEnd;
      if (_isYearly) {
        final inYear = periods
            .where((p) => financialYearFromCode(p.periodCode) == year)
            .toList()
          ..sort((a, b) => a.startDate.compareTo(b.startDate));
        reportLabel = 'FY $year';
        reportStart = inYear.isNotEmpty ? inYear.first.startDate : '$year-01-01';
        reportEnd = inYear.isNotEmpty ? inYear.last.endDate : '$year-12-31';
      } else {
        final period = periods.firstWhere(
          (p) => p.periodCode == pc,
          orElse: () =>
              PeriodEntry(periodCode: pc!, startDate: '', endDate: ''),
        );
        reportLabel = pc!;
        reportStart = period.startDate;
        reportEnd = period.endDate;
      }

      final now = DateTime.now();
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ];
      final generatedAt =
          '${now.day.toString().padLeft(2, '0')}-'
          '${months[now.month - 1]}-'
          '${now.year} '
          '${now.hour.toString().padLeft(2, '0')}:'
          '${now.minute.toString().padLeft(2, '0')}';

      final data = ReportData(
        periodLabel: reportLabel,
        periodStart: reportStart,
        periodEnd: reportEnd,
        generatedAt: generatedAt,
        income: kpis.totalIncome,
        expense: kpis.totalExpenses,
        savings: kpis.totalSavings,
        netWorth: kpis.netWorth,
        totalInvestment: kpis.totalInvestment,
        categories: categories,
        transactions: transactions,
        categoryNames: categoryNames,
        subcategoryNames: subcategoryNames,
        instruments: instruments,
        goals: goals,
        budgets: budgets,
        allocation: allocation,
        // The target bars only make sense when the user has opted into a
        // target at all — same rule the dashboard uses.
        allocationTarget: settings.showAllocationTarget
            ? (settings.targetNeeds, settings.targetWants, settings.targetInvest)
            : null,
      );

      final config = ReportConfig(
        includeSummary: _includeSummary,
        includeCategories: _includeCategories,
        includeTransactions: _includeTransactions,
        includeInvestments: _includeInvestments,
        includeGoals: _includeGoals,
        includeBudgets: _includeBudgets,
      );

      final pdfBytes = await ReportGenerator.generate(data, config);
      final fileSuffix = _isYearly ? '$year' : pc!;
      await saveFileAs('finlife_report_$fileSuffix.pdf', pdfBytes, ['pdf']);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Report saved successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error generating report: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }
}

// ── Period selector bar ───────────────────────────────────────────────────────

class _PeriodBar extends ConsumerWidget {
  final List<PeriodEntry> periods;
  final String? selectedPeriodCode;
  final bool isYearly;
  final int selectedYear;
  final ValueChanged<String> onPeriodChanged;
  final ValueChanged<int> onYearChanged;
  final ValueChanged<bool> onViewToggled;

  const _PeriodBar({
    required this.periods,
    required this.selectedPeriodCode,
    required this.isYearly,
    required this.selectedYear,
    required this.onPeriodChanged,
    required this.onYearChanged,
    required this.onViewToggled,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final pc = selectedPeriodCode;

    return Row(
      children: [
        Expanded(
          child: isYearly
              ? _yearSelector(context, ref, theme)
              : _periodSelector(context, theme, pc),
        ),
        const SizedBox(width: 8),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('Monthly')),
            ButtonSegment(value: true, label: Text('Yearly')),
          ],
          selected: {isYearly},
          onSelectionChanged: (s) => onViewToggled(s.first),
          style: const ButtonStyle(
            visualDensity: VisualDensity.compact,
          ),
        ),
      ],
    );
  }

  Widget _periodSelector(BuildContext context, ThemeData theme, String? pc) {
    if (pc == null || periods.isEmpty) return const SizedBox.shrink();

    final selected = periods.firstWhere(
      (p) => p.periodCode == pc,
      orElse: () => PeriodEntry(periodCode: pc, startDate: '', endDate: ''),
    );
    final dateRange = selected.startDate.isNotEmpty
        ? '${_fullDate(selected.startDate)} – ${_fullDate(selected.endDate)}'
        : '';

    return Row(
      children: [
        DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: pc,
            isDense: true,
            items: periods
                .map(
                  (p) => DropdownMenuItem(
                    value: p.periodCode,
                    child: Text(
                      p.periodCode,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) onPeriodChanged(v);
            },
          ),
        ),
        if (dateRange.isNotEmpty) ...[
          const SizedBox(width: 8),
          Text(
            '·',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.35),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              dateRange,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ],
    );
  }

  Widget _yearSelector(BuildContext context, WidgetRef ref, ThemeData theme) {
    final yearsAsync = ref.watch(availableFinancialYearsProvider);
    final years = yearsAsync.value ?? [selectedYear];
    final value = years.contains(selectedYear) ? selectedYear : years.first;

    return Row(
      children: [
        DropdownButtonHideUnderline(
          child: DropdownButton<int>(
            value: value,
            isDense: true,
            items: years
                .map(
                  (y) => DropdownMenuItem(
                    value: y,
                    child: Text(
                      '$y',
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) onYearChanged(v);
            },
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '·',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.35),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'Full year',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
          ),
        ),
      ],
    );
  }
}

// ── Live KPI preview strip ────────────────────────────────────────────────────

class _KpiPreview extends ConsumerWidget {
  final String? periodCode;
  final bool isYearly;
  final int selectedYear;

  const _KpiPreview({
    this.periodCode,
    this.isYearly = false,
    this.selectedYear = 0,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kpisAsync = isYearly
        ? ref.watch(dashboardKpisForYearProvider(selectedYear))
        : ref.watch(dashboardKpisProvider(periodCode!));
    return kpisAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: LinearProgressIndicator(),
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (kpis) => LayoutBuilder(
        builder: (context, constraints) {
          final cards = [
            _PreviewCard(
              label: 'Income',
              value: formatRupiah(kpis.totalIncome),
              accent: AppColors.income,
            ),
            _PreviewCard(
              label: 'Expense',
              value: formatRupiah(kpis.totalExpenses),
              accent: AppColors.expense,
            ),
            _PreviewCard(
              label: 'Savings',
              value: formatRupiah(kpis.totalSavings),
              accent: AppColors.investment,
            ),
            _PreviewCard(
              label: 'Net Worth',
              value: formatRupiah(kpis.netWorth),
              accent: AppColors.lightPrimaryText,
            ),
            _PreviewCard(
              label: 'Investment',
              value: formatRupiah(kpis.totalInvestment),
              accent: AppColors.warning,
            ),
          ];
          if (constraints.maxWidth >= 500) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                height: 72,
                child: Row(
                  children: [
                    for (var i = 0; i < cards.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(child: cards[i]),
                    ],
                  ],
                ),
              ),
            );
          }
          return SizedBox(
            height: 80,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              children: [
                for (var i = 0; i < cards.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  SizedBox(width: 130, child: cards[i]),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;

  const _PreviewCard({
    required this.label,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border(left: BorderSide(color: accent, width: 3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.55),
            ),
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            value,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: accent,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ── Section selection grid ────────────────────────────────────────────────────

class _SectionGrid extends StatelessWidget {
  final bool includeSummary;
  final bool includeCategories;
  final bool includeGoals;
  final bool includeBudgets;
  final bool includeInvestments;
  final bool includeTransactions;
  final void Function(int section, bool value) onToggle;

  const _SectionGrid({
    required this.includeSummary,
    required this.includeCategories,
    required this.includeGoals,
    required this.includeBudgets,
    required this.includeInvestments,
    required this.includeTransactions,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final sections = [
      (
        0,
        Icons.analytics_outlined,
        'Period Summary',
        'Income, expense, savings & net worth',
        AppColors.income,
        includeSummary,
      ),
      (
        1,
        Icons.pie_chart_outline,
        'Expense by Category',
        'Top spending categories with percentages',
        AppColors.expense,
        includeCategories,
      ),
      (
        2,
        Icons.flag_outlined,
        'Goal Progress',
        'Status & progress for all goals',
        AppColors.investment,
        includeGoals,
      ),
      (
        3,
        Icons.account_balance_outlined,
        'Budget vs Actual',
        'Budget realization per category',
        AppColors.warning,
        includeBudgets,
      ),
      (
        4,
        Icons.trending_up_outlined,
        'Investment Portfolio',
        'Portfolio breakdown by instrument',
        AppColors.lightPrimaryText,
        includeInvestments,
      ),
      (
        5,
        Icons.receipt_long_outlined,
        'Transaction List',
        'Full transaction history for the period',
        Theme.of(context).colorScheme.primary,
        includeTransactions,
      ),
    ];

    return GridView.extent(
      maxCrossAxisExtent: 400,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 3.2,
      children: sections
          .map(
            (s) => _SectionCard(
              icon: s.$2,
              title: s.$3,
              description: s.$4,
              accent: s.$5,
              value: s.$6,
              onChanged: (v) => onToggle(s.$1, v),
            ),
          )
          .toList(),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color accent;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SectionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.accent,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: value ? accent.withOpacity(0.35) : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accent.withOpacity(value ? 0.15 : 0.07),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: value ? accent : accent.withOpacity(0.45),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: value
                            ? theme.colorScheme.onSurface
                            : theme.colorScheme.onSurface.withOpacity(0.55),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      description,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color:
                            theme.colorScheme.onSurface.withOpacity(0.45),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Switch(
                value: value,
                onChanged: onChanged,
                activeColor: accent,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
