// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'investment_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(allInvestments)
const allInvestmentsProvider = AllInvestmentsProvider._();

final class AllInvestmentsProvider extends $FunctionalProvider<
        AsyncValue<List<InvestmentItem>>,
        List<InvestmentItem>,
        FutureOr<List<InvestmentItem>>>
    with
        $FutureModifier<List<InvestmentItem>>,
        $FutureProvider<List<InvestmentItem>> {
  const AllInvestmentsProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'allInvestmentsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$allInvestmentsHash();

  @$internal
  @override
  $FutureProviderElement<List<InvestmentItem>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<InvestmentItem>> create(Ref ref) {
    return allInvestments(ref);
  }
}

String _$allInvestmentsHash() => r'fb5b1fd4d922b031a5628448f0e0b5959f11dce9';

@ProviderFor(instrumentSummary)
const instrumentSummaryProvider = InstrumentSummaryProvider._();

final class InstrumentSummaryProvider extends $FunctionalProvider<
        AsyncValue<List<InstrumentSummaryItem>>,
        List<InstrumentSummaryItem>,
        FutureOr<List<InstrumentSummaryItem>>>
    with
        $FutureModifier<List<InstrumentSummaryItem>>,
        $FutureProvider<List<InstrumentSummaryItem>> {
  const InstrumentSummaryProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'instrumentSummaryProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$instrumentSummaryHash();

  @$internal
  @override
  $FutureProviderElement<List<InstrumentSummaryItem>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<InstrumentSummaryItem>> create(Ref ref) {
    return instrumentSummary(ref);
  }
}

String _$instrumentSummaryHash() => r'105cad01569bdff80d7c5fb3a509e6951eb2c343';

@ProviderFor(investmentKpiTotal)
const investmentKpiTotalProvider = InvestmentKpiTotalProvider._();

final class InvestmentKpiTotalProvider
    extends $FunctionalProvider<AsyncValue<int>, int, FutureOr<int>>
    with $FutureModifier<int>, $FutureProvider<int> {
  const InvestmentKpiTotalProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'investmentKpiTotalProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$investmentKpiTotalHash();

  @$internal
  @override
  $FutureProviderElement<int> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int> create(Ref ref) {
    return investmentKpiTotal(ref);
  }
}

String _$investmentKpiTotalHash() =>
    r'add00d31e648f7f861ba949a6f1d2d8fe645453c';

@ProviderFor(investmentKpiAllocated)
const investmentKpiAllocatedProvider = InvestmentKpiAllocatedProvider._();

final class InvestmentKpiAllocatedProvider
    extends $FunctionalProvider<AsyncValue<int>, int, FutureOr<int>>
    with $FutureModifier<int>, $FutureProvider<int> {
  const InvestmentKpiAllocatedProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'investmentKpiAllocatedProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$investmentKpiAllocatedHash();

  @$internal
  @override
  $FutureProviderElement<int> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int> create(Ref ref) {
    return investmentKpiAllocated(ref);
  }
}

String _$investmentKpiAllocatedHash() =>
    r'3d06cd68e4ecd4b5b32b040962941e16fd4e91ab';

@ProviderFor(allRecords)
const allRecordsProvider = AllRecordsProvider._();

final class AllRecordsProvider extends $FunctionalProvider<
        AsyncValue<List<InvestmentRecordItem>>,
        List<InvestmentRecordItem>,
        FutureOr<List<InvestmentRecordItem>>>
    with
        $FutureModifier<List<InvestmentRecordItem>>,
        $FutureProvider<List<InvestmentRecordItem>> {
  const AllRecordsProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'allRecordsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$allRecordsHash();

  @$internal
  @override
  $FutureProviderElement<List<InvestmentRecordItem>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<InvestmentRecordItem>> create(Ref ref) {
    return allRecords(ref);
  }
}

String _$allRecordsHash() => r'c11539f11b547d364923a4671557a55f7a935e8b';

@ProviderFor(recordsForPeriod)
const recordsForPeriodProvider = RecordsForPeriodFamily._();

final class RecordsForPeriodProvider extends $FunctionalProvider<
        AsyncValue<List<InvestmentRecordItem>>,
        List<InvestmentRecordItem>,
        FutureOr<List<InvestmentRecordItem>>>
    with
        $FutureModifier<List<InvestmentRecordItem>>,
        $FutureProvider<List<InvestmentRecordItem>> {
  const RecordsForPeriodProvider._(
      {required RecordsForPeriodFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'recordsForPeriodProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$recordsForPeriodHash();

  @override
  String toString() {
    return r'recordsForPeriodProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<InvestmentRecordItem>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<InvestmentRecordItem>> create(Ref ref) {
    final argument = this.argument as String;
    return recordsForPeriod(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RecordsForPeriodProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recordsForPeriodHash() => r'6e8b33a11a39e59cf46d1b015115c9d3268e522a';

final class RecordsForPeriodFamily extends $Family
    with
        $FunctionalFamilyOverride<FutureOr<List<InvestmentRecordItem>>,
            String> {
  const RecordsForPeriodFamily._()
      : super(
          retry: null,
          name: r'recordsForPeriodProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  RecordsForPeriodProvider call(
    String periodCode,
  ) =>
      RecordsForPeriodProvider._(argument: periodCode, from: this);

  @override
  String toString() => r'recordsForPeriodProvider';
}

@ProviderFor(recordsForYear)
const recordsForYearProvider = RecordsForYearFamily._();

final class RecordsForYearProvider extends $FunctionalProvider<
        AsyncValue<List<InvestmentRecordItem>>,
        List<InvestmentRecordItem>,
        FutureOr<List<InvestmentRecordItem>>>
    with
        $FutureModifier<List<InvestmentRecordItem>>,
        $FutureProvider<List<InvestmentRecordItem>> {
  const RecordsForYearProvider._(
      {required RecordsForYearFamily super.from, required int super.argument})
      : super(
          retry: null,
          name: r'recordsForYearProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$recordsForYearHash();

  @override
  String toString() {
    return r'recordsForYearProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<InvestmentRecordItem>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<InvestmentRecordItem>> create(Ref ref) {
    final argument = this.argument as int;
    return recordsForYear(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RecordsForYearProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recordsForYearHash() => r'71fbab37da69c51e46f8941bb3eedd59e2b5cf5d';

final class RecordsForYearFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<InvestmentRecordItem>>, int> {
  const RecordsForYearFamily._()
      : super(
          retry: null,
          name: r'recordsForYearProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  RecordsForYearProvider call(
    int year,
  ) =>
      RecordsForYearProvider._(argument: year, from: this);

  @override
  String toString() => r'recordsForYearProvider';
}

@ProviderFor(activeGoals)
const activeGoalsProvider = ActiveGoalsProvider._();

final class ActiveGoalsProvider extends $FunctionalProvider<
        AsyncValue<List<GoalItem>>, List<GoalItem>, FutureOr<List<GoalItem>>>
    with $FutureModifier<List<GoalItem>>, $FutureProvider<List<GoalItem>> {
  const ActiveGoalsProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'activeGoalsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$activeGoalsHash();

  @$internal
  @override
  $FutureProviderElement<List<GoalItem>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<GoalItem>> create(Ref ref) {
    return activeGoals(ref);
  }
}

String _$activeGoalsHash() => r'd66e6d3f073b9182f6639586576c12a725fe98de';
