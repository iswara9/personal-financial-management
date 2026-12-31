import 'package:drift/drift.dart' show Variable;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/database/views/goal_progress_view.dart';
import '../../core/models/provider_types.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/period_calculator.dart';
import '../../providers/database_provider.dart';
import '../../providers/settings_provider.dart';
import '../budget/budget_providers.dart';

part 'dashboard_providers.g.dart';

// ── KPI model ────────────────────────────────────────────────────────────────

/// KPI snapshot for the selected period.
class DashboardKpis {
  final int totalIncome;
  final int totalExpenses;
  final int totalSavings; // income - expenses - net investment flow
  final int netWorth; // cash balance + invested amount as of period end
  final int totalInvestment; // invested amount as of period end

  const DashboardKpis({
    required this.totalIncome,
    required this.totalExpenses,
    required this.totalSavings,
    required this.netWorth,
    required this.totalInvestment,
  });
}

// ── Existing providers (unchanged) ──────────────────────────────────────────

@riverpod
Future<String> currentPeriodCode(Ref ref) async {
  final db = ref.watch(databaseProvider);
  return db.financialPeriodDao.getCurrentPeriodCode();
}

@riverpod
Future<DashboardKpis> dashboardKpis(
  Ref ref,
  String periodCode,
) async {
  final db = ref.watch(databaseProvider);
  final settings = await ref.watch(appSettingsProvider.future);

  final txDao = db.transactionDao;
  final invDao = db.investmentDao;

  final period = await db.financialPeriodDao.getPeriodByCode(periodCode);
  final endDate = period?.endDate ??
      DateTime.now().toIso8601String().substring(0, 10);

  final income = await txDao.getTotalByTypeForPeriod(periodCode, 'INCOME');
  final expenses = await txDao.getTotalByTypeForPeriod(periodCode, 'EXPENSE');
  final contributions =
      await txDao.getTotalByTypeForPeriod(periodCode, 'INVESTMENT_CONTRIBUTION');
  final withdrawals =
      await txDao.getTotalByTypeForPeriod(periodCode, 'INVESTMENT_WITHDRAWAL');

  final netInvestmentFlow = contributions - withdrawals;
  // Include net investment outflow in total expenses so the KPI card and
  // savings formula are consistent with the transaction screen's expense total.
  final totalExpenses = expenses + netInvestmentFlow;
  final totalSavings = income - totalExpenses;

  final totalInvestment = await invDao.getTotalInvestedAmountAsOf(endDate);

  final obDate = settings.openingBalanceDate;
  final obBalance = settings.openingCashBalance;

  final cashIncome = await txDao.getTotalByTypeBetweenDates(
    'INCOME',
    obDate,
    endDate,
  );
  final cashExpense = await txDao.getTotalByTypeBetweenDates(
    'EXPENSE',
    obDate,
    endDate,
  );
  final cashContributions = await txDao.getTotalByTypeBetweenDates(
    'INVESTMENT_CONTRIBUTION',
    obDate,
    endDate,
  );
  final cashWithdrawals = await txDao.getTotalByTypeBetweenDates(
    'INVESTMENT_WITHDRAWAL',
    obDate,
    endDate,
  );

  final cashBalance = obBalance +
      cashIncome -
      cashExpense -
      cashContributions +
      cashWithdrawals;
  final netWorth = cashBalance + totalInvestment;

  return DashboardKpis(
    totalIncome: income,
    totalExpenses: totalExpenses,
    totalSavings: totalSavings,
    netWorth: netWorth,
    totalInvestment: totalInvestment,
  );
}

/// Which of the five getting-started steps are done, in display order:
/// income, expenses, budget, goal, investment.
///
/// One query per step rather than five counts in Dart, because the answer is
/// "does any row exist" and SQLite can stop at the first one.
@riverpod
Future<List<bool>> gettingStartedSteps(Ref ref) async {
  final db = ref.watch(databaseProvider);

  Future<bool> any(String sql, [List<Variable> vars = const []]) async {
    final row = await db
        .customSelect('SELECT EXISTS($sql) AS present', variables: vars)
        .getSingle();
    return row.read<int>('present') == 1;
  }

  return [
    await any("SELECT 1 FROM transactions WHERE type = 'INCOME' LIMIT 1"),
    await any("SELECT 1 FROM transactions WHERE type = 'EXPENSE' LIMIT 1"),
    await any('SELECT 1 FROM budgets LIMIT 1'),
    await any('SELECT 1 FROM goals LIMIT 1'),
    await any('SELECT 1 FROM investment_records LIMIT 1'),
  ];
}

/// The same figures for the period (or year) before the one on screen, or
/// null when there is nothing before it.
///
/// This is what every "vs last period" badge on the dashboard compares
/// against. Null rather than zero: a first period has no history, and a
/// -100% badge against a baseline that never existed would be a lie.
@riverpod
Future<DashboardKpis?> previousPeriodKpis(
  Ref ref, {
  required String periodCode,
  required bool isYearly,
  required int selectedYear,
}) async {
  final db = ref.watch(databaseProvider);

  if (isYearly) {
    final years = await db.financialPeriodDao.getFinancialYears();
    if (!years.contains(selectedYear - 1)) return null;
    return ref.watch(dashboardKpisForYearProvider(selectedYear - 1).future);
  }

  if (periodCode.isEmpty) return null;
  final settings = await ref.watch(appSettingsProvider.future);
  final start = periodStartFromCode(periodCode, settings.cutoffDay);
  final previousCode = financialPeriodCode(
    start.subtract(const Duration(days: 1)),
    settings.cutoffDay,
  );

  // Periods are created on demand, so a missing row means nothing was ever
  // recorded then — which is exactly when there is nothing to compare with.
  final exists = await db.financialPeriodDao.getPeriodByCode(previousCode);
  if (exists == null) return null;

  return ref.watch(dashboardKpisProvider(previousCode).future);
}

@riverpod
Future<List<GoalProgress>> dashboardGoalProgress(
  Ref ref, {
  bool includeCompleted = false,
}) async {
  final db = ref.watch(databaseProvider);
  return db.goalDao.getAllGoalProgress(includeCompleted: includeCompleted);
}

// ── New providers ────────────────────────────────────────────────────────────

/// Trend data: income + expense for each period in the financial year of [periodCode].
@riverpod
Future<List<TrendEntry>> trendData(
  Ref ref,
  String periodCode,
) async {
  final db = ref.watch(databaseProvider);
  final financialYear = financialYearFromCode(periodCode);
  return db.transactionDao.getTrendForYear(financialYear);
}

/// Expense totals by category for [periodCode], with resolved category names.
@riverpod
Future<List<CategoryExpense>> expenseByCategory(
  Ref ref,
  String periodCode,
) async {
  final db = ref.watch(databaseProvider);
  return db.transactionDao.getExpenseByCategoryWithNames(periodCode);
}

/// Last 10 EXPENSE transactions for [periodCode], newest first.
@riverpod
Future<List<TransactionItem>> recentExpenses(
  Ref ref,
  String periodCode,
) async {
  final db = ref.watch(databaseProvider);
  return db.transactionDao.getRecentExpenseItems(periodCode);
}

/// Top 10 EXPENSE transactions by amount (largest first) for [periodCode],
/// optionally within one category (see `TransactionDao.getTopExpenses`).
@riverpod
Future<List<TransactionItem>> topExpenses(
  Ref ref,
  String periodCode, {
  String? categoryKey,
}) async {
  final db = ref.watch(databaseProvider);
  return db.transactionDao
      .getTopExpenseItems(periodCode, categoryKey: categoryKey);
}

/// Per-instrument contribution/withdrawal summary (all-time).
@riverpod
Future<List<InstrumentSummaryItem>> investmentSummary(Ref ref) async {
  final db = ref.watch(databaseProvider);
  return db.investmentDao.getInstrumentSummary();
}

/// All navigable periods: last 12 from today, plus any older DB periods.
@riverpod
Future<List<PeriodEntry>> availablePeriods(Ref ref) async {
  final db = ref.watch(databaseProvider);
  final settings = await ref.watch(appSettingsProvider.future);
  final cutoffDay = settings.cutoffDay;

  // Walk backwards period-by-period from today to generate 12 entries.
  final generated = <String, PeriodEntry>{};
  var cursor = DateTime.now();
  while (generated.length < 12) {
    final code = financialPeriodCode(cursor, cutoffDay);
    if (!generated.containsKey(code)) {
      final start = periodStartDate(cursor, cutoffDay);
      final end = periodEndDate(cursor, cutoffDay);
      generated[code] = PeriodEntry(
        periodCode: code,
        startDate: toIsoDate(start),
        endDate: toIsoDate(end),
      );
    }
    // Step to the day before this period's start to enter the previous period.
    cursor = periodStartDate(cursor, cutoffDay).subtract(const Duration(days: 1));
  }

  // Merge any DB periods that fall outside the generated 12-month window.
  final dbPeriods = await db.financialPeriodDao.getAllPeriods();
  for (final p in dbPeriods) {
    if (!generated.containsKey(p.periodCode)) {
      generated[p.periodCode] = PeriodEntry(
        periodCode: p.periodCode,
        startDate: p.startDate,
        endDate: p.endDate,
      );
    }
  }

  // Sort most-recent first by start date (ISO strings compare correctly).
  return generated.values.toList()
    ..sort((a, b) => b.startDate.compareTo(a.startDate));
}

// ── Yearly providers ──────────────────────────────────────────────────────────

/// Available financial years: union of DB years + current year ± 1.
@riverpod
Future<List<int>> availableFinancialYears(Ref ref) async {
  final db = ref.watch(databaseProvider);
  final rows = await db.customSelect(
    "SELECT DISTINCT CAST(('20' || SUBSTR(period_code, 5, 2)) AS INTEGER) AS yr "
    'FROM financial_periods ORDER BY yr DESC',
  ).get();
  final dbYears = rows.map((r) => r.read<int>('yr')).toSet();
  final now = DateTime.now().year;
  dbYears.add(now);
  dbYears.add(now - 1);
  return dbYears.toList()..sort((a, b) => b.compareTo(a));
}

/// KPI snapshot for a full financial [year].
@riverpod
Future<DashboardKpis> dashboardKpisForYear(Ref ref, int year) async {
  final db = ref.watch(databaseProvider);
  final settings = await ref.watch(appSettingsProvider.future);

  final txDao = db.transactionDao;
  final invDao = db.investmentDao;

  final income = await txDao.getTotalByTypeForYear(year, 'INCOME');
  final expenses = await txDao.getTotalByTypeForYear(year, 'EXPENSE');
  final contributions =
      await txDao.getTotalByTypeForYear(year, 'INVESTMENT_CONTRIBUTION');
  final withdrawals =
      await txDao.getTotalByTypeForYear(year, 'INVESTMENT_WITHDRAWAL');

  final netInvestmentFlow = contributions - withdrawals;
  final totalExpenses = expenses + netInvestmentFlow;
  final totalSavings = income - totalExpenses;

  final yearEndDate = '$year-12-31';
  final totalInvestment = await invDao.getTotalInvestedAmountAsOf(yearEndDate);

  final obDate = settings.openingBalanceDate;
  final obBalance = settings.openingCashBalance;

  final cashIncome = await txDao.getTotalByTypeBetweenDates(
    'INCOME',
    obDate,
    yearEndDate,
  );
  final cashExpense = await txDao.getTotalByTypeBetweenDates(
    'EXPENSE',
    obDate,
    yearEndDate,
  );
  final cashContributions = await txDao.getTotalByTypeBetweenDates(
    'INVESTMENT_CONTRIBUTION',
    obDate,
    yearEndDate,
  );
  final cashWithdrawals = await txDao.getTotalByTypeBetweenDates(
    'INVESTMENT_WITHDRAWAL',
    obDate,
    yearEndDate,
  );

  final cashBalance = obBalance +
      cashIncome -
      cashExpense -
      cashContributions +
      cashWithdrawals;
  final netWorth = cashBalance + totalInvestment;

  return DashboardKpis(
    totalIncome: income,
    totalExpenses: totalExpenses,
    totalSavings: totalSavings,
    netWorth: netWorth,
    totalInvestment: totalInvestment,
  );
}

/// Expense totals by category for a full financial [year].
@riverpod
Future<List<CategoryExpense>> expenseByCategoryForYear(
    Ref ref, int year) async {
  final db = ref.watch(databaseProvider);
  return db.transactionDao.getExpenseByCategoryWithNamesForYear(year);
}

/// Last 10 expense transactions for a full financial [year], newest first.
@riverpod
Future<List<TransactionItem>> recentExpensesForYear(Ref ref, int year) async {
  final db = ref.watch(databaseProvider);
  return db.transactionDao.getRecentExpenseItemsForYear(year);
}

/// Top 10 expense transactions by amount for a full financial [year],
/// optionally within one category.
@riverpod
Future<List<TransactionItem>> topExpensesForYear(
  Ref ref,
  int year, {
  String? categoryKey,
}) async {
  final db = ref.watch(databaseProvider);
  return db.transactionDao
      .getTopExpenseItemsForYear(year, categoryKey: categoryKey);
}

/// Trend data for a full financial [year] (by-period aggregates).
@riverpod
Future<List<TrendEntry>> trendDataForYear(Ref ref, int year) async {
  final db = ref.watch(databaseProvider);
  return db.transactionDao.getTrendForYear(year);
}

// Period-code helpers for the net-worth trend SQL. Compile-time constants,
// so they carry no user input.
const _periodMonth = '''CASE SUBSTR(period_code, 1, 3)
        WHEN 'Jan' THEN 1  WHEN 'Feb' THEN 2  WHEN 'Mar' THEN 3
        WHEN 'Apr' THEN 4  WHEN 'May' THEN 5  WHEN 'Jun' THEN 6
        WHEN 'Jul' THEN 7  WHEN 'Aug' THEN 8  WHEN 'Sep' THEN 9
        WHEN 'Oct' THEN 10 WHEN 'Nov' THEN 11 WHEN 'Dec' THEN 12
      END''';
const _periodYear = "CAST(('20' || SUBSTR(period_code, 5, 2)) AS INTEGER)";
const _periodSortKey = '($_periodYear * 100 + $_periodMonth)';
const _periodFirstDay =
    "('20' || SUBSTR(period_code, 5, 2) || '-' || PRINTF('%02d', $_periodMonth) || '-01')";

/// Cumulative net worth per period for [year]:
/// opening_balance + (income − expense since ob_date up to period end)
/// + total invested as of period end.
/// This mirrors the KPI net-worth formula exactly.
///
/// Periods come from financial_periods, falling back to period_codes found in
/// transactions for any month that table is missing. Each period_code appears
/// exactly once — a plain UNION would not dedupe these, since the stored
/// end_date follows the cutoff day while the fallback is the month's last day.
///
/// Trailing periods with no activity are dropped so the line stops at the last
/// month that has data rather than running on to the current month.
@riverpod
Future<List<NetWorthEntry>> netWorthTrend(Ref ref, int year) async {
  final db = ref.watch(databaseProvider);
  final settings = await ref.watch(appSettingsProvider.future);
  final obBalance = settings.openingCashBalance;
  final obDate = settings.openingBalanceDate;

  final rows = await db.customSelect('''
    WITH all_periods AS (
      -- Accurate start/end dates, honouring the cutoff day.
      SELECT period_code, start_date, end_date, $_periodSortKey AS sort_key
      FROM financial_periods
      WHERE $_periodYear = ?
      UNION ALL
      -- Months that have transactions but no financial_periods row. Falls back
      -- to calendar month bounds. NOT EXISTS keeps period_code unique.
      SELECT
        t.period_code,
        DATE($_periodFirstDay) AS start_date,
        DATE($_periodFirstDay, '+1 month', '-1 day') AS end_date,
        $_periodSortKey AS sort_key
      FROM (
        SELECT DISTINCT period_code FROM transactions
        WHERE $_periodYear = ?
      ) t
      WHERE NOT EXISTS (
        SELECT 1 FROM financial_periods f
        WHERE f.period_code = t.period_code
      )
    )
    SELECT
      period_code,
      COALESCE((
        SELECT SUM(CASE type
                   WHEN 'INCOME'                  THEN  amount
                   WHEN 'EXPENSE'                 THEN -amount
                   WHEN 'INVESTMENT_CONTRIBUTION' THEN -amount
                   WHEN 'INVESTMENT_WITHDRAWAL'   THEN  amount
                   ELSE 0 END)
        FROM transactions
        WHERE type IN ('INCOME','EXPENSE',
                       'INVESTMENT_CONTRIBUTION','INVESTMENT_WITHDRAWAL')
          AND transaction_date >= ?
          AND transaction_date <= all_periods.end_date
      ), 0) AS cash_balance,
      COALESCE((
        SELECT SUM(CASE record_type
                   WHEN 'CONTRIBUTION'    THEN  amount
                   WHEN 'OPENING_BALANCE' THEN  amount
                   WHEN 'WITHDRAWAL'      THEN -amount
                   ELSE 0 END)
        FROM investment_records
        WHERE investment_date <= all_periods.end_date
      ), 0) AS total_investment
    FROM all_periods
    -- Stop at the last period that actually holds data. Gaps in the middle are
    -- kept, since net worth carries forward across an empty month.
    WHERE all_periods.start_date <= (
      SELECT MAX(d) FROM (
        SELECT MAX(transaction_date) AS d FROM transactions
        UNION ALL
        SELECT MAX(investment_date) AS d FROM investment_records
      )
    )
    ORDER BY sort_key
  ''', variables: [Variable(year), Variable(year), Variable(obDate)]).get();

  return rows
      .map(
        (r) => NetWorthEntry(
          periodCode: r.read<String>('period_code'),
          netWorth: obBalance +
              r.read<int>('cash_balance') +
              r.read<int>('total_investment'),
        ),
      )
      .toList();
}

/// Top budgets for dashboard — sorted by urgency (over-budget first, then highest ratio).
@riverpod
Future<List<BudgetProgressItem>> dashboardBudgets(Ref ref) async {
  final all = await ref.watch(allBudgetProgressProvider.future);
  final sorted = [...all]..sort((a, b) {
      if (a.isOverBudget != b.isOverBudget) {
        return a.isOverBudget ? -1 : 1;
      }
      return b.progressRatio.compareTo(a.progressRatio);
    });
  return sorted.take(4).toList();
}

/// Map of category_id → category name (active categories only).
@riverpod
Future<Map<String, String>> categoryNameMap(Ref ref) async {
  final db = ref.watch(databaseProvider);
  return db.transactionDao.getCategoryNameMap();
}

/// Investment KPI breakdown as of the period-end date:
/// total invested, goal-allocated, and unallocated amounts.
@riverpod
Future<InvestmentKpisData> investmentKpis(
  Ref ref,
  String periodCode,
) async {
  final db = ref.watch(databaseProvider);
  final period = await db.financialPeriodDao.getPeriodByCode(periodCode);
  final endDate =
      period?.endDate ?? DateTime.now().toIso8601String().substring(0, 10);
  final total = await db.investmentDao.getTotalInvestedAmountAsOf(endDate);
  final allocated = await db.investmentDao.getGoalAllocatedAsOf(endDate);
  return InvestmentKpisData(
    totalInvestment: total,
    goalAllocated: allocated,
    unallocated: total - allocated,
  );
}
