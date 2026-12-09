import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:finlife/core/database/views/goal_progress_view.dart';
import 'package:finlife/core/models/provider_types.dart';
import 'package:finlife/features/dashboard/report_generator.dart';

/// Counts page objects in a generated PDF. dart_pdf compresses stream
/// contents but writes object dictionaries as plain text, so the page tree is
/// readable in the raw bytes.
int _pageCount(List<int> bytes) =>
    RegExp(r'/Type\s*/Page[^s]').allMatches(latin1.decode(bytes)).length;

TransactionItem _tx(
  String id,
  String type,
  int amount, {
  String? categoryId,
  String? description,
}) =>
    TransactionItem(
      transactionId: id,
      transactionDate: '2026-12-01',
      type: type,
      categoryId: categoryId,
      subcategoryId: null,
      description: description,
      amount: amount,
      periodCode: 'Dec-26',
      recurringId: null,
      notes: null,
      createdAt: '2026-12-01',
      updatedAt: '2026-12-01',
    );

InstrumentSummaryItem _instrument(String id, String type, int invested) =>
    InstrumentSummaryItem(
      investmentId: id,
      investmentName: id,
      investmentType: type,
      contributions: invested,
      withdrawals: 0,
      investedAmount: invested,
      goalLinked: 0,
    );

BudgetProgressItem _budget(String id, int target, int spent) =>
    BudgetProgressItem(
      budgetId: id,
      name: id,
      categoryId: null,
      categoryName: null,
      subcategoryId: null,
      subcategoryName: null,
      targetAmount: target,
      spentAmount: spent,
      periodType: 'MONTHLY',
      currentPeriodStart: '2026-11-25',
      currentPeriodEnd: '2026-12-24',
      isActive: 1,
      notes: null,
    );

ReportData _data({
  String periodLabel = 'Dec-26',
  int income = 10000000,
  int expense = 6000000,
  int savings = 4000000,
  List<TransactionItem> transactions = const [],
  List<InstrumentSummaryItem> instruments = const [],
  List<GoalProgress> goals = const [],
  List<BudgetProgressItem> budgets = const [],
  List<CategoryExpense> categories = const [],
  SpendingAllocation? allocation,
  (int, int, int)? allocationTarget,
}) =>
    ReportData(
      periodLabel: periodLabel,
      periodStart: '2026-11-25',
      periodEnd: '2026-12-24',
      generatedAt: '09-Dec-2026 19:00',
      income: income,
      expense: expense,
      savings: savings,
      netWorth: 50000000,
      totalInvestment: 18000000,
      categories: categories,
      transactions: transactions,
      categoryNames: const {'c1': 'Housing', 'c2': 'Food'},
      subcategoryNames: const {},
      instruments: instruments,
      goals: goals,
      budgets: budgets,
      allocation: allocation,
      allocationTarget: allocationTarget,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ReportData figures', () {
    test('cashBalance is net worth less the recorded investments', () {
      // Net worth is the opening cash walked forward plus the investments, so
      // taking the investments back out leaves the cash.
      expect(_data().cashBalance, 50000000 - 18000000);
    });

    test('savingsRate is null when there was no income', () {
      expect(_data(income: 0, savings: -500000).savingsRate, isNull);
    });

    test('savingsRate is savings over income', () {
      expect(
        _data(income: 10000000, savings: 4000000).savingsRate,
        closeTo(0.4, 1e-9),
      );
    });

    test('largestExpenses takes the five biggest expenses, biggest first', () {
      final data = _data(transactions: [
        _tx('t1', 'EXPENSE', 100),
        _tx('t2', 'EXPENSE', 600),
        _tx('t3', 'EXPENSE', 300),
        _tx('t4', 'EXPENSE', 500),
        _tx('t5', 'EXPENSE', 200),
        _tx('t6', 'EXPENSE', 400),
        // Income and investment rows are not expenses and must not appear.
        _tx('t7', 'INCOME', 9000),
        _tx('t8', 'INVESTMENT_CONTRIBUTION', 8000),
      ]);
      expect(
        data.largestExpenses.map((t) => t.amount).toList(),
        [600, 500, 400, 300, 200],
      );
    });

    test('investmentByType groups by type and drops empty types', () {
      final data = _data(instruments: [
        _instrument('i1', 'Gold', 2000),
        _instrument('i2', 'Mutual funds', 3000),
        _instrument('i3', 'Gold', 4000),
        _instrument('i4', 'Stocks', 0),
      ]);
      expect(data.investmentByType, [
        ('Gold', 6000),
        ('Mutual funds', 3000),
      ]);
    });

    test('budget totals sum every budget', () {
      final data = _data(budgets: [
        _budget('b1', 1000, 400),
        _budget('b2', 2000, 2500),
      ]);
      expect(data.plannedBudget, 3000);
      expect(data.spentBudget, 2900);
    });
  });

  group('ReportData period labelling', () {
    test('a period code becomes a written-out month', () {
      final data = _data(periodLabel: 'Dec-26');
      expect(data.isYearly, isFalse);
      expect(data.periodTitle, 'December 2026');
    });

    test('a financial year is labelled as one', () {
      final data = _data(periodLabel: 'FY 2026');
      expect(data.isYearly, isTrue);
      expect(data.periodTitle, 'Financial year 2026');
    });

    test('an unrecognised label is printed unchanged', () {
      expect(_data(periodLabel: 'Smarch-26').periodTitle, 'Smarch-26');
    });
  });

  group('ReportGenerator.generate', () {
    const everything = ReportConfig();

    test('opens on a summary page and puts the detail on later pages',
        () async {
      final bytes = await ReportGenerator.generate(
        _data(
          categories: const [
            CategoryExpense(
                categoryId: 'c1', categoryName: 'Housing', total: 3280000),
            CategoryExpense(
                categoryId: 'c2', categoryName: 'Food', total: 2050000),
          ],
          transactions: [
            _tx('t1', 'EXPENSE', 3000000,
                categoryId: 'c1', description: 'Rent'),
            _tx('t2', 'EXPENSE', 650000,
                categoryId: 'c2', description: 'Supermarket'),
            _tx('t3', 'INCOME', 10000000, description: 'Salary'),
          ],
          instruments: [_instrument('i1', 'Gold', 18000000)],
          goals: const [
            GoalProgress(
              goalId: 'g1',
              goalName: 'Emergency fund',
              targetAmount: 50000000,
              status: 'IN_PROGRESS',
              linkedBalance: 34000000,
              currentAmount: 34000000,
              progressPct: 68,
              remainingAmount: 16000000,
            ),
          ],
          budgets: [_budget('b1', 10000000, 6000000)],
          allocation: const SpendingAllocation(
            income: 10000000,
            needs: 3500000,
            wants: 2500000,
            unclassified: 0,
            invested: 1500000,
          ),
          allocationTarget: (50, 30, 20),
        ),
        everything,
      );

      expect(latin1.decode(bytes.sublist(0, 5)), '%PDF-');
      // Page 1 is the summary; the sections follow it.
      expect(_pageCount(bytes), greaterThanOrEqualTo(2));
    });

    test('still produces the summary page when every section is switched off',
        () async {
      final bytes = await ReportGenerator.generate(
        _data(),
        const ReportConfig(
          includeSummary: false,
          includeCategories: false,
          includeTransactions: false,
          includeInvestments: false,
          includeGoals: false,
          includeBudgets: false,
        ),
      );
      expect(_pageCount(bytes), greaterThanOrEqualTo(1));
    });

    test('handles a period with no data at all', () async {
      final bytes = await ReportGenerator.generate(
        _data(income: 0, expense: 0, savings: 0),
        everything,
      );
      expect(latin1.decode(bytes.sublist(0, 5)), '%PDF-');
    });

    test('omits the needs/wants/invest row when no allocation is given',
        () async {
      // Nothing to assert visually here beyond "it renders": the row is
      // optional precisely so a report without the figures still generates.
      final bytes = await ReportGenerator.generate(
        _data(allocation: null, allocationTarget: null),
        everything,
      );
      expect(_pageCount(bytes), greaterThanOrEqualTo(1));
    });
  });
}
