import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/views/goal_progress_view.dart';
import '../../core/models/provider_types.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/period_calculator.dart';
import 'dashboard_customize_screen.dart';
import 'dashboard_layout.dart';
import 'dashboard_layout_providers.dart';
import 'dashboard_providers.dart';
import 'report_screen.dart';
import 'spending_allocation_section.dart';

// ── File-private helpers ─────────────────────────────────────────────────────

/// "YYYY-MM-DD" → "DD-MMM" (e.g. "2026-01-25" → "25-Jan").
String _shortDate(String isoDate) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final parts = isoDate.split('-');
  final day = int.parse(parts[2]);
  final month = int.parse(parts[1]);
  return '${day.toString().padLeft(2, '0')}-${months[month - 1]}';
}

/// "YYYY-MM-DD" → "DD-MMM-YYYY" (e.g. "25-Jan-2026").
String _fullDate(String isoDate) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final parts = isoDate.split('-');
  final day = int.parse(parts[2]);
  final month = int.parse(parts[1]);
  final year = parts[0];
  return '${day.toString().padLeft(2, '0')}-${months[month - 1]}-$year';
}

// ── Root screen ──────────────────────────────────────────────────────────────

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  String? _selectedPeriodCode;
  bool _isYearly = false;
  bool _includeCompletedGoals = false;
  int _selectedYear = DateTime.now().year;

  @override
  Widget build(BuildContext context) {
    final currentPeriodAsync = ref.watch(currentPeriodCodeProvider);

    return Scaffold(
      body: currentPeriodAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error loading period: $e')),
        data: (currentPeriod) {
          final period = _selectedPeriodCode ?? currentPeriod;
          return _DashboardBody(
            periodCode: period,
            isYearly: _isYearly,
            selectedYear: _selectedYear,
            includeCompletedGoals: _includeCompletedGoals,
            onPeriodChanged: (p) => setState(() => _selectedPeriodCode = p),
            onYearChanged: (y) => setState(() => _selectedYear = y),
            onIncludeCompletedChanged: (v) =>
                setState(() => _includeCompletedGoals = v),
            onToggleYearly: (v) => setState(() => _isYearly = v),
          );
        },
      ),
    );
  }
}

// ── Body ─────────────────────────────────────────────────────────────────────

class _DashboardBody extends ConsumerWidget {
  final String periodCode;
  final bool isYearly;
  final int selectedYear;
  final bool includeCompletedGoals;
  final ValueChanged<String> onPeriodChanged;
  final ValueChanged<int> onYearChanged;
  final ValueChanged<bool> onIncludeCompletedChanged;
  final ValueChanged<bool> onToggleYearly;

  const _DashboardBody({
    required this.periodCode,
    required this.isYearly,
    required this.selectedYear,
    required this.includeCompletedGoals,
    required this.onPeriodChanged,
    required this.onYearChanged,
    required this.onIncludeCompletedChanged,
    required this.onToggleYearly,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // `.value ?? defaults` rather than a spinner: the layout is one row of the
    // settings table and resolves in a frame or two, and flashing a loader
    // over the whole dashboard every time it rebuilds would be worse than
    // briefly showing the arrangement it shipped with.
    final stored =
        ref.watch(dashboardLayoutProvider).value ?? DashboardLayout.defaults();
    // A resize in progress stands in for the stored arrangement, so the whole
    // page reflows under the pointer instead of only the card being dragged.
    final layout = ref.watch(dashboardLayoutDragProvider) ?? stored;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 900) {
          return _buildWide(context, constraints, layout, ref);
        }
        return _buildNarrow(context, layout);
      },
    );
  }

  /// Opens the drag-and-drop editor.
  void _customize(BuildContext context) => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const DashboardCustomizeScreen(),
        ),
      );

  /// Builds one dashboard section.
  ///
  /// [fillHeight] is only ever true for a section whose spec says it can take
  /// a bounded height; everything else is handed to the caller at its natural
  /// height and wrapped in a scroll view by [_buildWide].
  Widget _sectionFor(DashboardWidgetId id, {bool fillHeight = false}) {
    switch (id) {
      case DashboardWidgetId.kpis:
        return _KpiSection(
          periodCode: periodCode,
          isYearly: isYearly,
          selectedYear: selectedYear,
        );
      case DashboardWidgetId.allocation:
        return SpendingAllocationSection(
          periodCode: periodCode,
          isYearly: isYearly,
          selectedYear: selectedYear,
        );
      case DashboardWidgetId.trend:
        return _TrendChartSection(
          periodCode: periodCode,
          isYearly: isYearly,
          selectedYear: selectedYear,
          fillHeight: fillHeight,
        );
      case DashboardWidgetId.expensesByCategory:
        return _ExpenseCategorySection(
          periodCode: periodCode,
          isYearly: isYearly,
          selectedYear: selectedYear,
          fillHeight: fillHeight,
        );
      case DashboardWidgetId.goals:
        return _GoalProgressSection(
          includeCompleted: includeCompletedGoals,
          onIncludeCompletedChanged: onIncludeCompletedChanged,
          fillHeight: fillHeight,
        );
      case DashboardWidgetId.recentExpenses:
        return _RecentExpensesSection(
          periodCode: periodCode,
          isYearly: isYearly,
          selectedYear: selectedYear,
          fillHeight: fillHeight,
        );
      case DashboardWidgetId.topExpenses:
        return _TopExpensesSection(
          periodCode: periodCode,
          isYearly: isYearly,
          selectedYear: selectedYear,
          fillHeight: fillHeight,
        );
      case DashboardWidgetId.investments:
        return _InvestmentSummarySection(fillHeight: fillHeight);
      case DashboardWidgetId.budget:
        return _BudgetOverviewSection(fillHeight: fillHeight);
    }
  }

  Widget _buildNarrow(BuildContext context, DashboardLayout layout) {
    final visible = layout.visibleSlots;
    return ListView(
      key: const Key('dashboard-narrow-scroll'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        LayoutBuilder(
          builder: (context, c) {
            final selector = isYearly
                ? _YearSelectorRow(
                    selectedYear: selectedYear,
                    onYearChanged: onYearChanged,
                  )
                : _PeriodSelectorRow(
                    periodCode: periodCode,
                    onPeriodChanged: onPeriodChanged,
                  );
            final toggle = SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Monthly')),
                ButtonSegment(value: true, label: Text('Yearly')),
              ],
              selected: {isYearly},
              onSelectionChanged: (s) => onToggleYearly(s.first),
              style: const ButtonStyle(visualDensity: VisualDensity.compact),
            );

            // On a phone the toggle leaves the period dropdown ~50px, below
            // its own minimum — so stack instead of squeezing.
            final customize = IconButton(
              key: const Key('dashboard-customize-button'),
              icon: const Icon(Icons.tune),
              tooltip: 'Customize dashboard',
              visualDensity: VisualDensity.compact,
              onPressed: () => _customize(context),
            );

            if (c.maxWidth < 460) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  selector,
                  const SizedBox(height: 10),
                  Row(children: [toggle, const Spacer(), customize]),
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: selector),
                const SizedBox(width: 12),
                toggle,
                customize,
              ],
            );
          },
        ),
        const SizedBox(height: 20),

        // One column, in the user's order. Width is ignored here: at this
        // size a third of the screen is not a usable card.
        for (var i = 0; i < visible.length; i++) ...[
          if (i > 0) SizedBox(height: visible[i - 1].spec.spanLocked ? 16 : 24),
          _sectionFor(visible[i].id),
        ],

        if (visible.isEmpty) _HiddenEverything(onCustomize: () => _customize(context)),
      ],
    );
  }

  /// Horizontal page padding, and the gap between cards in a band. Named
  /// because the width floor below has to subtract them to work out how much
  /// room a single grid cell actually gets.
  static const double _hPadding = 24;
  static const double _gap = 14;

  /// The narrowest a card may render at. Below roughly this, the lists start
  /// wrapping their amounts onto a second line and the charts lose their axis
  /// labels — it is the width the phone layout uses, so it is the width these
  /// cards are known to survive.
  static const double _minCardWidth = 360;

  /// Wide layout is a **scrolling page** of bands packed from [layout].
  ///
  /// It used to be a `Column` whose two content rows were `Expanded`, so each
  /// card got a slice of whatever height the window happened to have and had
  /// to scroll its own body inside it — on a laptop "Expenses by category"
  /// showed two of its six rows and the page as a whole could not be scrolled
  /// to see the rest. Bands fixed that; the layout then made which sections
  /// are in them, and how wide each one is, the user's call.
  Widget _buildWide(
    BuildContext context,
    BoxConstraints constraints,
    DashboardLayout layout,
    WidgetRef ref,
  ) {
    final theme = Theme.of(context);

    // ── Resizing from the page itself ──────────────────────────────────
    // Each preview replaces the whole layout rather than mutating a slot,
    // because a width change repacks the bands: widening one card can push
    // another onto the next row, and that has to be visible while dragging
    // rather than appearing when the pointer is released.
    // Each preview composes onto the one before it rather than onto the
    // layout this build closed over. Dragging the corner calls both within a
    // single pointer event, before any rebuild, so a preview built from the
    // build-time layout would discard whichever change was written first.
    DashboardLayout base() => ref.read(dashboardLayoutDragProvider) ?? layout;

    void previewSpan(DashboardWidgetId id, int span) {
      final next = base();
      ref.read(dashboardLayoutDragProvider.notifier).show(
            next.replace(
              next.slots.firstWhere((s) => s.id == id).copyWith(span: span),
            ),
          );
    }

    void previewHeight(List<DashboardWidgetId> ids, double height) {
      var next = base();
      // The row is the unit of height, so every member takes the new one.
      // See the note on _ResizeGrips.
      for (final id in ids) {
        next = next.replace(
          next.slots.firstWhere((s) => s.id == id).copyWith(height: height),
        );
      }
      ref.read(dashboardLayoutDragProvider.notifier).show(next);
    }

    void commitResize() {
      final pending = ref.read(dashboardLayoutDragProvider);
      if (pending == null) return;
      ref.read(dashboardLayoutDragProvider.notifier).show(null);
      ref.read(dashboardLayoutProvider.notifier).save(pending);
    }

    // Widths are stored in sixths of a row. The grid itself never changes —
    // what changes with the window is how narrow a card is allowed to get.
    //
    // A sixth of a 1100px window is 175px, which is not a readable card, so
    // the floor is derived from the actual cell width against a minimum card
    // width. That keeps one stored layout working at every size: a section set
    // to a sixth renders at a sixth on a wide monitor and at the floor on a
    // smaller one, so the relative widths the user chose survive instead of
    // being reshuffled by a breakpoint.
    const columns = DashboardLayout.maxSpan;
    final cell =
        (constraints.maxWidth - _hPadding * 2 - _gap * (columns - 1)) / columns;
    final minSpan = cell <= 0
        ? columns
        : (_minCardWidth / cell).ceil().clamp(1, columns);
    final viewport =
        constraints.hasBoundedHeight ? constraints.maxHeight : 900.0;

    /// A band is never shorter than what its tallest member asks for, but
    /// grows with the window so a tall monitor fills instead of leaving a dead
    /// strip under the last row. 850 is the viewport the minimums were chosen
    /// against, so anything taller scales up from there.
    double scaled(double minimum) => minimum * math.max(1.0, viewport / 850);

    Widget bandWidget(DashboardBand band) {
      // A section with no band height sizes itself, which only works across
      // the full width — so it gets the row to itself and no SizedBox.
      if (band.height == null) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(_hPadding, 0, _hPadding, _gap),
          child: _sectionFor(band.slots.single.id),
        );
      }

      // A height the user set is used as given; only shipped defaults stretch
      // to fill a tall window. See DashboardBand.hasExplicitHeight. The grips
      // start from this rather than from the stored number, so grabbing the
      // bottom edge of a default-height card does not jump by the scaling.
      final bandHeight =
          band.hasExplicitHeight ? band.height! : scaled(band.height!);

      final children = <Widget>[];
      var used = 0;
      for (final slot in band.slots) {
        if (children.isNotEmpty) children.add(const SizedBox(width: _gap));
        final cost = DashboardLayout.costOf(slot, columns, minSpan: minSpan);
        used += cost;
        final spec = slot.spec;
        final section = _sectionFor(slot.id, fillHeight: spec.fillsHeight);
        children.add(
          Expanded(
            flex: cost,
            child: _ResizeGrips(
              id: slot.id,
              cellWidth: cell,
              gap: _gap,
              span: slot.span.clamp(1, columns),
              minSpan: minSpan,
              maxSpan: columns,
              height: bandHeight,
              minHeight: spec.minHeight,
              maxHeight: spec.maxHeight,
              onSpan: (next) => previewSpan(slot.id, next),
              onHeight: (next) =>
                  previewHeight([for (final s in band.slots) s.id], next),
              onCommit: commitResize,
              child: spec.fillsHeight
                  ? section
                  : SingleChildScrollView(child: section),
            ),
          ),
        );
      }
      // Leave the unused columns empty rather than stretching the last card
      // over them: a section the user set to "Small" should stay small even
      // when nothing follows it.
      if (used < columns) {
        children
          ..add(const SizedBox(width: _gap))
          ..add(Spacer(flex: columns - used));
      }

      return Padding(
        padding: const EdgeInsets.fromLTRB(_hPadding, 0, _hPadding, _gap),
        child: SizedBox(
          height: bandHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      );
    }

    final bands = [
      for (final band in layout.bands(columns: columns, minSpan: minSpan))
        bandWidget(band),
    ];

    final selectorRow = isYearly
        ? _YearSelectorRow(
            selectedYear: selectedYear,
            onYearChanged: onYearChanged,
          )
        : _PeriodSelectorRow(
            periodCode: periodCode,
            onPeriodChanged: onPeriodChanged,
          );

    return ListView(
      key: const Key('dashboard-wide-scroll'),
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        // ── Page header ──────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Financial overview',
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'A clearer view of your financial life.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              OutlinedButton.icon(
                key: const Key('dashboard-customize-button'),
                onPressed: () => _customize(context),
                icon: const Icon(Icons.tune, size: 16),
                label: const Text('Customize'),
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ReportScreen(),
                  ),
                ),
                icon: const Icon(Icons.download_outlined, size: 16),
                label: const Text('Export report'),
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
        ),

        // ── Period / year selector + toggle ──────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
          child: Row(
            children: [
              Expanded(child: selectorRow),
              const SizedBox(width: 16),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Monthly')),
                  ButtonSegment(value: true, label: Text('Yearly')),
                ],
                selected: {isYearly},
                onSelectionChanged: (s) => onToggleYearly(s.first),
                style: const ButtonStyle(visualDensity: VisualDensity.compact),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ── Content bands, in the user's arrangement ─────────────────────
        ...bands,

        if (bands.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: _HiddenEverything(onCustomize: () => _customize(context)),
          ),
      ],
    );
  }
}

// ── Period selector ───────────────────────────────────────────────────────────

class _PeriodSelectorRow extends ConsumerWidget {
  final String periodCode;
  final ValueChanged<String> onPeriodChanged;

  const _PeriodSelectorRow({
    required this.periodCode,
    required this.onPeriodChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final periodsAsync = ref.watch(availablePeriodsProvider);
    final theme = Theme.of(context);

    return periodsAsync.when(
      loading: () => Chip(label: Text(periodCode)),
      error: (_, __) => Chip(label: Text(periodCode)),
      data: (periods) {
        // Ensure current period is always in the list (might not be persisted yet)
        final allPeriods = periods.any((p) => p.periodCode == periodCode)
            ? periods
            : [
                PeriodEntry(periodCode: periodCode, startDate: '', endDate: ''),
                ...periods,
              ];

        final selected = allPeriods.firstWhere(
          (p) => p.periodCode == periodCode,
          orElse: () =>
              PeriodEntry(periodCode: periodCode, startDate: '', endDate: ''),
        );

        final dateRange = selected.startDate.isNotEmpty
            ? '${_fullDate(selected.startDate)} – ${_fullDate(selected.endDate)}'
            : '';

        return Row(
          children: [
            DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: periodCode,
                isDense: true,
                items: allPeriods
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
                  color: theme.colorScheme.onSurface.withOpacity(0.35),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  dateRange,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.55),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

// ── Year selector ─────────────────────────────────────────────────────────────

class _YearSelectorRow extends ConsumerWidget {
  final int selectedYear;
  final ValueChanged<int> onYearChanged;

  const _YearSelectorRow({
    required this.selectedYear,
    required this.onYearChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final yearsAsync = ref.watch(availableFinancialYearsProvider);
    final theme = Theme.of(context);

    return yearsAsync.when(
      loading: () => Chip(label: Text(selectedYear.toString())),
      error: (_, __) => Chip(label: Text(selectedYear.toString())),
      data: (years) {
        final allYears = years.contains(selectedYear)
            ? years
            : [selectedYear, ...years];

        return Row(
          children: [
            DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: selectedYear,
                isDense: true,
                items: allYears
                    .map(
                      (y) => DropdownMenuItem(
                        value: y,
                        child: Text(
                          y.toString(),
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (y) {
                  if (y != null) onYearChanged(y);
                },
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '·',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.35),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Full year',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.55),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ── KPI section ───────────────────────────────────────────────────────────────

class _KpiSection extends ConsumerWidget {
  final String periodCode;
  final bool isYearly;
  final int selectedYear;

  const _KpiSection({
    required this.periodCode,
    required this.isYearly,
    required this.selectedYear,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kpisAsync = isYearly
        ? ref.watch(dashboardKpisForYearProvider(selectedYear))
        : ref.watch(dashboardKpisProvider(periodCode));
    final theme = Theme.of(context);

    return kpisAsync.when(
      loading: () => const SizedBox(
        height: 90,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Text(
        'Error: $e',
        style: TextStyle(color: theme.colorScheme.error),
      ),
      data: (kpis) => LayoutBuilder(
        builder: (ctx, constraints) {
          final cards = [
            _KpiCard(
              title: 'Income',
              value: formatRupiah(kpis.totalIncome),
              accentColor: AppColors.income,
              subtitle: 'Total income',
              icon: Icons.trending_up_rounded,
            ),
            _KpiCard(
              title: 'Expenses',
              value: formatRupiah(kpis.totalExpenses),
              accentColor: AppColors.expense,
              subtitle: 'Total expenses',
              icon: Icons.account_balance_wallet_outlined,
            ),
            _KpiCard(
              title: 'Savings',
              value: formatRupiah(kpis.totalSavings),
              accentColor: AppColors.investment,
              subtitle: 'Net savings',
              icon: Icons.savings_outlined,
            ),
            _KpiCard(
              title: 'Investments',
              value: formatRupiah(kpis.totalInvestment),
              accentColor: AppColors.chartPalette[4],
              subtitle: 'Current portfolio value',
              icon: Icons.bar_chart_rounded,
            ),
            _KpiCard(
              title: 'Net Worth',
              value: formatRupiah(kpis.netWorth),
              accentColor: theme.colorScheme.primary,
              subtitle: 'Assets minus liabilities',
              icon: Icons.eco_rounded,
            ),
          ];

          if (constraints.maxWidth >= 760) {
            return Row(
              children: [
                for (var i = 0; i < cards.length; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(child: cards[i]),
                ],
              ],
            );
          }

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < cards.length; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  SizedBox(width: 148, child: cards[i]),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final Color accentColor;
  final String subtitle;
  final IconData icon;

  const _KpiCard({
    required this.title,
    required this.value,
    required this.accentColor,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 16, color: accentColor),
                ),
                const Spacer(),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
                fontSize: 10,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Trend chart ───────────────────────────────────────────────────────────────

class _TrendChartSection extends ConsumerStatefulWidget {
  final String periodCode;
  final bool isYearly;
  final int selectedYear;

  /// Wide layout: the chart grows into the whole band. Narrow layout keeps a
  /// fixed chart height and lets the page scroll.
  final bool fillHeight;

  const _TrendChartSection({
    required this.periodCode,
    required this.isYearly,
    required this.selectedYear,
    this.fillHeight = false,
  });

  @override
  ConsumerState<_TrendChartSection> createState() => _TrendChartSectionState();
}

class _TrendChartSectionState extends ConsumerState<_TrendChartSection> {
  bool _showNetWorth = false;

  @override
  Widget build(BuildContext context) {
    final year = widget.isYearly
        ? widget.selectedYear
        : financialYearFromCode(widget.periodCode);

    final trendAsync = widget.isYearly
        ? ref.watch(trendDataForYearProvider(widget.selectedYear))
        : ref.watch(trendDataProvider(widget.periodCode));
    final nwAsync = ref.watch(netWorthTrendProvider(year));
    final theme = Theme.of(context);

    // A chart has no height of its own, so one has to be chosen — and in a
    // band the right choice is "all of it". A fixed 200 here was why dragging
    // Trend taller only moved the next section down: the band grew, the card
    // did not, and the difference showed up as a blank strip between them.
    Widget sized(Widget chart) => widget.fillHeight
        ? Expanded(child: chart)
        : SizedBox(height: 200, child: chart);

    // Not Expanded: these are handed straight to the card's Padding, which is
    // not a Flex. Centring is enough — the card already has the band's height.
    Widget placeholder(Widget child) => widget.fillHeight
        ? Center(child: child)
        : SizedBox(height: 220, child: Center(child: child));

    Widget nothingYet(String text) => Text(
          text,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
          ),
        );

    Widget plot(Widget chart, Widget legend) => Column(
          mainAxisSize:
              widget.fillHeight ? MainAxisSize.max : MainAxisSize.min,
          children: [
            sized(chart),
            const SizedBox(height: 10),
            legend,
          ],
        );

    final card = Card(
      key: const Key('dashboard-trend-card'),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 16, 16, 12),
        child: _showNetWorth
            ? nwAsync.when(
                loading: () => placeholder(const CircularProgressIndicator()),
                error: (e, _) => placeholder(Text('Error: $e')),
                data: (data) => data.isEmpty
                    ? placeholder(nothingYet('No data yet'))
                    : plot(
                        LineChart(_buildNwChartData(data, theme)),
                        _ChartLegend(
                          items: [
                            _LegendItem(
                              'Net Worth',
                              theme.colorScheme.primary,
                            ),
                          ],
                        ),
                      ),
              )
            : trendAsync.when(
                loading: () => placeholder(const CircularProgressIndicator()),
                error: (e, _) => placeholder(Text('Error: $e')),
                data: (data) => data.isEmpty
                    ? placeholder(
                        nothingYet('No trend data for this period'),
                      )
                    : plot(
                        BarChart(
                          _buildBarChartData(
                            data,
                            widget.isYearly ? '' : widget.periodCode,
                          ),
                        ),
                        const _ChartLegend(
                          items: [
                            _LegendItem('Income', AppColors.income),
                            _LegendItem('Expense', AppColors.expense),
                            _LegendItem('Savings', AppColors.investment),
                          ],
                        ),
                      ),
              ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, c) {
            final toggle = SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Cash Flow')),
                ButtonSegment(value: true, label: Text('Net Worth')),
              ],
              selected: {_showNetWorth},
              onSelectionChanged: (s) =>
                  setState(() => _showNetWorth = s.first),
              style: const ButtonStyle(
                visualDensity: VisualDensity.compact,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            );

            // At phone width the toggle alone is wider than the screen, so it
            // drops below the heading and scales down the last few pixels.
            if (c.maxWidth < 430) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionHeader(title: 'Trend'),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(fit: BoxFit.scaleDown, child: toggle),
                  ),
                ],
              );
            }
            return Row(
              children: [
                const Expanded(child: _SectionHeader(title: 'Trend')),
                toggle,
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        if (widget.fillHeight) Expanded(child: card) else card,
      ],
    );
  }

  LineChartData _buildNwChartData(
    List<NetWorthEntry> data,
    ThemeData theme,
  ) {
    final values = data.map((e) => e.netWorth / 1e6).toList();
    double minY = values.reduce((a, b) => a < b ? a : b);
    double maxY = values.reduce((a, b) => a > b ? a : b);
    final range = maxY - minY;
    minY = (minY - range * 0.15).floorToDouble();
    maxY = (maxY + range * 0.15).ceilToDouble();
    if (maxY <= minY) maxY = minY + 1;

    final color = theme.colorScheme.primary;

    // Without an explicit interval fl_chart picks a fractional step, so
    // val.toInt() truncates two calls onto the same index and every label is
    // drawn twice. Step the x axis so at most ~8 months are labelled.
    final xStep = (data.length / 8).ceil().clamp(1, data.length).toDouble();
    // Labels round to whole millions, so the step must be >= 1 or adjacent
    // labels render identical text on top of each other.
    final yStep =
        ((maxY - minY) / 4).ceilToDouble().clamp(1.0, double.infinity);

    return LineChartData(
      minY: minY,
      maxY: maxY,
      lineBarsData: [
        LineChartBarData(
          spots: data
              .asMap()
              .entries
              .map((e) => FlSpot(e.key.toDouble(), e.value.netWorth / 1e6))
              .toList(),
          isCurved: true,
          color: color,
          barWidth: 2.5,
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, pct, bar, idx) => FlDotCirclePainter(
              radius: 3,
              color: color,
              strokeWidth: 0,
            ),
          ),
          belowBarData: BarAreaData(
            show: true,
            color: color.withOpacity(0.08),
          ),
        ),
      ],
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 22,
            interval: xStep,
            getTitlesWidget: (val, meta) {
              if (val != val.roundToDouble()) return const SizedBox.shrink();
              final idx = val.toInt();
              if (idx < 0 || idx >= data.length) {
                return const SizedBox.shrink();
              }
              final month = data[idx].periodCode.split('-').first;
              return Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(month, style: const TextStyle(fontSize: 9)),
              );
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 44,
            interval: yStep,
            getTitlesWidget: (val, meta) => Text(
              '${val.toStringAsFixed(0)}jt',
              style: const TextStyle(fontSize: 9),
            ),
          ),
        ),
      ),
      gridData: const FlGridData(show: true, drawVerticalLine: false),
      borderData: FlBorderData(show: false),
    );
  }

  BarChartData _buildBarChartData(
    List<TrendEntry> data,
    String selectedPeriod,
  ) {
    double maxY = 1;
    for (final d in data) {
      final vals = [d.income, d.expense, (d.income - d.expense).abs()];
      for (final v in vals) {
        final m = v / 1e6;
        if (m > maxY) maxY = m;
      }
    }
    maxY = (maxY * 1.25).ceilToDouble();

    return BarChartData(
      maxY: maxY,
      barGroups: List.generate(data.length, (i) {
        final d = data[i];
        final isSelected = d.periodCode == selectedPeriod;
        final opacity = isSelected ? 1.0 : 0.45;
        final savings = d.income - d.expense;
        return BarChartGroupData(
          x: i,
          barsSpace: 2,
          barRods: [
            BarChartRodData(
              toY: d.income / 1e6,
              color: AppColors.income.withOpacity(opacity),
              width: 5,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(2)),
            ),
            BarChartRodData(
              toY: d.expense / 1e6,
              color: AppColors.expense.withOpacity(opacity),
              width: 5,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(2)),
            ),
            BarChartRodData(
              toY: savings > 0 ? savings / 1e6 : 0,
              color: AppColors.investment.withOpacity(opacity),
              width: 5,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(2)),
            ),
          ],
        );
      }),
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 22,
            getTitlesWidget: (val, meta) {
              final idx = val.toInt();
              if (idx < 0 || idx >= data.length) {
                return const SizedBox.shrink();
              }
              final code = data[idx].periodCode;
              final month = code.split('-')[0];
              return Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  month,
                  style: const TextStyle(fontSize: 9),
                ),
              );
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 36,
            interval: (maxY / 4).ceilToDouble().clamp(0.5, double.infinity),
            getTitlesWidget: (val, meta) => Text(
              '${val.toStringAsFixed(0)}jt',
              style: const TextStyle(fontSize: 9),
            ),
          ),
        ),
      ),
      gridData: const FlGridData(
        show: true,
        drawVerticalLine: false,
      ),
      borderData: FlBorderData(show: false),
      groupsSpace: 6,
    );
  }
}

class _LegendItem {
  final String label;
  final Color color;
  const _LegendItem(this.label, this.color);
}

class _ChartLegend extends StatelessWidget {
  final List<_LegendItem> items;
  const _ChartLegend({required this.items});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: items
          .map(
            (item) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: item.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(item.label, style: const TextStyle(fontSize: 11)),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

// ── Expense by category (list) ────────────────────────────────────────────────

class _ExpenseCategorySection extends ConsumerWidget {
  final String periodCode;
  final bool isYearly;
  final int selectedYear;

  /// Wide layout: keep the heading and the total pinned, scroll only the
  /// category rows. Narrow layout scrolls the whole page instead.
  final bool fillHeight;

  const _ExpenseCategorySection({
    required this.periodCode,
    required this.isYearly,
    required this.selectedYear,
    this.fillHeight = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dataAsync = isYearly
        ? ref.watch(expenseByCategoryForYearProvider(selectedYear))
        : ref.watch(expenseByCategoryProvider(periodCode));
    final theme = Theme.of(context);

    final card = Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: dataAsync.when(
              loading: () => const SizedBox(
                height: 140,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => Text('Error: $e'),
              data: (data) {
                if (data.isEmpty) {
                  return SizedBox(
                    height: 140,
                    child: Center(
                      child: Text(
                        'No expense data for this ${isYearly ? 'year' : 'period'}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.45),
                        ),
                      ),
                    ),
                  );
                }

                final sorted = [...data]
                  ..sort((a, b) => b.total.compareTo(a.total));
                final top = sorted.take(5).toList();
                final otherTotal =
                    sorted.skip(5).fold(0, (s, e) => s + e.total);
                final display = [
                  ...top,
                  if (otherTotal > 0)
                    CategoryExpense(
                      categoryId: '_other',
                      categoryName: 'Other',
                      total: otherTotal,
                    ),
                ];
                final grandTotal =
                    display.fold<int>(0, (s, e) => s + e.total);

                final rows = display.asMap().entries.map((entry) {
                      final cat = entry.value;
                      final i = entry.key;
                      final pct = grandTotal > 0
                          ? (100 * cat.total / grandTotal)
                          : 0.0;
                      final color = AppColors
                          .chartPalette[i % AppColors.chartPalette.length];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: color.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(7),
                                  ),
                                  child: Icon(
                                    _categoryIcon(cat.categoryName),
                                    size: 14,
                                    color: color,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    cat.categoryName,
                                    style: theme.textTheme.bodySmall,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  formatRupiah(cat.total),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                SizedBox(
                                  width: 32,
                                  child: Text(
                                    '${pct.toStringAsFixed(0)}%',
                                    textAlign: TextAlign.end,
                                    style: theme.textTheme.labelSmall
                                        ?.copyWith(
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.5),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(3),
                              child: LinearProgressIndicator(
                                value: (pct / 100).clamp(0.0, 1.0),
                                minHeight: 4,
                                backgroundColor: theme
                                    .colorScheme.surfaceContainerHighest,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(color),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize:
                      fillHeight ? MainAxisSize.max : MainAxisSize.min,
                  children: [
                    Text(
                      'Total expenses',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.5),
                      ),
                    ),
                    Text(
                      formatRupiah(grandTotal),
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 14),
                    if (fillHeight)
                      Expanded(
                        child: ListView(
                          key: const Key('dashboard-expense-category-list'),
                          padding: EdgeInsets.zero,
                          children: rows,
                        ),
                      )
                    else
                      ...rows,
                  ],
                );
              },
            ),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(title: 'Expenses by category'),
        const SizedBox(height: 12),
        if (fillHeight) Expanded(child: card) else card,
      ],
    );
  }

  IconData _categoryIcon(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('food') || lower.contains('dining') || lower.contains('makan')) {
      return Icons.restaurant_outlined;
    }
    if (lower.contains('transport') || lower.contains('travel') || lower.contains('commut')) {
      return Icons.directions_bus_outlined;
    }
    if (lower.contains('shop') || lower.contains('belanj')) {
      return Icons.shopping_bag_outlined;
    }
    if (lower.contains('hous') || lower.contains('rent') || lower.contains('sewa')) {
      return Icons.home_outlined;
    }
    if (lower.contains('util') || lower.contains('listrik') || lower.contains('electric')) {
      return Icons.bolt_outlined;
    }
    if (lower.contains('health') || lower.contains('medical') || lower.contains('sehat')) {
      return Icons.favorite_outline;
    }
    if (lower.contains('entertain') || lower.contains('fun')) {
      return Icons.movie_outlined;
    }
    if (lower.contains('edu') || lower.contains('school') || lower.contains('pendidik')) {
      return Icons.school_outlined;
    }
    return Icons.category_outlined;
  }
}

// ── Goal progress ─────────────────────────────────────────────────────────────

class _GoalProgressSection extends ConsumerWidget {
  final bool includeCompleted;
  final ValueChanged<bool> onIncludeCompletedChanged;

  /// Wide layout: keep the heading pinned and scroll only the goal rows, so a
  /// height the user dragged reaches the card instead of becoming empty space
  /// beneath it. Narrow layout shows the first few and scrolls the page.
  final bool fillHeight;

  const _GoalProgressSection({
    required this.includeCompleted,
    required this.onIncludeCompletedChanged,
    this.fillHeight = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalsAsync = ref.watch(
      dashboardGoalProgressProvider(includeCompleted: includeCompleted),
    );
    final theme = Theme.of(context);

    Widget frame(Widget child) => Card(
          key: const Key('dashboard-goals-card'),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: child,
        );

    Widget placeholder(Widget child) => frame(
          fillHeight
              ? Center(child: child)
              : Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(child: child),
                ),
        );

    final content = goalsAsync.when(
      loading: () => placeholder(const CircularProgressIndicator()),
      error: (e, _) => placeholder(Text('Error: $e')),
      data: (goals) {
        if (goals.isEmpty) {
          return placeholder(
            Text(
              includeCompleted ? 'No goals yet' : 'No in-progress goals',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
              ),
            ),
          );
        }

        // Filling the height means the list can scroll, so there is no reason
        // to cut it at five any more.
        final rows = [
          for (final g in fillHeight ? goals : goals.take(5))
            _GoalProgressCard(goal: g),
        ];

        return frame(
          Padding(
            padding: const EdgeInsets.all(14),
            child: fillHeight
                ? ListView(
                    key: const Key('dashboard-goal-progress-list'),
                    padding: EdgeInsets.zero,
                    children: rows,
                  )
                : Column(children: rows),
          ),
        );
      },
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(child: _SectionHeader(title: 'Goal progress')),
            TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'View all',
                style: TextStyle(
                  fontSize: 12,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(width: 4),
            GestureDetector(
              onTap: () => onIncludeCompletedChanged(!includeCompleted),
              child: Icon(
                includeCompleted
                    ? Icons.check_circle
                    : Icons.check_circle_outline,
                size: 18,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (fillHeight) Expanded(child: content) else content,
      ],
    );
  }
}

class _GoalProgressCard extends StatelessWidget {
  final GoalProgress goal;

  const _GoalProgressCard({required this.goal});

  static const _icons = [
    Icons.shield_outlined,
    Icons.beach_access_outlined,
    Icons.home_outlined,
    Icons.directions_car_outlined,
    Icons.school_outlined,
    Icons.savings_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final progressClamped = (goal.progressPct / 100).clamp(0.0, 1.0);
    final isCompleted = goal.status == 'COMPLETED';
    final barColor = isCompleted ? AppColors.success : primary;
    final iconIdx = goal.goalName.hashCode.abs() % _icons.length;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: barColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_icons[iconIdx], size: 18, color: barColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        goal.goalName,
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '${goal.progressPct.toStringAsFixed(0)}%',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: barColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${formatRupiah(goal.currentAmount)} / ${formatRupiah(goal.targetAmount)}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: progressClamped,
                    backgroundColor:
                        theme.colorScheme.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation<Color>(barColor),
                    minHeight: 5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Recent expenses ───────────────────────────────────────────────────────────

class _RecentExpensesSection extends ConsumerWidget {
  final String periodCode;
  final bool isYearly;
  final int selectedYear;

  /// Wide layout: keep the heading and the column titles pinned, scroll only
  /// the rows. Narrow layout scrolls the whole page instead.
  final bool fillHeight;

  const _RecentExpensesSection({
    required this.periodCode,
    required this.isYearly,
    required this.selectedYear,
    this.fillHeight = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expensesAsync = isYearly
        ? ref.watch(recentExpensesForYearProvider(selectedYear))
        : ref.watch(recentExpensesProvider(periodCode));
    final categoryMapAsync = ref.watch(categoryNameMapProvider);
    final theme = Theme.of(context);

    final header = Row(
      children: [
        const Expanded(child: _SectionHeader(title: 'Recent Expenses')),
        TextButton(
          onPressed: () => context.go('/transactions'),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            'View all',
            style: TextStyle(
              fontSize: 12,
              color: theme.colorScheme.primary,
            ),
          ),
        ),
      ],
    );

    final card = Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: expensesAsync.when(
            loading: () => const SizedBox(
              height: 80,
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Error: $e'),
            ),
            data: (expenses) {
              if (expenses.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      'No expenses in this ${isYearly ? 'year' : 'period'}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.45),
                      ),
                    ),
                  ),
                );
              }
              final categoryMap = categoryMapAsync.value ?? {};
              final rows = expenses.asMap().entries.map((entry) {
                    final tx = entry.value;
                    final catName = tx.categoryId != null
                        ? (categoryMap[tx.categoryId!] ?? tx.categoryId!)
                        : '';
                    final label = tx.description?.isNotEmpty == true
                        ? tx.description!
                        : catName.isNotEmpty
                            ? catName
                            : (tx.type.startsWith('INVESTMENT')
                                ? 'Investment'
                                : '—');
                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 5,
                                child: Row(
                                  children: [
                                    Container(
                                      width: 28,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme
                                            .surfaceContainerHighest,
                                        borderRadius:
                                            BorderRadius.circular(7),
                                      ),
                                      child: Icon(
                                        Icons.receipt_long_outlined,
                                        size: 14,
                                        color: theme.colorScheme.onSurface
                                            .withValues(alpha: 0.5),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        label,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                          fontWeight: FontWeight.w500,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: catName.isNotEmpty
                                    ? Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: theme.colorScheme.primary
                                              .withValues(alpha: 0.1),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          catName,
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                            color:
                                                theme.colorScheme.primary,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                              ),
                              Expanded(
                                flex: 3,
                                child: Text(
                                  _shortDate(tx.transactionDate),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: 0.5),
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 90,
                                child: Text(
                                  '−${formatRupiah(tx.amount)}',
                                  textAlign: TextAlign.end,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: AppColors.expense,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (entry.key < expenses.length - 1)
                          const Divider(
                            height: 1,
                            indent: 14,
                            endIndent: 14,
                          ),
                      ],
                    );
                  }).toList();

              return Column(
                mainAxisSize:
                    fillHeight ? MainAxisSize.max : MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
                    child: Row(
                      children: [
                        const Expanded(
                          flex: 5,
                          child: _TableHeader('Transaction'),
                        ),
                        const Expanded(
                          flex: 3,
                          child: _TableHeader('Category'),
                        ),
                        const Expanded(
                          flex: 3,
                          child: _TableHeader('Date'),
                        ),
                        const SizedBox(
                          width: 90,
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: _TableHeader('Amount'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  if (fillHeight)
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.zero,
                        children: rows,
                      ),
                    )
                  else
                    ...rows,
                ],
              );
            },
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        header,
        const SizedBox(height: 12),
        if (fillHeight) Expanded(child: card) else card,
      ],
    );
  }
}

// ── Top 10 expenses ───────────────────────────────────────────────────────────

class _TopExpensesSection extends ConsumerWidget {
  final String periodCode;
  final bool isYearly;
  final int selectedYear;

  /// Wide layout: fill the available height and scroll the list inside the
  /// card, so the section heading stays put. Narrow layout leaves this false
  /// and lets the whole page scroll instead.
  final bool fillHeight;

  const _TopExpensesSection({
    required this.periodCode,
    required this.isYearly,
    required this.selectedYear,
    this.fillHeight = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expensesAsync = isYearly
        ? ref.watch(topExpensesForYearProvider(selectedYear))
        : ref.watch(topExpensesProvider(periodCode));
    final categoryMapAsync = ref.watch(categoryNameMapProvider);
    final theme = Theme.of(context);

    final card = Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: expensesAsync.when(
            loading: () => const SizedBox(
              height: 80,
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Error: $e'),
            ),
            data: (expenses) {
              if (expenses.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      'No expenses in this ${isYearly ? 'year' : 'period'}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.45),
                      ),
                    ),
                  ),
                );
              }
              final categoryMap = categoryMapAsync.value ?? {};
              return ListView.separated(
                shrinkWrap: !fillHeight,
                physics: fillHeight
                    ? const AlwaysScrollableScrollPhysics()
                    : const NeverScrollableScrollPhysics(),
                itemCount: expenses.length,
                separatorBuilder: (_, __) => const Divider(
                  height: 1,
                  indent: 14,
                  endIndent: 14,
                ),
                itemBuilder: (context, i) {
                  final tx = expenses[i];
                  final catName = tx.categoryId != null
                      ? (categoryMap[tx.categoryId!] ?? tx.categoryId!)
                      : '';
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 28,
                          child: Text(
                            '#${i + 1}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface
                                  .withOpacity(0.4),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tx.description?.isNotEmpty == true
                                    ? tx.description!
                                    : catName.isNotEmpty
                                        ? catName
                                        : (tx.type.startsWith('INVESTMENT')
                                            ? 'Investment'
                                            : '—'),
                                style: theme.textTheme.bodyMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                _shortDate(tx.transactionDate),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurface
                                      .withOpacity(0.4),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          formatRupiah(tx.amount),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.expense,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(title: 'Top 10 Expenses'),
        const SizedBox(height: 12),
        if (fillHeight) Expanded(child: card) else card,
      ],
    );
  }
}

// ── Budget overview ───────────────────────────────────────────────────────────

class _BudgetOverviewSection extends ConsumerWidget {
  /// Wide layout: keep the heading pinned and scroll only the budget rows, so
  /// the height set for this section is the height the card gets.
  final bool fillHeight;

  const _BudgetOverviewSection({this.fillHeight = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgetsAsync = ref.watch(dashboardBudgetsProvider);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(child: _SectionHeader(title: 'Budget Overview')),
            TextButton(
              onPressed: () => context.go('/budget'),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'View all',
                style: TextStyle(fontSize: 12, color: theme.colorScheme.primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _fill(budgetsAsync.when(
          loading: () =>
              _card(const Center(child: CircularProgressIndicator())),
          error: (e, _) => _card(Text('Error: $e')),
          data: (budgets) {
            if (budgets.isEmpty) {
              return _card(
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    children: [
                      Icon(
                        Icons.pie_chart_outline,
                        color: theme.colorScheme.onSurface.withOpacity(0.3),
                      ),
                      const SizedBox(width: 12),
                      // Flexible, not bare: at phone width this sentence is
                      // ~290px wider than the card. It only ever showed on a
                      // desktop before, because the section sat below the
                      // fold on a phone and was never laid out — reordering
                      // the dashboard brought it into view.
                      Flexible(
                        child: Text(
                          'No budgets yet — tap Budget to add one.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color:
                                theme.colorScheme.onSurface.withOpacity(0.45),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                centre: false,
              );
            }
            final rows = [
              for (final b in budgets) _BudgetRow(budget: b),
            ];
            return _card(
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: fillHeight
                    ? ListView(
                        key: const Key('dashboard-budget-list'),
                        padding: EdgeInsets.zero,
                        children: rows,
                      )
                    : Column(children: rows),
              ),
              centre: false,
            );
          },
        )),
      ],
    );
  }

  /// The one card this section ever draws.
  ///
  /// [centre] puts a short message in the middle of a band instead of pinning
  /// it to the top, which only makes sense for something that is not already
  /// filling the height itself.
  Widget _card(Widget child, {bool centre = true}) => Card(
        key: const Key('dashboard-budget-card'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: centre && fillHeight ? Center(child: child) : child,
      );

  Widget _fill(Widget child) => fillHeight ? Expanded(child: child) : child;
}

class _BudgetRow extends StatelessWidget {
  final BudgetProgressItem budget;
  const _BudgetRow({required this.budget});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOver = budget.isOverBudget;
    final isWarning = !isOver && budget.progressRatio >= 0.8;
    final barColor = isOver
        ? AppColors.error
        : isWarning
            ? AppColors.warning
            : AppColors.income;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  budget.name,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                isOver
                    ? 'Over!'
                    : '${(budget.progressRatio * 100).toStringAsFixed(0)}%',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isOver ? AppColors.error : isWarning ? AppColors.warning : null,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: budget.progressRatio,
              minHeight: 5,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${formatRupiah(budget.spentAmount)} / ${formatRupiah(budget.targetAmount)}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Investment summary ────────────────────────────────────────────────────────

/// Portfolio split by instrument, with the money that built it.
///
/// Everything here comes from one all-time per-instrument query, so the donut,
/// the three totals and the goal split can never disagree. The header used to
/// carry a badge from `investmentKpisProvider` — the portfolio as of the period
/// end — which put one total directly above a different total of the same name.
class _InvestmentSummarySection extends ConsumerWidget {
  /// Wide layout: the totals and the goal split stay pinned while the
  /// instrument list takes the height that is left. Narrow layout sizes to its
  /// content and lets the page scroll.
  final bool fillHeight;

  const _InvestmentSummarySection({this.fillHeight = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(investmentSummaryProvider);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.5);

    Widget frame(Widget child) => Card(
          key: const Key('dashboard-investment-card'),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: child,
        );

    Widget placeholder(Widget child) => frame(
          fillHeight
              ? Center(child: child)
              : Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(child: child),
                ),
        );

    final content = summaryAsync.when(
      loading: () => placeholder(const CircularProgressIndicator()),
      error: (e, _) => placeholder(Text('Error: $e')),
      data: (rows) {
        final active = rows.where((r) => r.investedAmount > 0).toList()
          ..sort((a, b) => b.investedAmount.compareTo(a.investedAmount));
        if (active.isEmpty) {
          return placeholder(
            Text(
              rows.isEmpty ? 'No investments yet' : 'No active investments',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
              ),
            ),
          );
        }

        final invested = active.fold<int>(0, (s, r) => s + r.investedAmount);
        final contributed = active.fold<int>(0, (s, r) => s + r.contributions);
        final withdrawn = active.fold<int>(0, (s, r) => s + r.withdrawals);
        // goalLinked is a net figure, so a goal whose withdrawals exceed its
        // contributions would otherwise subtract from the earmark total.
        final earmarked = active
            .fold<int>(0, (s, r) => s + math.max(0, r.goalLinked))
            .clamp(0, invested);
        final earmarkPct = invested > 0 ? 100 * earmarked / invested : 0.0;

        Color colorAt(int i) =>
            AppColors.chartPalette[(i + 2) % AppColors.chartPalette.length];

        // ── The three figures behind the portfolio value ──────────────────
        // Rupiah amounts run long and these sit three-across in a card that
        // may be a third of the window, so each one scales down rather than
        // overflowing.
        Widget figure(String label, int value, Color color) => Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(color: muted),
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      formatRupiah(value),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
            );

        // ── The donut ─────────────────────────────────────────────────────
        // centerSpaceRadius + radius has to come to half the box, or fl_chart
        // draws the ring past the edge and it gets clipped.
        Widget donut(double diameter) {
          final hole = diameter * 0.23;
          return SizedBox(
            width: diameter,
            height: diameter,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    sections: [
                      for (var i = 0; i < active.length; i++)
                        PieChartSectionData(
                          value: active[i].investedAmount.toDouble(),
                          color: colorAt(i),
                          radius: diameter * 0.27,
                          title: '',
                        ),
                    ],
                    centerSpaceRadius: hole,
                    sectionsSpace: 2,
                  ),
                ),
                // The value is already the third figure above, so the middle
                // carries the one thing the donut cannot show: how many
                // instruments the slices stand for.
                SizedBox(
                  width: hole * 1.7,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${active.length}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            height: 1.0,
                          ),
                        ),
                        Text(
                          active.length == 1 ? 'holding' : 'holdings',
                          style:
                              theme.textTheme.labelSmall?.copyWith(color: muted),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        // ── One instrument ────────────────────────────────────────────────
        final instrumentRows = [
          for (var i = 0; i < active.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: colorAt(i),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          active[i].investmentName,
                          style: theme.textTheme.bodySmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      // A fixed budget for the amount and the share, so the
                      // name absorbs whatever is left instead of the row
                      // overflowing by the width of a nine-figure rupiah
                      // string. The amount scales down inside its share
                      // rather than being cut off — an ellipsised amount is
                      // worse than a small one.
                      SizedBox(
                        width: 112,
                        child: Row(
                          children: [
                            Expanded(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: Text(
                                  formatRupiah(active[i].investedAmount),
                                  style: theme.textTheme.bodySmall
                                      ?.copyWith(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            SizedBox(
                              width: 30,
                              child: Text(
                                '${(invested > 0 ? 100 * active[i].investedAmount / invested : 0.0).toStringAsFixed(0)}%',
                                textAlign: TextAlign.end,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: colorAt(i),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: (invested > 0
                              ? active[i].investedAmount / invested
                              : 0.0)
                          .clamp(0.0, 1.0),
                      minHeight: 4,
                      backgroundColor: theme.colorScheme.surfaceContainerHighest,
                      valueColor: AlwaysStoppedAnimation<Color>(colorAt(i)),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    [
                      active[i].investmentType,
                      // Only worth the line when money has actually come back
                      // out — otherwise contributions just restate the amount.
                      if (active[i].withdrawals > 0)
                        'in ${formatRupiah(active[i].contributions)}'
                            ' · out ${formatRupiah(active[i].withdrawals)}',
                    ].join('  ·  '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(color: muted),
                  ),
                ],
              ),
            ),
        ];

        final middle = LayoutBuilder(
          builder: (context, c) {
            // Below this the donut and the instrument names cannot both have
            // usable width — a phone card is about 330 wide, and a donut
            // beside the list would leave the names under 70px. So the donut
            // goes above the list instead of next to it.
            final stacked = c.maxWidth < 340;
            // Side by side, the donut takes the smaller of the room it is in,
            // so it grows on a card dragged taller instead of leaving the
            // extra height blank — but never past 180, where it starts
            // squeezing the list.
            final available = c.hasBoundedHeight ? c.maxHeight : 150.0;
            final diameter = stacked
                ? math.min(c.maxWidth * 0.5, 150.0).clamp(84.0, 150.0)
                : math.min(math.min(available, c.maxWidth * 0.34), 180.0)
                    .clamp(84.0, 180.0);

            final list = fillHeight
                ? ListView(
                    key: const Key('dashboard-investment-list'),
                    padding: EdgeInsets.zero,
                    children: instrumentRows,
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: instrumentRows,
                  );

            if (stacked) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize:
                    fillHeight ? MainAxisSize.max : MainAxisSize.min,
                children: [
                  Center(child: donut(diameter)),
                  const SizedBox(height: 12),
                  if (fillHeight) Expanded(child: list) else list,
                ],
              );
            }
            return Row(
              crossAxisAlignment: fillHeight
                  ? CrossAxisAlignment.stretch
                  : CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: diameter,
                  child: Center(child: donut(diameter)),
                ),
                const SizedBox(width: 14),
                Expanded(child: list),
              ],
            );
          },
        );

        final rule = Divider(
          height: 18,
          thickness: 1,
          color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
        );

        return frame(
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: fillHeight ? MainAxisSize.max : MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    figure('Contributed', contributed, AppColors.income),
                    figure(
                      'Withdrawn',
                      withdrawn,
                      withdrawn > 0 ? AppColors.expense : muted,
                    ),
                    figure('Net invested', invested, AppColors.investment),
                  ],
                ),
                rule,
                if (fillHeight) Expanded(child: middle) else middle,
                rule,
                // ── How much of the portfolio is already promised ─────────
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Earmarked for goals',
                        style:
                            theme.textTheme.labelSmall?.copyWith(color: muted),
                      ),
                    ),
                    Text(
                      '${formatRupiah(earmarked)} · '
                      '${earmarkPct.toStringAsFixed(0)}%',
                      style: theme.textTheme.labelSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: (earmarkPct / 100).clamp(0.0, 1.0),
                    minHeight: 5,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.investment,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${formatRupiah(invested - earmarked)} not assigned to a goal',
                  style: theme.textTheme.labelSmall?.copyWith(color: muted),
                ),
              ],
            ),
          ),
        );
      },
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(title: 'Investment portfolio'),
        const SizedBox(height: 12),
        if (fillHeight) Expanded(child: content) else content,
      ],
    );
  }
}

// ── Resize grips ─────────────────────────────────────────────────────────────

/// Drag-to-resize edges on a dashboard card.
///
/// Width and height are already per-section values the editor can set, so this
/// adds no model — it writes the same two numbers from a gesture instead of a
/// slider, which is what makes resizing on the page itself a small change.
///
/// Two things are worth knowing about the behaviour:
///
///   * **The bottom edge resizes the row, not the card.** Cards in a band are
///     stretched to a common height, so the height belongs to the row. A drag
///     that set only the dragged card's height would do nothing at all unless
///     that card happened to be the tallest in its band, which is the kind of
///     control that feels broken. So it sets every member of the band.
///   * **The grips exist only while the pointer is over the card.** Not just
///     hidden — not built. An invisible drag target along the bottom edge
///     would swallow the vertical drag that scrolls the page on a touch
///     screen, and a touch screen never sends the hover that creates them.
class _ResizeGrips extends StatefulWidget {
  final Widget child;

  /// Only so the three grips can be found by key.
  final DashboardWidgetId id;

  /// Width of one grid column in pixels, and the gap between cards, so a
  /// horizontal drag can be turned into whole columns.
  final double cellWidth;
  final double gap;

  /// The span this card is stored with, and the range a drag may reach. The
  /// floor is the window's, not 1: dragging is direct manipulation, so it
  /// offers the widths that this window can actually show.
  final int span;
  final int minSpan;
  final int maxSpan;

  /// The height of the band, and the range the dragged section allows.
  final double height;
  final double minHeight;
  final double maxHeight;

  final ValueChanged<int> onSpan;
  final ValueChanged<double> onHeight;

  /// Called once when the drag ends, to persist what the previews showed.
  final VoidCallback onCommit;

  const _ResizeGrips({
    required this.child,
    required this.id,
    required this.cellWidth,
    required this.gap,
    required this.span,
    required this.minSpan,
    required this.maxSpan,
    required this.height,
    required this.minHeight,
    required this.maxHeight,
    required this.onSpan,
    required this.onHeight,
    required this.onCommit,
  });

  @override
  State<_ResizeGrips> createState() => _ResizeGripsState();
}

class _ResizeGripsState extends State<_ResizeGrips> {
  /// How wide the invisible drag target along each edge is. Big enough to hit
  /// without aiming, small enough not to eat clicks meant for the card.
  static const double _hit = 10;

  bool _hovering = false;
  bool _draggingWidth = false;
  bool _draggingHeight = false;

  int _startSpan = 1;
  double _startHeight = 0;
  double _dx = 0;
  double _dy = 0;

  bool get _dragging => _draggingWidth || _draggingHeight;
  bool get _visible => _hovering || _dragging;

  void _beginWidth() {
    _startSpan = widget.span;
    _dx = 0;
    setState(() => _draggingWidth = true);
  }

  void _beginHeight() {
    _startHeight = widget.height;
    _dy = 0;
    setState(() => _draggingHeight = true);
  }

  void _updateWidth(double delta) {
    _dx += delta;
    // One column costs its own width plus the gap that follows it.
    final step = widget.cellWidth + widget.gap;
    if (step <= 0) return;
    final next = (_startSpan + (_dx / step).round())
        .clamp(widget.minSpan, widget.maxSpan);
    if (next != widget.span) widget.onSpan(next);
  }

  void _updateHeight(double delta) {
    _dy += delta;
    final raw = _startHeight + _dy;
    final snapped =
        (raw / DashboardLayout.heightStep).round() * DashboardLayout.heightStep;
    final next = snapped.clamp(widget.minHeight, widget.maxHeight);
    if (next != widget.height) widget.onHeight(next);
  }

  void _end() {
    final wasDragging = _dragging;
    setState(() {
      _draggingWidth = false;
      _draggingHeight = false;
    });
    if (wasDragging) widget.onCommit();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final accent = cs.primary;

    Widget pill({required bool vertical, required bool active}) => Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: vertical ? 4 : 30,
            height: vertical ? 30 : 4,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: active ? 0.9 : 0.35),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );

    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: Stack(
        children: [
          Positioned.fill(child: widget.child),
          if (_visible) ...[
            // ── Width: the right edge ───────────────────────────────────
            Positioned(
              top: 12,
              bottom: 12,
              right: 0,
              width: _hit,
              child: MouseRegion(
                cursor: SystemMouseCursors.resizeLeftRight,
                child: GestureDetector(
                  key: Key('resize-width-${widget.id.key}'),
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragStart: (_) => _beginWidth(),
                  onHorizontalDragUpdate: (d) => _updateWidth(d.delta.dx),
                  onHorizontalDragEnd: (_) => _end(),
                  onHorizontalDragCancel: _end,
                  child: pill(vertical: true, active: _draggingWidth),
                ),
              ),
            ),
            // ── Height: the bottom edge ─────────────────────────────────
            Positioned(
              left: 12,
              right: 12,
              bottom: 0,
              height: _hit,
              child: MouseRegion(
                cursor: SystemMouseCursors.resizeUpDown,
                child: GestureDetector(
                  key: Key('resize-height-${widget.id.key}'),
                  behavior: HitTestBehavior.opaque,
                  onVerticalDragStart: (_) => _beginHeight(),
                  onVerticalDragUpdate: (d) => _updateHeight(d.delta.dy),
                  onVerticalDragEnd: (_) => _end(),
                  onVerticalDragCancel: _end,
                  child: pill(vertical: false, active: _draggingHeight),
                ),
              ),
            ),
            // ── Both at once: the corner ────────────────────────────────
            Positioned(
              right: 0,
              bottom: 0,
              width: _hit + 6,
              height: _hit + 6,
              child: MouseRegion(
                cursor: SystemMouseCursors.resizeUpLeftDownRight,
                child: GestureDetector(
                  key: Key('resize-corner-${widget.id.key}'),
                  behavior: HitTestBehavior.opaque,
                  onPanStart: (_) {
                    _beginWidth();
                    _beginHeight();
                  },
                  onPanUpdate: (d) {
                    _updateWidth(d.delta.dx);
                    _updateHeight(d.delta.dy);
                  },
                  onPanEnd: (_) => _end(),
                  onPanCancel: _end,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Container(
                      decoration: BoxDecoration(
                        color: accent.withValues(
                          alpha: _draggingWidth && _draggingHeight ? 0.9 : 0.35,
                        ),
                        borderRadius: const BorderRadius.only(
                          bottomRight: Radius.circular(4),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
          // ── What the drag is currently setting ────────────────────────
          // A card resizes by a column or by 20px at a time, and the result
          // is not readable from the card itself mid-drag, so the number
          // being chosen is shown while it is being chosen.
          if (_dragging)
            Positioned(
              top: 6,
              right: 6,
              child: IgnorePointer(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    _draggingWidth && _draggingHeight
                        ? '${DashboardLayout.labelForSpan(widget.span)}'
                            ' · ${widget.height.round()} px'
                        : _draggingWidth
                            ? DashboardLayout.labelForSpan(widget.span)
                            : '${widget.height.round()} px',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: cs.onPrimary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Shared ────────────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) => Text(
        title,
        style: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.w600),
      );
}

class _TableHeader extends StatelessWidget {
  final String label;
  const _TableHeader(this.label);

  @override
  Widget build(BuildContext context) => Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.45),
              fontWeight: FontWeight.w600,
            ),
      );
}

/// Shown when every section has been switched off.
///
/// A blank page reads as a bug, and the only way back is the editor the user
/// just came from — so the way back is the whole message.
class _HiddenEverything extends StatelessWidget {
  final VoidCallback onCustomize;

  const _HiddenEverything({required this.onCustomize});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
        child: Column(
          children: [
            Icon(
              Icons.dashboard_customize_outlined,
              size: 34,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 12),
            Text(
              'Every section is hidden',
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'Switch some back on to see your dashboard again.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onCustomize,
              icon: const Icon(Icons.tune, size: 16),
              label: const Text('Customize dashboard'),
            ),
          ],
        ),
      ),
    );
  }
}
