import 'dart:typed_data';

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
  static const _primary = PdfColors.blue900;
  static const _incomeColor = PdfColors.green800;
  static const _expenseColor = PdfColors.red800;
  static const _headerBg = PdfColor(0.098, 0.325, 0.627); // blue800
  static const _altRow = PdfColors.grey100;

  static Future<Uint8List> generate(
    ReportData data,
    ReportConfig config,
  ) async {
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(36, 72, 36, 52),
        header: (ctx) => _pageHeader(data),
        footer: (ctx) => _pageFooter(ctx),
        build: (ctx) => [
          // ── Summary sections first ───────────────────────────────────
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
    return doc.save();
  }

  // ── Page chrome ─────────────────────────────────────────────────────────────

  static pw.Widget _pageHeader(ReportData data) => pw.Container(
        margin: const pw.EdgeInsets.only(bottom: 8),
        padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 2),
        decoration: const pw.BoxDecoration(
          border: pw.Border(
            bottom: pw.BorderSide(color: _primary, width: 1.5),
          ),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'FinLife Financial Report',
              style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: _primary,
              ),
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(
                  'Period: ${data.periodLabel}',
                  style: const pw.TextStyle(
                    fontSize: 8,
                    color: PdfColors.grey700,
                  ),
                ),
                if (data.periodStart.isNotEmpty)
                  pw.Text(
                    '${data.periodStart} - ${data.periodEnd}',
                    style: const pw.TextStyle(
                      fontSize: 8,
                      color: PdfColors.grey700,
                    ),
                  ),
                pw.Text(
                  'Generated: ${data.generatedAt}',
                  style: const pw.TextStyle(
                    fontSize: 8,
                    color: PdfColors.grey700,
                  ),
                ),
              ],
            ),
          ],
        ),
      );

  static pw.Widget _pageFooter(pw.Context ctx) => pw.Container(
        margin: const pw.EdgeInsets.only(top: 6),
        padding: const pw.EdgeInsets.only(top: 4),
        decoration: const pw.BoxDecoration(
          border: pw.Border(
            top: pw.BorderSide(color: PdfColors.grey400, width: 0.5),
          ),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'FinLife – Personal Finance',
              style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey500),
            ),
            pw.Text(
              'Page ${ctx.pageNumber} of ${ctx.pagesCount}',
              style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey500),
            ),
          ],
        ),
      );

  // ── Section title ────────────────────────────────────────────────────────────

  static pw.Widget _sectionTitle(String title) => pw.Container(
        margin: const pw.EdgeInsets.only(top: 20, bottom: 6),
        padding:
            const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: pw.BoxDecoration(
          color: _primary,
          borderRadius:
              const pw.BorderRadius.all(pw.Radius.circular(3)),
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
            borderRadius:
                const pw.BorderRadius.all(pw.Radius.circular(3)),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                label,
                style: pw.TextStyle(fontSize: 7, color: PdfColors.grey700),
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
    final total =
        data.categories.fold<int>(0, (s, c) => s + c.total);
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
        oddRowDecoration:
            const pw.BoxDecoration(color: _altRow),
        border: const pw.TableBorder(
          horizontalInside:
              pw.BorderSide(color: PdfColors.grey300, width: 0.5),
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
        oddRowDecoration:
            const pw.BoxDecoration(color: _altRow),
        border: const pw.TableBorder(
          horizontalInside:
              pw.BorderSide(color: PdfColors.grey300, width: 0.5),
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
        oddRowDecoration:
            const pw.BoxDecoration(color: _altRow),
        border: const pw.TableBorder(
          horizontalInside:
              pw.BorderSide(color: PdfColors.grey300, width: 0.5),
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
        oddRowDecoration:
            const pw.BoxDecoration(color: _altRow),
        border: const pw.TableBorder(
          horizontalInside:
              pw.BorderSide(color: PdfColors.grey300, width: 0.5),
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
        oddRowDecoration:
            const pw.BoxDecoration(color: _altRow),
        border: const pw.TableBorder(
          horizontalInside:
              pw.BorderSide(color: PdfColors.grey300, width: 0.5),
        ),
      ),
    ];
  }

  // ── Helpers ──────────────────────────────────────────────────────────────────

  static String _shortDate(String isoDate) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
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
