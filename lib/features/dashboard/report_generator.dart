import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/database/views/goal_progress_view.dart';
import '../../core/models/provider_types.dart';
import '../../core/utils/currency_formatter.dart';

// ── Data model ────────────────────────────────────────────────────────────────

class ReportData {
  final String periodLabel;
  final String periodStart;
  final String periodEnd;
  final String generatedAt;
  final int income;
  final int expense;
  final int savings;
  final int netWorth;
  final int totalInvestment;
  final List<CategoryExpense> categories;
  final List<TransactionItem> transactions;
  final Map<String, String> categoryNames;
  final Map<String, String> subcategoryNames;
  final List<InstrumentSummaryItem> instruments;
  final List<GoalProgress> goals;
  final List<BudgetProgressItem> budgets;

  /// How the period's money actually divided between needs, wants and
  /// investment, and the split the user is aiming for as whole percentages.
  /// Null when the figures are unavailable; the summary page then omits that
  /// row rather than inventing one.
  final SpendingAllocation? allocation;
  final (int needs, int wants, int invest)? allocationTarget;

  /// Yearly reports are labelled "FY 2026"; monthly ones carry the period
  /// code the rest of the app uses ("Dec-26").
  bool get isYearly => periodLabel.startsWith('FY ');

  /// The period written out for the cover, where there is room for words:
  /// "Dec-26" becomes "December 2026", "FY 2026" becomes "Financial year
  /// 2026". Anything else is printed as it came.
  String get periodTitle {
    if (isYearly) return 'Financial year ${periodLabel.substring(3)}';
    const months = {
      'Jan': 'January',
      'Feb': 'February',
      'Mar': 'March',
      'Apr': 'April',
      'May': 'May',
      'Jun': 'June',
      'Jul': 'July',
      'Aug': 'August',
      'Sep': 'September',
      'Oct': 'October',
      'Nov': 'November',
      'Dec': 'December',
    };
    final parts = periodLabel.split('-');
    if (parts.length != 2) return periodLabel;
    final month = months[parts[0]];
    final yy = int.tryParse(parts[1]);
    if (month == null || yy == null) return periodLabel;
    return '$month ${2000 + yy}';
  }

  /// Income kept rather than spent, as a fraction. Null when there was no
  /// income to divide by — a percentage of nothing says nothing.
  double? get savingsRate => income <= 0 ? null : savings / income;

  /// The five largest single expenses, biggest first.
  List<TransactionItem> get largestExpenses {
    final expenses = transactions.where((t) => t.type == 'EXPENSE').toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));
    return expenses.take(5).toList();
  }

  /// Recorded investment balance per instrument type, largest first.
  List<(String type, int amount)> get investmentByType {
    final totals = <String, int>{};
    for (final i in instruments) {
      totals[i.investmentType] =
          (totals[i.investmentType] ?? 0) + i.investedAmount;
    }
    final entries = totals.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return [for (final e in entries) (e.key, e.value)];
  }

  int get plannedBudget =>
      budgets.fold<int>(0, (sum, b) => sum + b.targetAmount);

  int get spentBudget => budgets.fold<int>(0, (sum, b) => sum + b.spentAmount);

  const ReportData({
    required this.periodLabel,
    required this.periodStart,
    required this.periodEnd,
    required this.generatedAt,
    required this.income,
    required this.expense,
    required this.savings,
    required this.netWorth,
    required this.totalInvestment,
    required this.categories,
    required this.transactions,
    required this.categoryNames,
    required this.subcategoryNames,
    required this.instruments,
    required this.goals,
    required this.budgets,
    this.allocation,
    this.allocationTarget,
  });
}

class ReportConfig {
  final bool includeSummary;
  final bool includeCategories;
  final bool includeTransactions;
  final bool includeInvestments;
  final bool includeGoals;
  final bool includeBudgets;

  const ReportConfig({
    this.includeSummary = true,
    this.includeCategories = true,
    this.includeTransactions = true,
    this.includeInvestments = true,
    this.includeGoals = true,
    this.includeBudgets = true,
  });
}

// ── Generator ─────────────────────────────────────────────────────────────────

class ReportGenerator {
  // ── The palette, taken from the app's own light theme so the report and the
  // screen look like one product ────────────────────────────────────────────
  static const _paper = PdfColor.fromInt(0xFFFDF9F7);
  static const _card = PdfColor.fromInt(0xFFFFFFFF);
  static const _blush = PdfColor.fromInt(0xFFFCEFF4);
  static const _ink = PdfColor.fromInt(0xFF3E0F2B);
  static const _accent = PdfColor.fromInt(0xFFD6417E);
  static const _muted = PdfColor.fromInt(0xFF6E5B66);
  static const _hairline = PdfColor.fromInt(0xFFF0E6EA);
  static const _track = PdfColor.fromInt(0xFFEDE7EA);

  /// Categorical colours for the donut and the allocation bars, in order.
  static const _series = [
    PdfColor.fromInt(0xFFE8739F),
    PdfColor.fromInt(0xFFF4A9C4),
    PdfColor.fromInt(0xFFD9A441),
    PdfColor.fromInt(0xFFB9A6D9),
    PdfColor.fromInt(0xFFD9D2D5),
  ];

  /// Playfair Display, for headings and figures — the same face the app uses.
  ///
  /// Set before any page is built. PDF's built-in Helvetica is a WinAnsi font
  /// with no glyph for an en dash, an em dash or a curly quote, so without a
  /// real embedded face those characters silently vanish from the output —
  /// including any the user typed into a description or a note.
  static late pw.Font _display;

  static const _primary = PdfColors.blue900;
  static const _incomeColor = PdfColors.green800;
  static const _expenseColor = PdfColors.red800;
  static const _headerBg = PdfColor(0.098, 0.325, 0.627); // blue800
  static const _altRow = PdfColors.grey100;

  static Future<pw.Font> _loadFont(String asset) async =>
      pw.Font.ttf(await rootBundle.load(asset));

  static Future<Uint8List> generate(
    ReportData data,
    ReportConfig config,
  ) async {
    final body = await _loadFont('assets/fonts/Inter-Regular.ttf');
    final bodyBold = await _loadFont('assets/fonts/Inter-SemiBold.ttf');
    _display = await _loadFont('assets/fonts/PlayfairDisplay-SemiBold.ttf');

    final theme = pw.ThemeData.withFont(
      base: body,
      bold: bodyBold,
      italic: body,
      boldItalic: bodyBold,
    );
    final pageTheme = pw.PageTheme(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(36, 36, 36, 46),
      theme: theme,
      buildBackground: (ctx) => pw.FullPage(
        ignoreMargins: true,
        child: pw.Container(color: _paper),
      ),
    );

    final doc = pw.Document(theme: theme);

    // The summary answers "how was this month?" on its own, and it is laid out
    // to fill exactly one page. It is a single Page rather than part of the
    // MultiPage below so it can never spill a stray card onto page two.
    doc.addPage(
      pw.Page(
        pageTheme: pageTheme,
        build: (ctx) => pw.Stack(
          fit: pw.StackFit.expand,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: _summaryPage(data),
            ),
            // Anchored rather than placed after the cards, so the footer sits
            // on the baseline whatever the cards above it measure.
            pw.Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _pageFooter(ctx),
            ),
          ],
        ),
      ),
    );

    // Everything after the summary is the detail behind those figures. With
    // every section switched off the report is the summary page alone, rather
    // than a blank second page.
    final hasDetail = config.includeSummary ||
        config.includeCategories ||
        config.includeGoals ||
        config.includeBudgets ||
        config.includeInvestments ||
        config.includeTransactions;
    if (hasDetail) {
      doc.addPage(
        pw.MultiPage(
          pageTheme: pageTheme,
          header: (ctx) => _pageHeader(ctx, data),
          footer: (ctx) => _pageFooter(ctx),
          build: (ctx) => [
            if (config.includeSummary) ..._summarySection(data),
            if (config.includeCategories) ..._categoriesSection(data),
            if (config.includeGoals) ..._goalsSection(data),
            if (config.includeBudgets) ..._budgetsSection(data),
            if (config.includeInvestments) ..._investmentsSection(data),
            // ── Detail table last ────────────────────────────────────────
            if (config.includeTransactions) ..._transactionsSection(data),
          ],
        ),
      );
    }
    return doc.save();
  }

  // ── Summary page ───────────────────────────────────────────────────────────

  /// The report opens on one page that answers "how was this month?" at a
  /// glance. Everything after it is the detail behind these figures.
  ///
  /// There is deliberately no name on it. The app keeps no profile, and a
  /// report of your own finances does not need to tell you who you are.
  static List<pw.Widget> _summaryPage(ReportData data) => [
        _coverMasthead(data),
        pw.SizedBox(height: 12),
        _netWorthHero(data),
        pw.SizedBox(height: 8),
        _kpiStrip(data),
        pw.SizedBox(height: 5),
        pw.Text(
          'Savings = income minus expenses. Investment amounts are recorded '
          'balances, not returns.',
          style: pw.TextStyle(
            fontSize: 7,
            color: _muted,
            fontStyle: pw.FontStyle.italic,
          ),
          textAlign: pw.TextAlign.center,
        ),
        pw.SizedBox(height: 8),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(child: _whereMoneyWent(data)),
            pw.SizedBox(width: 10),
            pw.Expanded(child: _budgetOverview(data)),
          ],
        ),
        pw.SizedBox(height: 6),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(child: _largestExpenses(data)),
            pw.SizedBox(width: 10),
            pw.Expanded(child: _investmentAllocation(data)),
          ],
        ),
        pw.SizedBox(height: 6),
        _goalsStrip(data),
      ];

  static pw.Widget _coverMasthead(ReportData data) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'FinLife',
                    style: pw.TextStyle(
                      font: _display,
                      fontSize: 22,
                      color: _ink,
                    ),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    'A calmer way\nto manage money',
                    style: const pw.TextStyle(fontSize: 7.5, color: _muted),
                  ),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    data.isYearly ? 'ANNUAL REPORT' : 'MONTHLY REPORT',
                    style: const pw.TextStyle(
                      fontSize: 8,
                      letterSpacing: 2,
                      color: _muted,
                    ),
                  ),
                  pw.SizedBox(height: 3),
                  pw.Text(
                    data.periodTitle,
                    style: pw.TextStyle(
                      font: _display,
                      fontSize: 13,
                      color: _ink,
                    ),
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 12),
          pw.Text(
            data.isYearly
                ? 'Your year in perspective'
                : 'Your month in perspective',
            style: pw.TextStyle(font: _display, fontSize: 26, color: _ink),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            '${_longDate(data.periodStart)} – ${_longDate(data.periodEnd)}',
            style: const pw.TextStyle(fontSize: 10, color: _muted),
          ),
        ],
      );

  static pw.Widget _netWorthHero(ReportData data) {
    final rate = data.savingsRate;
    return pw.Container(
      padding: const pw.EdgeInsets.all(14),
      decoration: pw.BoxDecoration(
        color: _blush,
        borderRadius: pw.BorderRadius.circular(10),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Expanded(
            flex: 3,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Net worth',
                  style:
                      pw.TextStyle(font: _display, fontSize: 13, color: _ink),
                ),
                pw.SizedBox(height: 2),
                pw.Text(
                  formatRupiah(data.netWorth),
                  style:
                      pw.TextStyle(font: _display, fontSize: 28, color: _ink),
                ),
                pw.SizedBox(height: 2),
                pw.Text(
                  'Everything you own minus everything you owe.',
                  style: const pw.TextStyle(fontSize: 8, color: _muted),
                ),
              ],
            ),
          ),
          if (rate != null) ...[
            pw.Container(width: 1, height: 44, color: PdfColors.white),
            pw.SizedBox(width: 14),
            pw.Expanded(
              flex: 2,
              child: pw.RichText(
                text: pw.TextSpan(
                  style: const pw.TextStyle(fontSize: 11, color: _ink),
                  children: [
                    const pw.TextSpan(text: 'You kept '),
                    pw.TextSpan(
                      text: _percent(rate),
                      style: pw.TextStyle(
                        fontSize: 13,
                        color: _accent,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    const pw.TextSpan(text: ' of your income this period.'),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  static pw.Widget _kpiStrip(ReportData data) => pw.Row(
        children: [
          _kpiTile('Income', data.income),
          _kpiTile('Expenses', data.expense),
          _kpiTile('Savings', data.savings),
          _kpiTile('Recorded investments', data.totalInvestment, last: true),
        ],
      );

  static pw.Widget _kpiTile(String label, int value, {bool last = false}) =>
      pw.Expanded(
        child: pw.Container(
          margin: pw.EdgeInsets.only(right: last ? 0 : 8),
          padding: const pw.EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          decoration: pw.BoxDecoration(
            color: _card,
            border: pw.Border.all(color: _hairline),
            borderRadius: pw.BorderRadius.circular(8),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(label,
                  style: const pw.TextStyle(fontSize: 7.5, color: _muted)),
              pw.SizedBox(height: 3),
              pw.Text(
                formatRupiah(value),
                style: pw.TextStyle(font: _display, fontSize: 12, color: _ink),
              ),
            ],
          ),
        ),
      );

  /// A card with the house heading style. [height] fixes two side-by-side
  /// cards to the same height; without it a Row stretches the shorter one and
  /// its contents float.
  static pw.Widget _panel(
    String title,
    String subtitle,
    List<pw.Widget> children, {
    double? height,
  }) =>
      pw.Container(
        height: height,
        padding: const pw.EdgeInsets.all(12),
        decoration: pw.BoxDecoration(
          color: _card,
          border: pw.Border.all(color: _hairline),
          borderRadius: pw.BorderRadius.circular(8),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              title,
              style: pw.TextStyle(font: _display, fontSize: 13, color: _ink),
            ),
            pw.SizedBox(height: 1),
            pw.Text(subtitle,
                style: const pw.TextStyle(fontSize: 7.5, color: _muted)),
            pw.SizedBox(height: 8),
            ...children,
          ],
        ),
      );

  static pw.Widget _whereMoneyWent(ReportData data) {
    final top = data.categories.take(5).toList();
    final total = data.expense;
    if (top.isEmpty) {
      return _panel(
          'Where your money went',
          'Your expenses this month.',
          [
            pw.Text('No expenses recorded.',
                style: const pw.TextStyle(fontSize: 8, color: _muted)),
          ],
          height: 158);
    }

    return _panel(
      'Where your money went',
      'Your expenses this month, by category.',
      [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            // No legend on the datasets: PieGrid shrinks its radius while a
            // dataset's laid-out box overflows the grid, and the legend counts
            // towards that box. It bottoms out at 20 — under the inner radius,
            // which collapses the ring to a line. The categories are listed
            // beside the chart instead.
            pw.SizedBox(
              width: 90,
              height: 90,
              child: pw.Chart(
                grid: pw.PieGrid(),
                datasets: [
                  for (var i = 0; i < top.length; i++)
                    pw.PieDataSet(
                      value: top[i].total.toDouble(),
                      color: _series[i % _series.length],
                      innerRadius: 24,
                      borderColor: _card,
                      borderWidth: 1.5,
                    ),
                ],
              ),
            ),
            pw.SizedBox(width: 10),
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < top.length; i++)
                    pw.Padding(
                      padding: const pw.EdgeInsets.only(bottom: 4),
                      child: pw.Row(
                        children: [
                          pw.Container(
                            width: 6,
                            height: 6,
                            decoration: pw.BoxDecoration(
                              color: _series[i % _series.length],
                              shape: pw.BoxShape.circle,
                            ),
                          ),
                          pw.SizedBox(width: 5),
                          pw.Expanded(
                            child: pw.Text(
                              top[i].categoryName,
                              style:
                                  const pw.TextStyle(fontSize: 8, color: _ink),
                              maxLines: 1,
                            ),
                          ),
                          pw.Text(
                            formatRupiah(top[i].total),
                            style: const pw.TextStyle(fontSize: 8, color: _ink),
                          ),
                          pw.SizedBox(width: 6),
                          pw.SizedBox(
                            width: 24,
                            child: pw.Text(
                              total > 0
                                  ? '${(top[i].total * 100 / total).round()}%'
                                  : '—',
                              style: const pw.TextStyle(
                                  fontSize: 8, color: _muted),
                              textAlign: pw.TextAlign.right,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
      height: 158,
    );
  }

  static pw.Widget _budgetOverview(ReportData data) {
    final planned = data.plannedBudget;
    final spent = data.spentBudget;
    final left = planned - spent;
    final ratio = planned > 0 ? (spent / planned).clamp(0.0, 1.0) : 0.0;
    final alloc = data.allocation;
    final target = data.allocationTarget;

    return _panel(
      'Budget overview',
      planned > 0
          ? (left >= 0
              ? 'You have ${formatRupiah(left)} left to spend.'
              : 'You are ${formatRupiah(-left)} over budget.')
          : 'No budgets set for this period.',
      [
        if (planned > 0) ...[
          pw.Row(
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(formatRupiah(planned),
                        style: pw.TextStyle(
                            font: _display, fontSize: 13, color: _ink)),
                    pw.Text('Planned budget',
                        style:
                            const pw.TextStyle(fontSize: 7.5, color: _muted)),
                  ],
                ),
              ),
              pw.Container(width: 1, height: 24, color: _hairline),
              pw.SizedBox(width: 10),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(formatRupiah(spent),
                        style: pw.TextStyle(
                            font: _display, fontSize: 13, color: _ink)),
                    pw.Text('Spent so far',
                        style:
                            const pw.TextStyle(fontSize: 7.5, color: _muted)),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 8),
          pw.Row(
            children: [
              pw.Expanded(child: _bar(ratio, _series[2])),
              pw.SizedBox(width: 6),
              pw.Text('${(ratio * 100).round()}%',
                  style: const pw.TextStyle(fontSize: 8, color: _ink)),
            ],
          ),
          pw.SizedBox(height: 10),
        ],
        if (alloc != null) ...[
          pw.Text('Needs · Wants · Invest',
              style: pw.TextStyle(font: _display, fontSize: 10, color: _ink)),
          pw.SizedBox(height: 5),
          // needsPct and friends are whole percentages (0–100), as is
          // GoalProgress.progressPct. _allocationRow works in fractions.
          _allocationRow('Actual', alloc.needsPct / 100, alloc.wantsPct / 100,
              alloc.investedPct / 100),
          if (target != null)
            _allocationRow(
                'Target', target.$1 / 100, target.$2 / 100, target.$3 / 100),
        ],
      ],
      height: 158,
    );
  }

  static pw.Widget _allocationRow(
    String label,
    double needs,
    double wants,
    double invest,
  ) {
    pw.Widget seg(double v, PdfColor c) => v <= 0
        ? pw.SizedBox()
        : pw.Expanded(flex: (v * 1000).round(), child: pw.Container(color: c));
    final rest = (1 - needs - wants - invest).clamp(0.0, 1.0);

    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Row(
        children: [
          pw.SizedBox(
            width: 34,
            child: pw.Text(label,
                style: const pw.TextStyle(fontSize: 7.5, color: _muted)),
          ),
          pw.Expanded(
            child: pw.Container(
              height: 9,
              decoration: pw.BoxDecoration(
                color: _track,
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Row(children: [
                seg(needs, _series[0]),
                seg(wants, _series[1]),
                seg(invest, _series[2]),
                seg(rest, _track),
              ]),
            ),
          ),
          pw.SizedBox(width: 6),
          pw.Text(
            '${(needs * 100).round()}%  ${(wants * 100).round()}%  '
            '${(invest * 100).round()}%',
            style: const pw.TextStyle(fontSize: 7.5, color: _muted),
          ),
        ],
      ),
    );
  }

  static pw.Widget _bar(double ratio, PdfColor color) => pw.Container(
        height: 9,
        decoration: pw.BoxDecoration(
          color: _track,
          borderRadius: pw.BorderRadius.circular(4),
        ),
        child: pw.Row(children: [
          pw.Expanded(
            flex: (ratio * 1000).round().clamp(0, 1000),
            child: pw.Container(
              decoration: pw.BoxDecoration(
                color: color,
                borderRadius: pw.BorderRadius.circular(4),
              ),
            ),
          ),
          pw.Expanded(
            flex: ((1 - ratio) * 1000).round().clamp(0, 1000),
            child: pw.SizedBox(),
          ),
        ]),
      );

  static pw.Widget _largestExpenses(ReportData data) {
    final rows = data.largestExpenses;
    return _panel(
      'Largest expenses',
      'Five largest individual transactions.',
      [
        if (rows.isEmpty)
          pw.Text('No expenses recorded.',
              style: const pw.TextStyle(fontSize: 8, color: _muted))
        else
          for (var i = 0; i < rows.length; i++)
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(vertical: 3),
              decoration: pw.BoxDecoration(
                border: pw.Border(
                  bottom: pw.BorderSide(
                    color: i == rows.length - 1 ? _card : _hairline,
                  ),
                ),
              ),
              child: pw.Row(
                children: [
                  pw.SizedBox(
                    width: 14,
                    child: pw.Text('${i + 1}',
                        style: const pw.TextStyle(fontSize: 8, color: _muted)),
                  ),
                  pw.Expanded(
                    child: pw.Text(
                      rows[i].description?.trim().isNotEmpty == true
                          ? rows[i].description!
                          : _categoryDisplay(rows[i], data.categoryNames,
                              data.subcategoryNames),
                      style: const pw.TextStyle(fontSize: 8, color: _ink),
                      maxLines: 1,
                    ),
                  ),
                  pw.Text(formatRupiah(rows[i].amount),
                      style: const pw.TextStyle(fontSize: 8, color: _ink)),
                ],
              ),
            ),
      ],
      height: 144,
    );
  }

  static pw.Widget _investmentAllocation(ReportData data) {
    final byType = data.investmentByType;
    final total = byType.fold<int>(0, (sum, e) => sum + e.$2);

    return _panel(
      'Investment allocation',
      'Your recorded investment balance, by type.',
      [
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 10),
          decoration: pw.BoxDecoration(
            color: _blush,
            borderRadius: pw.BorderRadius.circular(6),
          ),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Text(formatRupiah(total),
                  style:
                      pw.TextStyle(font: _display, fontSize: 14, color: _ink)),
              pw.SizedBox(width: 8),
              pw.Expanded(
                child: pw.Text('Total recorded investments',
                    style: const pw.TextStyle(fontSize: 7.5, color: _muted)),
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 6),
        if (byType.isEmpty)
          pw.Text('No investments recorded.',
              style: const pw.TextStyle(fontSize: 8, color: _muted))
        else
          for (var i = 0; i < byType.take(3).length; i++)
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 4),
              child: pw.Row(
                children: [
                  pw.SizedBox(
                    width: 56,
                    child: pw.Text(byType[i].$1,
                        style: const pw.TextStyle(fontSize: 8, color: _ink),
                        maxLines: 1),
                  ),
                  pw.Expanded(
                    child: _bar(
                      total > 0 ? byType[i].$2 / total : 0,
                      _series[i % _series.length],
                    ),
                  ),
                  pw.SizedBox(width: 6),
                  pw.SizedBox(
                    width: 24,
                    child: pw.Text(
                      total > 0
                          ? '${(byType[i].$2 * 100 / total).round()}%'
                          : '—',
                      style: const pw.TextStyle(fontSize: 8, color: _muted),
                      textAlign: pw.TextAlign.right,
                    ),
                  ),
                  pw.SizedBox(
                    width: 66,
                    child: pw.Text(formatRupiah(byType[i].$2),
                        style: const pw.TextStyle(fontSize: 8, color: _ink),
                        textAlign: pw.TextAlign.right),
                  ),
                ],
              ),
            ),
      ],
      height: 144,
    );
  }

  static pw.Widget _goalsStrip(ReportData data) {
    final goals = data.goals.take(3).toList();
    return _panel(
      'Progress towards your goals',
      "Your savings goals and what you've achieved so far.",
      [
        if (goals.isEmpty)
          pw.Text('No goals in progress.',
              style: const pw.TextStyle(fontSize: 8, color: _muted))
        else
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < goals.length; i++) ...[
                if (i > 0) pw.SizedBox(width: 12),
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(goals[i].goalName,
                          style: pw.TextStyle(
                              font: _display, fontSize: 10, color: _ink),
                          maxLines: 1),
                      pw.Text(
                        '${goals[i].progressPct.round()}%',
                        style: pw.TextStyle(
                            fontSize: 10,
                            color: _accent,
                            fontWeight: pw.FontWeight.bold),
                      ),
                      pw.SizedBox(height: 4),
                      _bar((goals[i].progressPct / 100).clamp(0.0, 1.0),
                          _series[2]),
                      pw.SizedBox(height: 3),
                      pw.Text(
                        '${formatRupiah(goals[i].linkedBalance)} / '
                        '${formatRupiah(goals[i].targetAmount)}',
                        style: const pw.TextStyle(fontSize: 7.5, color: _muted),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        pw.SizedBox(height: 6),
        pw.Text(
          'Goal amounts reflect your recorded progress; they are not added to '
          'net worth.',
          style: const pw.TextStyle(fontSize: 7, color: _muted),
        ),
      ],
      // No pinned height: this card is last on the page and has no sibling to
      // line up with, so it takes exactly the room its footnote needs.
    );
  }

  static String _percent(double v) =>
      '${(v * 100).toStringAsFixed(1).replaceAll('.', ',')}%';

  static String _longDate(String iso) {
    final d = DateTime.tryParse(iso);
    if (d == null) return iso;
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  // ── Page chrome ─────────────────────────────────────────────────────────────

  /// A quiet running head on the detail pages. The summary page carries its
  /// own masthead, so it gets none.
  static pw.Widget _pageHeader(pw.Context ctx, ReportData data) {
    if (ctx.pageNumber == 1) return pw.SizedBox();
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 10),
      padding: const pw.EdgeInsets.only(bottom: 5),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: _hairline)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          pw.Text(
            'FinLife',
            style: pw.TextStyle(font: _display, fontSize: 11, color: _ink),
          ),
          pw.Text(
            data.periodStart.isEmpty
                ? data.periodLabel
                : '${data.periodLabel}  ·  ${_longDate(data.periodStart)} – '
                    '${_longDate(data.periodEnd)}',
            style: const pw.TextStyle(fontSize: 7.5, color: _muted),
          ),
        ],
      ),
    );
  }

  static pw.Widget _pageFooter(pw.Context ctx) => pw.Container(
        margin: const pw.EdgeInsets.only(top: 8),
        padding: const pw.EdgeInsets.only(top: 5),
        decoration: const pw.BoxDecoration(
          border: pw.Border(top: pw.BorderSide(color: _hairline)),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'FinLife  ·  Personal financial report',
              style: const pw.TextStyle(fontSize: 7.5, color: _muted),
            ),
            pw.Text(
              'Private & confidential',
              style: const pw.TextStyle(fontSize: 7.5, color: _muted),
            ),
            pw.Text(
              ctx.pageNumber.toString().padLeft(2, '0'),
              style: const pw.TextStyle(fontSize: 7.5, color: _muted),
            ),
          ],
        ),
      );

  // ── Section title ────────────────────────────────────────────────────────────

  static pw.Widget _sectionTitle(String title) => pw.Container(
        margin: const pw.EdgeInsets.only(top: 20, bottom: 6),
        padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: const pw.BoxDecoration(
          color: _primary,
          borderRadius: pw.BorderRadius.all(pw.Radius.circular(3)),
        ),
        child: pw.Text(
          title,
          style: pw.TextStyle(
            color: PdfColors.white,
            fontWeight: pw.FontWeight.bold,
            fontSize: 10,
          ),
        ),
      );

  // ── Summary ──────────────────────────────────────────────────────────────────

  static List<pw.Widget> _summarySection(ReportData data) {
    final savings = data.savings;
    return [
      _sectionTitle('Period Summary'),
      pw.SizedBox(height: 4),
      pw.Row(
        children: [
          _kpiBox('Total Income', formatRupiah(data.income), _incomeColor),
          pw.SizedBox(width: 6),
          _kpiBox('Total Expenses', formatRupiah(data.expense), _expenseColor),
          pw.SizedBox(width: 6),
          _kpiBox(
            'Net Savings',
            formatRupiah(savings),
            savings >= 0 ? _incomeColor : _expenseColor,
          ),
          pw.SizedBox(width: 6),
          _kpiBox('Net Worth', formatRupiah(data.netWorth), _primary),
        ],
      ),
    ];
  }

  static pw.Widget _kpiBox(String label, String value, PdfColor color) =>
      pw.Expanded(
        child: pw.Container(
          padding: const pw.EdgeInsets.all(8),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: color, width: 0.8),
            borderRadius: const pw.BorderRadius.all(pw.Radius.circular(3)),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                label,
                style:
                    const pw.TextStyle(fontSize: 7, color: PdfColors.grey700),
              ),
              pw.SizedBox(height: 3),
              pw.Text(
                value,
                style: pw.TextStyle(
                  fontSize: 9,
                  fontWeight: pw.FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      );

  // ── Categories ───────────────────────────────────────────────────────────────

  static List<pw.Widget> _categoriesSection(ReportData data) {
    if (data.categories.isEmpty) return [];
    final total = data.categories.fold<int>(0, (s, c) => s + c.total);
    return [
      _sectionTitle('Expense by Category'),
      pw.SizedBox(height: 4),
      pw.TableHelper.fromTextArray(
        headers: ['Category', 'Amount', '% of Total'],
        data: data.categories
            .map((c) => [
                  c.categoryName,
                  formatRupiah(c.total),
                  total > 0
                      ? '${(100 * c.total / total).toStringAsFixed(1)}%'
                      : '0%',
                ])
            .toList(),
        headerStyle: pw.TextStyle(
          fontWeight: pw.FontWeight.bold,
          fontSize: 9,
          color: PdfColors.white,
        ),
        headerDecoration: const pw.BoxDecoration(color: _headerBg),
        cellStyle: const pw.TextStyle(fontSize: 9),
        cellAlignments: const {
          0: pw.Alignment.centerLeft,
          1: pw.Alignment.centerRight,
          2: pw.Alignment.center,
        },
        rowDecoration: const pw.BoxDecoration(color: PdfColors.white),
        oddRowDecoration: const pw.BoxDecoration(color: _altRow),
        border: const pw.TableBorder(
          horizontalInside: pw.BorderSide(color: PdfColors.grey300, width: 0.5),
        ),
      ),
    ];
  }

  // ── Transactions ─────────────────────────────────────────────────────────────

  static List<pw.Widget> _transactionsSection(ReportData data) {
    if (data.transactions.isEmpty) return [];
    final truncated = data.transactions.take(100).toList();
    final titleSuffix = data.transactions.length > 100
        ? ' (first 100 of ${data.transactions.length})'
        : '';
    return [
      _sectionTitle('Transactions$titleSuffix'),
      pw.SizedBox(height: 4),
      pw.TableHelper.fromTextArray(
        headers: ['Date', 'Type', 'Category', 'Description', 'Amount (Rp)'],
        data: truncated
            .map((t) => [
                  _shortDate(t.transactionDate),
                  _typeLabel(t.type),
                  _categoryDisplay(
                    t,
                    data.categoryNames,
                    data.subcategoryNames,
                  ),
                  t.description ?? '—',
                  formatRupiah(t.amount),
                ])
            .toList(),
        headerStyle: pw.TextStyle(
          fontWeight: pw.FontWeight.bold,
          fontSize: 8,
          color: PdfColors.white,
        ),
        headerDecoration: const pw.BoxDecoration(color: _headerBg),
        cellStyle: const pw.TextStyle(fontSize: 8),
        cellAlignments: const {
          0: pw.Alignment.center,
          1: pw.Alignment.center,
          2: pw.Alignment.centerLeft,
          3: pw.Alignment.centerLeft,
          4: pw.Alignment.centerRight,
        },
        rowDecoration: const pw.BoxDecoration(color: PdfColors.white),
        oddRowDecoration: const pw.BoxDecoration(color: _altRow),
        border: const pw.TableBorder(
          horizontalInside: pw.BorderSide(color: PdfColors.grey300, width: 0.5),
        ),
      ),
    ];
  }

  // ── Investments ──────────────────────────────────────────────────────────────

  static List<pw.Widget> _investmentsSection(ReportData data) {
    if (data.instruments.isEmpty) return [];
    return [
      _sectionTitle('Investment Portfolio'),
      pw.SizedBox(height: 4),
      pw.TableHelper.fromTextArray(
        headers: [
          'Instrument',
          'Type',
          'Contributions',
          'Withdrawals',
          'Net Invested',
        ],
        data: data.instruments
            .map((i) => [
                  i.investmentName,
                  i.investmentType,
                  formatRupiah(i.contributions),
                  formatRupiah(i.withdrawals),
                  formatRupiah(i.investedAmount),
                ])
            .toList(),
        headerStyle: pw.TextStyle(
          fontWeight: pw.FontWeight.bold,
          fontSize: 9,
          color: PdfColors.white,
        ),
        headerDecoration: const pw.BoxDecoration(color: _headerBg),
        cellStyle: const pw.TextStyle(fontSize: 9),
        cellAlignments: const {
          0: pw.Alignment.centerLeft,
          1: pw.Alignment.center,
          2: pw.Alignment.centerRight,
          3: pw.Alignment.centerRight,
          4: pw.Alignment.centerRight,
        },
        rowDecoration: const pw.BoxDecoration(color: PdfColors.white),
        oddRowDecoration: const pw.BoxDecoration(color: _altRow),
        border: const pw.TableBorder(
          horizontalInside: pw.BorderSide(color: PdfColors.grey300, width: 0.5),
        ),
      ),
    ];
  }

  // ── Goals ────────────────────────────────────────────────────────────────────

  static List<pw.Widget> _goalsSection(ReportData data) {
    if (data.goals.isEmpty) return [];
    return [
      _sectionTitle('Goal Progress'),
      pw.SizedBox(height: 4),
      pw.TableHelper.fromTextArray(
        headers: ['Goal', 'Target', 'Saved', 'Progress', 'Status'],
        data: data.goals
            .map((g) => [
                  g.goalName,
                  formatRupiah(g.targetAmount),
                  formatRupiah(g.currentAmount),
                  '${g.progressPct.toStringAsFixed(1)}%',
                  _statusLabel(g.status),
                ])
            .toList(),
        headerStyle: pw.TextStyle(
          fontWeight: pw.FontWeight.bold,
          fontSize: 9,
          color: PdfColors.white,
        ),
        headerDecoration: const pw.BoxDecoration(color: _headerBg),
        cellStyle: const pw.TextStyle(fontSize: 9),
        cellAlignments: const {
          0: pw.Alignment.centerLeft,
          1: pw.Alignment.centerRight,
          2: pw.Alignment.centerRight,
          3: pw.Alignment.center,
          4: pw.Alignment.center,
        },
        rowDecoration: const pw.BoxDecoration(color: PdfColors.white),
        oddRowDecoration: const pw.BoxDecoration(color: _altRow),
        border: const pw.TableBorder(
          horizontalInside: pw.BorderSide(color: PdfColors.grey300, width: 0.5),
        ),
      ),
    ];
  }

  // ── Budgets ──────────────────────────────────────────────────────────────────

  static List<pw.Widget> _budgetsSection(ReportData data) {
    if (data.budgets.isEmpty) return [];
    return [
      _sectionTitle('Budget vs Actual'),
      pw.SizedBox(height: 4),
      pw.TableHelper.fromTextArray(
        headers: [
          'Budget',
          'Category',
          'Period',
          'Target',
          'Spent',
          'Remaining',
          '%',
        ],
        data: data.budgets
            .map((b) => [
                  b.name,
                  b.categoryName ?? '—',
                  b.periodType,
                  formatRupiah(b.targetAmount),
                  formatRupiah(b.spentAmount),
                  b.isOverBudget
                      ? '-${formatRupiah(b.spentAmount - b.targetAmount)}'
                      : formatRupiah(b.remaining),
                  '${(b.progressRatio * 100).toStringAsFixed(1)}%',
                ])
            .toList(),
        headerStyle: pw.TextStyle(
          fontWeight: pw.FontWeight.bold,
          fontSize: 8,
          color: PdfColors.white,
        ),
        headerDecoration: const pw.BoxDecoration(color: _headerBg),
        cellStyle: const pw.TextStyle(fontSize: 8),
        cellAlignments: const {
          0: pw.Alignment.centerLeft,
          1: pw.Alignment.centerLeft,
          2: pw.Alignment.center,
          3: pw.Alignment.centerRight,
          4: pw.Alignment.centerRight,
          5: pw.Alignment.centerRight,
          6: pw.Alignment.center,
        },
        rowDecoration: const pw.BoxDecoration(color: PdfColors.white),
        oddRowDecoration: const pw.BoxDecoration(color: _altRow),
        border: const pw.TableBorder(
          horizontalInside: pw.BorderSide(color: PdfColors.grey300, width: 0.5),
        ),
      ),
    ];
  }

  // ── Helpers ──────────────────────────────────────────────────────────────────

  static String _shortDate(String isoDate) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final parts = isoDate.split('-');
    if (parts.length < 3) return isoDate;
    final month = int.tryParse(parts[1]);
    if (month == null || month < 1 || month > 12) return isoDate;
    return '${parts[2]}-${months[month - 1]}';
  }

  static String _typeLabel(String type) => switch (type) {
        'INCOME' => 'Income',
        'EXPENSE' => 'Expense',
        'INVESTMENT_CONTRIBUTION' => 'Inv. In',
        'INVESTMENT_WITHDRAWAL' => 'Inv. Out',
        _ => type,
      };

  static String _categoryDisplay(
    TransactionItem tx,
    Map<String, String> catNames,
    Map<String, String> subNames,
  ) {
    if (tx.type.startsWith('INVESTMENT')) return 'Investment';
    final cat = catNames[tx.categoryId] ?? '';
    final sub = subNames[tx.subcategoryId] ?? '';
    if (sub.isNotEmpty && cat.isNotEmpty) return '$cat > $sub';
    if (cat.isNotEmpty) return cat;
    return '—';
  }

  static String _statusLabel(String status) => switch (status) {
        'IN_PROGRESS' => 'In Progress',
        'COMPLETED' => 'Completed',
        'CANCELLED' => 'Cancelled',
        _ => status,
      };
}
