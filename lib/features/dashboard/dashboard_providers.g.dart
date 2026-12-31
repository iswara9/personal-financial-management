// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(currentPeriodCode)
const currentPeriodCodeProvider = CurrentPeriodCodeProvider._();

final class CurrentPeriodCodeProvider
    extends $FunctionalProvider<AsyncValue<String>, String, FutureOr<String>>
    with $FutureModifier<String>, $FutureProvider<String> {
  const CurrentPeriodCodeProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'currentPeriodCodeProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$currentPeriodCodeHash();

  @$internal
  @override
  $FutureProviderElement<String> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String> create(Ref ref) {
    return currentPeriodCode(ref);
  }
}

String _$currentPeriodCodeHash() => r'b28bcf20c0db63db1b1952f62458c00c58159248';

@ProviderFor(dashboardKpis)
const dashboardKpisProvider = DashboardKpisFamily._();

final class DashboardKpisProvider extends $FunctionalProvider<
        AsyncValue<DashboardKpis>, DashboardKpis, FutureOr<DashboardKpis>>
    with $FutureModifier<DashboardKpis>, $FutureProvider<DashboardKpis> {
  const DashboardKpisProvider._(
      {required DashboardKpisFamily super.from, required String super.argument})
      : super(
          retry: null,
          name: r'dashboardKpisProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$dashboardKpisHash();

  @override
  String toString() {
    return r'dashboardKpisProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<DashboardKpis> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<DashboardKpis> create(Ref ref) {
    final argument = this.argument as String;
    return dashboardKpis(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DashboardKpisProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$dashboardKpisHash() => r'd9c3c389341f33d0338a372fcbef69b57e93396f';

final class DashboardKpisFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<DashboardKpis>, String> {
  const DashboardKpisFamily._()
      : super(
          retry: null,
          name: r'dashboardKpisProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  DashboardKpisProvider call(
    String periodCode,
  ) =>
      DashboardKpisProvider._(argument: periodCode, from: this);

  @override
  String toString() => r'dashboardKpisProvider';
}

/// Which of the five getting-started steps are done, in display order:
/// income, expenses, budget, goal, investment.
///
/// One query per step rather than five counts in Dart, because the answer is
/// "does any row exist" and SQLite can stop at the first one.

@ProviderFor(gettingStartedSteps)
const gettingStartedStepsProvider = GettingStartedStepsProvider._();

/// Which of the five getting-started steps are done, in display order:
/// income, expenses, budget, goal, investment.
///
/// One query per step rather than five counts in Dart, because the answer is
/// "does any row exist" and SQLite can stop at the first one.

final class GettingStartedStepsProvider extends $FunctionalProvider<
        AsyncValue<List<bool>>, List<bool>, FutureOr<List<bool>>>
    with $FutureModifier<List<bool>>, $FutureProvider<List<bool>> {
  /// Which of the five getting-started steps are done, in display order:
  /// income, expenses, budget, goal, investment.
  ///
  /// One query per step rather than five counts in Dart, because the answer is
  /// "does any row exist" and SQLite can stop at the first one.
  const GettingStartedStepsProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'gettingStartedStepsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$gettingStartedStepsHash();

  @$internal
  @override
  $FutureProviderElement<List<bool>> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<bool>> create(Ref ref) {
    return gettingStartedSteps(ref);
  }
}

String _$gettingStartedStepsHash() =>
    r'78ec36070f2867b44ab198acd82f4af91a9c84ef';

/// The same figures for the period (or year) before the one on screen, or
/// null when there is nothing before it.
///
/// This is what every "vs last period" badge on the dashboard compares
/// against. Null rather than zero: a first period has no history, and a
/// -100% badge against a baseline that never existed would be a lie.

@ProviderFor(previousPeriodKpis)
const previousPeriodKpisProvider = PreviousPeriodKpisFamily._();

/// The same figures for the period (or year) before the one on screen, or
/// null when there is nothing before it.
///
/// This is what every "vs last period" badge on the dashboard compares
/// against. Null rather than zero: a first period has no history, and a
/// -100% badge against a baseline that never existed would be a lie.

final class PreviousPeriodKpisProvider extends $FunctionalProvider<
        AsyncValue<DashboardKpis?>, DashboardKpis?, FutureOr<DashboardKpis?>>
    with $FutureModifier<DashboardKpis?>, $FutureProvider<DashboardKpis?> {
  /// The same figures for the period (or year) before the one on screen, or
  /// null when there is nothing before it.
  ///
  /// This is what every "vs last period" badge on the dashboard compares
  /// against. Null rather than zero: a first period has no history, and a
  /// -100% badge against a baseline that never existed would be a lie.
  const PreviousPeriodKpisProvider._(
      {required PreviousPeriodKpisFamily super.from,
      required ({
        String periodCode,
        bool isYearly,
        int selectedYear,
      })
          super.argument})
      : super(
          retry: null,
          name: r'previousPeriodKpisProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$previousPeriodKpisHash();

  @override
  String toString() {
    return r'previousPeriodKpisProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<DashboardKpis?> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<DashboardKpis?> create(Ref ref) {
    final argument = this.argument as ({
      String periodCode,
      bool isYearly,
      int selectedYear,
    });
    return previousPeriodKpis(
      ref,
      periodCode: argument.periodCode,
      isYearly: argument.isYearly,
      selectedYear: argument.selectedYear,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PreviousPeriodKpisProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$previousPeriodKpisHash() =>
    r'd21aae16467b7c4289ef88c288c7c61f3eaa5f21';

/// The same figures for the period (or year) before the one on screen, or
/// null when there is nothing before it.
///
/// This is what every "vs last period" badge on the dashboard compares
/// against. Null rather than zero: a first period has no history, and a
/// -100% badge against a baseline that never existed would be a lie.

final class PreviousPeriodKpisFamily extends $Family
    with
        $FunctionalFamilyOverride<
            FutureOr<DashboardKpis?>,
            ({
              String periodCode,
              bool isYearly,
              int selectedYear,
            })> {
  const PreviousPeriodKpisFamily._()
      : super(
          retry: null,
          name: r'previousPeriodKpisProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// The same figures for the period (or year) before the one on screen, or
  /// null when there is nothing before it.
  ///
  /// This is what every "vs last period" badge on the dashboard compares
  /// against. Null rather than zero: a first period has no history, and a
  /// -100% badge against a baseline that never existed would be a lie.

  PreviousPeriodKpisProvider call({
    required String periodCode,
    required bool isYearly,
    required int selectedYear,
  }) =>
      PreviousPeriodKpisProvider._(argument: (
        periodCode: periodCode,
        isYearly: isYearly,
        selectedYear: selectedYear,
      ), from: this);

  @override
  String toString() => r'previousPeriodKpisProvider';
}

@ProviderFor(dashboardGoalProgress)
const dashboardGoalProgressProvider = DashboardGoalProgressFamily._();

final class DashboardGoalProgressProvider extends $FunctionalProvider<
        AsyncValue<List<GoalProgress>>,
        List<GoalProgress>,
        FutureOr<List<GoalProgress>>>
    with
        $FutureModifier<List<GoalProgress>>,
        $FutureProvider<List<GoalProgress>> {
  const DashboardGoalProgressProvider._(
      {required DashboardGoalProgressFamily super.from,
      required bool super.argument})
      : super(
          retry: null,
          name: r'dashboardGoalProgressProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$dashboardGoalProgressHash();

  @override
  String toString() {
    return r'dashboardGoalProgressProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<GoalProgress>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<GoalProgress>> create(Ref ref) {
    final argument = this.argument as bool;
    return dashboardGoalProgress(
      ref,
      includeCompleted: argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DashboardGoalProgressProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$dashboardGoalProgressHash() =>
    r'314b2860f4a491c364cf67a7aac7701971c9323d';

final class DashboardGoalProgressFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<GoalProgress>>, bool> {
  const DashboardGoalProgressFamily._()
      : super(
          retry: null,
          name: r'dashboardGoalProgressProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  DashboardGoalProgressProvider call({
    bool includeCompleted = false,
  }) =>
      DashboardGoalProgressProvider._(argument: includeCompleted, from: this);

  @override
  String toString() => r'dashboardGoalProgressProvider';
}

/// Trend data: income + expense for each period in the financial year of [periodCode].

@ProviderFor(trendData)
const trendDataProvider = TrendDataFamily._();

/// Trend data: income + expense for each period in the financial year of [periodCode].

final class TrendDataProvider extends $FunctionalProvider<
        AsyncValue<List<TrendEntry>>,
        List<TrendEntry>,
        FutureOr<List<TrendEntry>>>
    with $FutureModifier<List<TrendEntry>>, $FutureProvider<List<TrendEntry>> {
  /// Trend data: income + expense for each period in the financial year of [periodCode].
  const TrendDataProvider._(
      {required TrendDataFamily super.from, required String super.argument})
      : super(
          retry: null,
          name: r'trendDataProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$trendDataHash();

  @override
  String toString() {
    return r'trendDataProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<TrendEntry>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<TrendEntry>> create(Ref ref) {
    final argument = this.argument as String;
    return trendData(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TrendDataProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$trendDataHash() => r'416db7381d6e7ba7ce0ff7597b610fdab6ebe18f';

/// Trend data: income + expense for each period in the financial year of [periodCode].

final class TrendDataFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<TrendEntry>>, String> {
  const TrendDataFamily._()
      : super(
          retry: null,
          name: r'trendDataProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Trend data: income + expense for each period in the financial year of [periodCode].

  TrendDataProvider call(
    String periodCode,
  ) =>
      TrendDataProvider._(argument: periodCode, from: this);

  @override
  String toString() => r'trendDataProvider';
}

/// Expense totals by category for [periodCode], with resolved category names.

@ProviderFor(expenseByCategory)
const expenseByCategoryProvider = ExpenseByCategoryFamily._();

/// Expense totals by category for [periodCode], with resolved category names.

final class ExpenseByCategoryProvider extends $FunctionalProvider<
        AsyncValue<List<CategoryExpense>>,
        List<CategoryExpense>,
        FutureOr<List<CategoryExpense>>>
    with
        $FutureModifier<List<CategoryExpense>>,
        $FutureProvider<List<CategoryExpense>> {
  /// Expense totals by category for [periodCode], with resolved category names.
  const ExpenseByCategoryProvider._(
      {required ExpenseByCategoryFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'expenseByCategoryProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$expenseByCategoryHash();

  @override
  String toString() {
    return r'expenseByCategoryProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<CategoryExpense>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<CategoryExpense>> create(Ref ref) {
    final argument = this.argument as String;
    return expenseByCategory(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ExpenseByCategoryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$expenseByCategoryHash() => r'cef8f71691672ad95cbf91401386b17ba6b99a0c';

/// Expense totals by category for [periodCode], with resolved category names.

final class ExpenseByCategoryFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<CategoryExpense>>, String> {
  const ExpenseByCategoryFamily._()
      : super(
          retry: null,
          name: r'expenseByCategoryProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Expense totals by category for [periodCode], with resolved category names.

  ExpenseByCategoryProvider call(
    String periodCode,
  ) =>
      ExpenseByCategoryProvider._(argument: periodCode, from: this);

  @override
  String toString() => r'expenseByCategoryProvider';
}

/// Last 10 EXPENSE transactions for [periodCode], newest first.

@ProviderFor(recentExpenses)
const recentExpensesProvider = RecentExpensesFamily._();

/// Last 10 EXPENSE transactions for [periodCode], newest first.

final class RecentExpensesProvider extends $FunctionalProvider<
        AsyncValue<List<TransactionItem>>,
        List<TransactionItem>,
        FutureOr<List<TransactionItem>>>
    with
        $FutureModifier<List<TransactionItem>>,
        $FutureProvider<List<TransactionItem>> {
  /// Last 10 EXPENSE transactions for [periodCode], newest first.
  const RecentExpensesProvider._(
      {required RecentExpensesFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'recentExpensesProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$recentExpensesHash();

  @override
  String toString() {
    return r'recentExpensesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<TransactionItem>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<TransactionItem>> create(Ref ref) {
    final argument = this.argument as String;
    return recentExpenses(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RecentExpensesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recentExpensesHash() => r'a5952c46535422fb7d5d01c6b793ab8931c9317a';

/// Last 10 EXPENSE transactions for [periodCode], newest first.

final class RecentExpensesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<TransactionItem>>, String> {
  const RecentExpensesFamily._()
      : super(
          retry: null,
          name: r'recentExpensesProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Last 10 EXPENSE transactions for [periodCode], newest first.

  RecentExpensesProvider call(
    String periodCode,
  ) =>
      RecentExpensesProvider._(argument: periodCode, from: this);

  @override
  String toString() => r'recentExpensesProvider';
}

/// Top 10 EXPENSE transactions by amount (largest first) for [periodCode],
/// optionally within one category (see `TransactionDao.getTopExpenses`).

@ProviderFor(topExpenses)
const topExpensesProvider = TopExpensesFamily._();

/// Top 10 EXPENSE transactions by amount (largest first) for [periodCode],
/// optionally within one category (see `TransactionDao.getTopExpenses`).

final class TopExpensesProvider extends $FunctionalProvider<
        AsyncValue<List<TransactionItem>>,
        List<TransactionItem>,
        FutureOr<List<TransactionItem>>>
    with
        $FutureModifier<List<TransactionItem>>,
        $FutureProvider<List<TransactionItem>> {
  /// Top 10 EXPENSE transactions by amount (largest first) for [periodCode],
  /// optionally within one category (see `TransactionDao.getTopExpenses`).
  const TopExpensesProvider._(
      {required TopExpensesFamily super.from,
      required (
        String, {
        String? categoryKey,
      })
          super.argument})
      : super(
          retry: null,
          name: r'topExpensesProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$topExpensesHash();

  @override
  String toString() {
    return r'topExpensesProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<TransactionItem>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<TransactionItem>> create(Ref ref) {
    final argument = this.argument as (
      String, {
      String? categoryKey,
    });
    return topExpenses(
      ref,
      argument.$1,
      categoryKey: argument.categoryKey,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TopExpensesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$topExpensesHash() => r'bca6d955afb70521364beff216af9a3c0782ff3e';

/// Top 10 EXPENSE transactions by amount (largest first) for [periodCode],
/// optionally within one category (see `TransactionDao.getTopExpenses`).

final class TopExpensesFamily extends $Family
    with
        $FunctionalFamilyOverride<
            FutureOr<List<TransactionItem>>,
            (
              String, {
              String? categoryKey,
            })> {
  const TopExpensesFamily._()
      : super(
          retry: null,
          name: r'topExpensesProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Top 10 EXPENSE transactions by amount (largest first) for [periodCode],
  /// optionally within one category (see `TransactionDao.getTopExpenses`).

  TopExpensesProvider call(
    String periodCode, {
    String? categoryKey,
  }) =>
      TopExpensesProvider._(argument: (
        periodCode,
        categoryKey: categoryKey,
      ), from: this);

  @override
  String toString() => r'topExpensesProvider';
}

/// Per-instrument contribution/withdrawal summary (all-time).

@ProviderFor(investmentSummary)
const investmentSummaryProvider = InvestmentSummaryProvider._();

/// Per-instrument contribution/withdrawal summary (all-time).

final class InvestmentSummaryProvider extends $FunctionalProvider<
        AsyncValue<List<InstrumentSummaryItem>>,
        List<InstrumentSummaryItem>,
        FutureOr<List<InstrumentSummaryItem>>>
    with
        $FutureModifier<List<InstrumentSummaryItem>>,
        $FutureProvider<List<InstrumentSummaryItem>> {
  /// Per-instrument contribution/withdrawal summary (all-time).
  const InvestmentSummaryProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'investmentSummaryProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$investmentSummaryHash();

  @$internal
  @override
  $FutureProviderElement<List<InstrumentSummaryItem>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<InstrumentSummaryItem>> create(Ref ref) {
    return investmentSummary(ref);
  }
}

String _$investmentSummaryHash() => r'32feb3089ca28d167d77e42c6444a924bed1d8b8';

/// All navigable periods: last 12 from today, plus any older DB periods.

@ProviderFor(availablePeriods)
const availablePeriodsProvider = AvailablePeriodsProvider._();

/// All navigable periods: last 12 from today, plus any older DB periods.

final class AvailablePeriodsProvider extends $FunctionalProvider<
        AsyncValue<List<PeriodEntry>>,
        List<PeriodEntry>,
        FutureOr<List<PeriodEntry>>>
    with
        $FutureModifier<List<PeriodEntry>>,
        $FutureProvider<List<PeriodEntry>> {
  /// All navigable periods: last 12 from today, plus any older DB periods.
  const AvailablePeriodsProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'availablePeriodsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$availablePeriodsHash();

  @$internal
  @override
  $FutureProviderElement<List<PeriodEntry>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<PeriodEntry>> create(Ref ref) {
    return availablePeriods(ref);
  }
}

String _$availablePeriodsHash() => r'e0c7e0776a49462bb47a4cc03cf23f6c3664bd58';

/// Available financial years: union of DB years + current year ± 1.

@ProviderFor(availableFinancialYears)
const availableFinancialYearsProvider = AvailableFinancialYearsProvider._();

/// Available financial years: union of DB years + current year ± 1.

final class AvailableFinancialYearsProvider extends $FunctionalProvider<
        AsyncValue<List<int>>, List<int>, FutureOr<List<int>>>
    with $FutureModifier<List<int>>, $FutureProvider<List<int>> {
  /// Available financial years: union of DB years + current year ± 1.
  const AvailableFinancialYearsProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'availableFinancialYearsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$availableFinancialYearsHash();

  @$internal
  @override
  $FutureProviderElement<List<int>> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<int>> create(Ref ref) {
    return availableFinancialYears(ref);
  }
}

String _$availableFinancialYearsHash() =>
    r'050a95a58820030e098233651704784115b0f663';

/// KPI snapshot for a full financial [year].

@ProviderFor(dashboardKpisForYear)
const dashboardKpisForYearProvider = DashboardKpisForYearFamily._();

/// KPI snapshot for a full financial [year].

final class DashboardKpisForYearProvider extends $FunctionalProvider<
        AsyncValue<DashboardKpis>, DashboardKpis, FutureOr<DashboardKpis>>
    with $FutureModifier<DashboardKpis>, $FutureProvider<DashboardKpis> {
  /// KPI snapshot for a full financial [year].
  const DashboardKpisForYearProvider._(
      {required DashboardKpisForYearFamily super.from,
      required int super.argument})
      : super(
          retry: null,
          name: r'dashboardKpisForYearProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$dashboardKpisForYearHash();

  @override
  String toString() {
    return r'dashboardKpisForYearProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<DashboardKpis> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<DashboardKpis> create(Ref ref) {
    final argument = this.argument as int;
    return dashboardKpisForYear(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DashboardKpisForYearProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$dashboardKpisForYearHash() =>
    r'd02cae7f2b0fd87da8d6484c565c68d26543c1a3';

/// KPI snapshot for a full financial [year].

final class DashboardKpisForYearFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<DashboardKpis>, int> {
  const DashboardKpisForYearFamily._()
      : super(
          retry: null,
          name: r'dashboardKpisForYearProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// KPI snapshot for a full financial [year].

  DashboardKpisForYearProvider call(
    int year,
  ) =>
      DashboardKpisForYearProvider._(argument: year, from: this);

  @override
  String toString() => r'dashboardKpisForYearProvider';
}

/// Expense totals by category for a full financial [year].

@ProviderFor(expenseByCategoryForYear)
const expenseByCategoryForYearProvider = ExpenseByCategoryForYearFamily._();

/// Expense totals by category for a full financial [year].

final class ExpenseByCategoryForYearProvider extends $FunctionalProvider<
        AsyncValue<List<CategoryExpense>>,
        List<CategoryExpense>,
        FutureOr<List<CategoryExpense>>>
    with
        $FutureModifier<List<CategoryExpense>>,
        $FutureProvider<List<CategoryExpense>> {
  /// Expense totals by category for a full financial [year].
  const ExpenseByCategoryForYearProvider._(
      {required ExpenseByCategoryForYearFamily super.from,
      required int super.argument})
      : super(
          retry: null,
          name: r'expenseByCategoryForYearProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$expenseByCategoryForYearHash();

  @override
  String toString() {
    return r'expenseByCategoryForYearProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<CategoryExpense>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<CategoryExpense>> create(Ref ref) {
    final argument = this.argument as int;
    return expenseByCategoryForYear(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ExpenseByCategoryForYearProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$expenseByCategoryForYearHash() =>
    r'39e6ee9ac967e685fece4690c6535a0f9b248649';

/// Expense totals by category for a full financial [year].

final class ExpenseByCategoryForYearFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<CategoryExpense>>, int> {
  const ExpenseByCategoryForYearFamily._()
      : super(
          retry: null,
          name: r'expenseByCategoryForYearProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Expense totals by category for a full financial [year].

  ExpenseByCategoryForYearProvider call(
    int year,
  ) =>
      ExpenseByCategoryForYearProvider._(argument: year, from: this);

  @override
  String toString() => r'expenseByCategoryForYearProvider';
}

/// Last 10 expense transactions for a full financial [year], newest first.

@ProviderFor(recentExpensesForYear)
const recentExpensesForYearProvider = RecentExpensesForYearFamily._();

/// Last 10 expense transactions for a full financial [year], newest first.

final class RecentExpensesForYearProvider extends $FunctionalProvider<
        AsyncValue<List<TransactionItem>>,
        List<TransactionItem>,
        FutureOr<List<TransactionItem>>>
    with
        $FutureModifier<List<TransactionItem>>,
        $FutureProvider<List<TransactionItem>> {
  /// Last 10 expense transactions for a full financial [year], newest first.
  const RecentExpensesForYearProvider._(
      {required RecentExpensesForYearFamily super.from,
      required int super.argument})
      : super(
          retry: null,
          name: r'recentExpensesForYearProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$recentExpensesForYearHash();

  @override
  String toString() {
    return r'recentExpensesForYearProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<TransactionItem>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<TransactionItem>> create(Ref ref) {
    final argument = this.argument as int;
    return recentExpensesForYear(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RecentExpensesForYearProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recentExpensesForYearHash() =>
    r'20fbc5468fc07dc0be9827b4a363e39fbbffdb0e';

/// Last 10 expense transactions for a full financial [year], newest first.

final class RecentExpensesForYearFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<TransactionItem>>, int> {
  const RecentExpensesForYearFamily._()
      : super(
          retry: null,
          name: r'recentExpensesForYearProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Last 10 expense transactions for a full financial [year], newest first.

  RecentExpensesForYearProvider call(
    int year,
  ) =>
      RecentExpensesForYearProvider._(argument: year, from: this);

  @override
  String toString() => r'recentExpensesForYearProvider';
}

/// Top 10 expense transactions by amount for a full financial [year],
/// optionally within one category.

@ProviderFor(topExpensesForYear)
const topExpensesForYearProvider = TopExpensesForYearFamily._();

/// Top 10 expense transactions by amount for a full financial [year],
/// optionally within one category.

final class TopExpensesForYearProvider extends $FunctionalProvider<
        AsyncValue<List<TransactionItem>>,
        List<TransactionItem>,
        FutureOr<List<TransactionItem>>>
    with
        $FutureModifier<List<TransactionItem>>,
        $FutureProvider<List<TransactionItem>> {
  /// Top 10 expense transactions by amount for a full financial [year],
  /// optionally within one category.
  const TopExpensesForYearProvider._(
      {required TopExpensesForYearFamily super.from,
      required (
        int, {
        String? categoryKey,
      })
          super.argument})
      : super(
          retry: null,
          name: r'topExpensesForYearProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$topExpensesForYearHash();

  @override
  String toString() {
    return r'topExpensesForYearProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<TransactionItem>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<TransactionItem>> create(Ref ref) {
    final argument = this.argument as (
      int, {
      String? categoryKey,
    });
    return topExpensesForYear(
      ref,
      argument.$1,
      categoryKey: argument.categoryKey,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TopExpensesForYearProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$topExpensesForYearHash() =>
    r'cacdd83767b1ce936914bb51c161959b40258be0';

/// Top 10 expense transactions by amount for a full financial [year],
/// optionally within one category.

final class TopExpensesForYearFamily extends $Family
    with
        $FunctionalFamilyOverride<
            FutureOr<List<TransactionItem>>,
            (
              int, {
              String? categoryKey,
            })> {
  const TopExpensesForYearFamily._()
      : super(
          retry: null,
          name: r'topExpensesForYearProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Top 10 expense transactions by amount for a full financial [year],
  /// optionally within one category.

  TopExpensesForYearProvider call(
    int year, {
    String? categoryKey,
  }) =>
      TopExpensesForYearProvider._(argument: (
        year,
        categoryKey: categoryKey,
      ), from: this);

  @override
  String toString() => r'topExpensesForYearProvider';
}

/// Trend data for a full financial [year] (by-period aggregates).

@ProviderFor(trendDataForYear)
const trendDataForYearProvider = TrendDataForYearFamily._();

/// Trend data for a full financial [year] (by-period aggregates).

final class TrendDataForYearProvider extends $FunctionalProvider<
        AsyncValue<List<TrendEntry>>,
        List<TrendEntry>,
        FutureOr<List<TrendEntry>>>
    with $FutureModifier<List<TrendEntry>>, $FutureProvider<List<TrendEntry>> {
  /// Trend data for a full financial [year] (by-period aggregates).
  const TrendDataForYearProvider._(
      {required TrendDataForYearFamily super.from, required int super.argument})
      : super(
          retry: null,
          name: r'trendDataForYearProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$trendDataForYearHash();

  @override
  String toString() {
    return r'trendDataForYearProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<TrendEntry>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<TrendEntry>> create(Ref ref) {
    final argument = this.argument as int;
    return trendDataForYear(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TrendDataForYearProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$trendDataForYearHash() => r'5341374c52143fdf1f2382c85e2ccd33660808b4';

/// Trend data for a full financial [year] (by-period aggregates).

final class TrendDataForYearFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<TrendEntry>>, int> {
  const TrendDataForYearFamily._()
      : super(
          retry: null,
          name: r'trendDataForYearProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Trend data for a full financial [year] (by-period aggregates).

  TrendDataForYearProvider call(
    int year,
  ) =>
      TrendDataForYearProvider._(argument: year, from: this);

  @override
  String toString() => r'trendDataForYearProvider';
}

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

@ProviderFor(netWorthTrend)
const netWorthTrendProvider = NetWorthTrendFamily._();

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

final class NetWorthTrendProvider extends $FunctionalProvider<
        AsyncValue<List<NetWorthEntry>>,
        List<NetWorthEntry>,
        FutureOr<List<NetWorthEntry>>>
    with
        $FutureModifier<List<NetWorthEntry>>,
        $FutureProvider<List<NetWorthEntry>> {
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
  const NetWorthTrendProvider._(
      {required NetWorthTrendFamily super.from, required int super.argument})
      : super(
          retry: null,
          name: r'netWorthTrendProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$netWorthTrendHash();

  @override
  String toString() {
    return r'netWorthTrendProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<NetWorthEntry>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<NetWorthEntry>> create(Ref ref) {
    final argument = this.argument as int;
    return netWorthTrend(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is NetWorthTrendProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$netWorthTrendHash() => r'4ce123ce556c2c29ec704f44d24359aa80b21474';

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

final class NetWorthTrendFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<NetWorthEntry>>, int> {
  const NetWorthTrendFamily._()
      : super(
          retry: null,
          name: r'netWorthTrendProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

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

  NetWorthTrendProvider call(
    int year,
  ) =>
      NetWorthTrendProvider._(argument: year, from: this);

  @override
  String toString() => r'netWorthTrendProvider';
}

/// Top budgets for dashboard — sorted by urgency (over-budget first, then highest ratio).

@ProviderFor(dashboardBudgets)
const dashboardBudgetsProvider = DashboardBudgetsProvider._();

/// Top budgets for dashboard — sorted by urgency (over-budget first, then highest ratio).

final class DashboardBudgetsProvider extends $FunctionalProvider<
        AsyncValue<List<BudgetProgressItem>>,
        List<BudgetProgressItem>,
        FutureOr<List<BudgetProgressItem>>>
    with
        $FutureModifier<List<BudgetProgressItem>>,
        $FutureProvider<List<BudgetProgressItem>> {
  /// Top budgets for dashboard — sorted by urgency (over-budget first, then highest ratio).
  const DashboardBudgetsProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'dashboardBudgetsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$dashboardBudgetsHash();

  @$internal
  @override
  $FutureProviderElement<List<BudgetProgressItem>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<BudgetProgressItem>> create(Ref ref) {
    return dashboardBudgets(ref);
  }
}

String _$dashboardBudgetsHash() => r'dbdabd985553f9ef71c001558d03e4a637d1280b';

/// Map of category_id → category name (active categories only).

@ProviderFor(categoryNameMap)
const categoryNameMapProvider = CategoryNameMapProvider._();

/// Map of category_id → category name (active categories only).

final class CategoryNameMapProvider extends $FunctionalProvider<
        AsyncValue<Map<String, String>>,
        Map<String, String>,
        FutureOr<Map<String, String>>>
    with
        $FutureModifier<Map<String, String>>,
        $FutureProvider<Map<String, String>> {
  /// Map of category_id → category name (active categories only).
  const CategoryNameMapProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'categoryNameMapProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$categoryNameMapHash();

  @$internal
  @override
  $FutureProviderElement<Map<String, String>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Map<String, String>> create(Ref ref) {
    return categoryNameMap(ref);
  }
}

String _$categoryNameMapHash() => r'21b8e87a3e46ce10266abbe4440f8c0ce4158b3e';

/// Investment KPI breakdown as of the period-end date:
/// total invested, goal-allocated, and unallocated amounts.

@ProviderFor(investmentKpis)
const investmentKpisProvider = InvestmentKpisFamily._();

/// Investment KPI breakdown as of the period-end date:
/// total invested, goal-allocated, and unallocated amounts.

final class InvestmentKpisProvider extends $FunctionalProvider<
        AsyncValue<InvestmentKpisData>,
        InvestmentKpisData,
        FutureOr<InvestmentKpisData>>
    with
        $FutureModifier<InvestmentKpisData>,
        $FutureProvider<InvestmentKpisData> {
  /// Investment KPI breakdown as of the period-end date:
  /// total invested, goal-allocated, and unallocated amounts.
  const InvestmentKpisProvider._(
      {required InvestmentKpisFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'investmentKpisProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$investmentKpisHash();

  @override
  String toString() {
    return r'investmentKpisProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<InvestmentKpisData> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<InvestmentKpisData> create(Ref ref) {
    final argument = this.argument as String;
    return investmentKpis(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is InvestmentKpisProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$investmentKpisHash() => r'20a20ba87d5e44550646268fb224f3887edc553f';

/// Investment KPI breakdown as of the period-end date:
/// total invested, goal-allocated, and unallocated amounts.

final class InvestmentKpisFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<InvestmentKpisData>, String> {
  const InvestmentKpisFamily._()
      : super(
          retry: null,
          name: r'investmentKpisProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Investment KPI breakdown as of the period-end date:
  /// total invested, goal-allocated, and unallocated amounts.

  InvestmentKpisProvider call(
    String periodCode,
  ) =>
      InvestmentKpisProvider._(argument: periodCode, from: this);

  @override
  String toString() => r'investmentKpisProvider';
}
