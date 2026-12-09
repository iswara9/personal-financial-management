// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(transactionsForPeriod)
const transactionsForPeriodProvider = TransactionsForPeriodFamily._();

final class TransactionsForPeriodProvider extends $FunctionalProvider<
        AsyncValue<List<TransactionItem>>,
        List<TransactionItem>,
        FutureOr<List<TransactionItem>>>
    with
        $FutureModifier<List<TransactionItem>>,
        $FutureProvider<List<TransactionItem>> {
  const TransactionsForPeriodProvider._(
      {required TransactionsForPeriodFamily super.from,
      required (
        String, {
        String? typeFilter,
        String? categoryId,
        String? searchText,
      })
          super.argument})
      : super(
          retry: null,
          name: r'transactionsForPeriodProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$transactionsForPeriodHash();

  @override
  String toString() {
    return r'transactionsForPeriodProvider'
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
      String? typeFilter,
      String? categoryId,
      String? searchText,
    });
    return transactionsForPeriod(
      ref,
      argument.$1,
      typeFilter: argument.typeFilter,
      categoryId: argument.categoryId,
      searchText: argument.searchText,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TransactionsForPeriodProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$transactionsForPeriodHash() =>
    r'22f6890947dbe9747621081431e577358d2856e4';

final class TransactionsForPeriodFamily extends $Family
    with
        $FunctionalFamilyOverride<
            FutureOr<List<TransactionItem>>,
            (
              String, {
              String? typeFilter,
              String? categoryId,
              String? searchText,
            })> {
  const TransactionsForPeriodFamily._()
      : super(
          retry: null,
          name: r'transactionsForPeriodProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  TransactionsForPeriodProvider call(
    String periodCode, {
    String? typeFilter,
    String? categoryId,
    String? searchText,
  }) =>
      TransactionsForPeriodProvider._(argument: (
        periodCode,
        typeFilter: typeFilter,
        categoryId: categoryId,
        searchText: searchText,
      ), from: this);

  @override
  String toString() => r'transactionsForPeriodProvider';
}

@ProviderFor(categoriesByType)
const categoriesByTypeProvider = CategoriesByTypeFamily._();

final class CategoriesByTypeProvider extends $FunctionalProvider<
        AsyncValue<List<CategoryItem>>,
        List<CategoryItem>,
        FutureOr<List<CategoryItem>>>
    with
        $FutureModifier<List<CategoryItem>>,
        $FutureProvider<List<CategoryItem>> {
  const CategoriesByTypeProvider._(
      {required CategoriesByTypeFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'categoriesByTypeProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$categoriesByTypeHash();

  @override
  String toString() {
    return r'categoriesByTypeProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<CategoryItem>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<CategoryItem>> create(Ref ref) {
    final argument = this.argument as String;
    return categoriesByType(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CategoriesByTypeProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$categoriesByTypeHash() => r'997b43cf138ada1c9e2da59ca0105bc236c5296f';

final class CategoriesByTypeFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<CategoryItem>>, String> {
  const CategoriesByTypeFamily._()
      : super(
          retry: null,
          name: r'categoriesByTypeProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  CategoriesByTypeProvider call(
    String type,
  ) =>
      CategoriesByTypeProvider._(argument: type, from: this);

  @override
  String toString() => r'categoriesByTypeProvider';
}

@ProviderFor(subcategoriesForCategory)
const subcategoriesForCategoryProvider = SubcategoriesForCategoryFamily._();

final class SubcategoriesForCategoryProvider extends $FunctionalProvider<
        AsyncValue<List<SubcategoryItem>>,
        List<SubcategoryItem>,
        FutureOr<List<SubcategoryItem>>>
    with
        $FutureModifier<List<SubcategoryItem>>,
        $FutureProvider<List<SubcategoryItem>> {
  const SubcategoriesForCategoryProvider._(
      {required SubcategoriesForCategoryFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'subcategoriesForCategoryProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$subcategoriesForCategoryHash();

  @override
  String toString() {
    return r'subcategoriesForCategoryProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<SubcategoryItem>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<SubcategoryItem>> create(Ref ref) {
    final argument = this.argument as String;
    return subcategoriesForCategory(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SubcategoriesForCategoryProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$subcategoriesForCategoryHash() =>
    r'ddedc7c2ed5c97ef63bfbcefd96de3c32438ce36';

final class SubcategoriesForCategoryFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<SubcategoryItem>>, String> {
  const SubcategoriesForCategoryFamily._()
      : super(
          retry: null,
          name: r'subcategoriesForCategoryProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  SubcategoriesForCategoryProvider call(
    String categoryId,
  ) =>
      SubcategoriesForCategoryProvider._(argument: categoryId, from: this);

  @override
  String toString() => r'subcategoriesForCategoryProvider';
}

@ProviderFor(recurringRules)
const recurringRulesProvider = RecurringRulesProvider._();

final class RecurringRulesProvider extends $FunctionalProvider<
        AsyncValue<List<RecurringRuleItem>>,
        List<RecurringRuleItem>,
        FutureOr<List<RecurringRuleItem>>>
    with
        $FutureModifier<List<RecurringRuleItem>>,
        $FutureProvider<List<RecurringRuleItem>> {
  const RecurringRulesProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'recurringRulesProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$recurringRulesHash();

  @$internal
  @override
  $FutureProviderElement<List<RecurringRuleItem>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<RecurringRuleItem>> create(Ref ref) {
    return recurringRules(ref);
  }
}

String _$recurringRulesHash() => r'4a6d92d1a79c637d30e1bcaf9e46cdd901999647';

/// What the income / expense cards are made of, for the breakdown sheet.

@ProviderFor(flowBreakdown)
const flowBreakdownProvider = FlowBreakdownFamily._();

/// What the income / expense cards are made of, for the breakdown sheet.

final class FlowBreakdownProvider extends $FunctionalProvider<
        AsyncValue<List<FlowBreakdownRow>>,
        List<FlowBreakdownRow>,
        FutureOr<List<FlowBreakdownRow>>>
    with
        $FutureModifier<List<FlowBreakdownRow>>,
        $FutureProvider<List<FlowBreakdownRow>> {
  /// What the income / expense cards are made of, for the breakdown sheet.
  const FlowBreakdownProvider._(
      {required FlowBreakdownFamily super.from, required String super.argument})
      : super(
          retry: null,
          name: r'flowBreakdownProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$flowBreakdownHash();

  @override
  String toString() {
    return r'flowBreakdownProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<FlowBreakdownRow>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<FlowBreakdownRow>> create(Ref ref) {
    final argument = this.argument as String;
    return flowBreakdown(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is FlowBreakdownProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$flowBreakdownHash() => r'e25f090995d1f1a4d1ac91d36636495cd04df557';

/// What the income / expense cards are made of, for the breakdown sheet.

final class FlowBreakdownFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<FlowBreakdownRow>>, String> {
  const FlowBreakdownFamily._()
      : super(
          retry: null,
          name: r'flowBreakdownProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// What the income / expense cards are made of, for the breakdown sheet.

  FlowBreakdownProvider call(
    String periodCode,
  ) =>
      FlowBreakdownProvider._(argument: periodCode, from: this);

  @override
  String toString() => r'flowBreakdownProvider';
}

@ProviderFor(flowBreakdownForYear)
const flowBreakdownForYearProvider = FlowBreakdownForYearFamily._();

final class FlowBreakdownForYearProvider extends $FunctionalProvider<
        AsyncValue<List<FlowBreakdownRow>>,
        List<FlowBreakdownRow>,
        FutureOr<List<FlowBreakdownRow>>>
    with
        $FutureModifier<List<FlowBreakdownRow>>,
        $FutureProvider<List<FlowBreakdownRow>> {
  const FlowBreakdownForYearProvider._(
      {required FlowBreakdownForYearFamily super.from,
      required int super.argument})
      : super(
          retry: null,
          name: r'flowBreakdownForYearProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$flowBreakdownForYearHash();

  @override
  String toString() {
    return r'flowBreakdownForYearProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<FlowBreakdownRow>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<FlowBreakdownRow>> create(Ref ref) {
    final argument = this.argument as int;
    return flowBreakdownForYear(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is FlowBreakdownForYearProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$flowBreakdownForYearHash() =>
    r'32780508d18cad9e4679670666f92a097979156f';

final class FlowBreakdownForYearFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<FlowBreakdownRow>>, int> {
  const FlowBreakdownForYearFamily._()
      : super(
          retry: null,
          name: r'flowBreakdownForYearProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  FlowBreakdownForYearProvider call(
    int year,
  ) =>
      FlowBreakdownForYearProvider._(argument: year, from: this);

  @override
  String toString() => r'flowBreakdownForYearProvider';
}

@ProviderFor(transactionKpis)
const transactionKpisProvider = TransactionKpisFamily._();

final class TransactionKpisProvider extends $FunctionalProvider<
        AsyncValue<TransactionKpisData>,
        TransactionKpisData,
        FutureOr<TransactionKpisData>>
    with
        $FutureModifier<TransactionKpisData>,
        $FutureProvider<TransactionKpisData> {
  const TransactionKpisProvider._(
      {required TransactionKpisFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'transactionKpisProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$transactionKpisHash();

  @override
  String toString() {
    return r'transactionKpisProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<TransactionKpisData> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<TransactionKpisData> create(Ref ref) {
    final argument = this.argument as String;
    return transactionKpis(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TransactionKpisProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$transactionKpisHash() => r'5f04edc067eb7952a158527cdb33db207062348e';

final class TransactionKpisFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<TransactionKpisData>, String> {
  const TransactionKpisFamily._()
      : super(
          retry: null,
          name: r'transactionKpisProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  TransactionKpisProvider call(
    String periodCode,
  ) =>
      TransactionKpisProvider._(argument: periodCode, from: this);

  @override
  String toString() => r'transactionKpisProvider';
}

@ProviderFor(transactionsForYear)
const transactionsForYearProvider = TransactionsForYearFamily._();

final class TransactionsForYearProvider extends $FunctionalProvider<
        AsyncValue<List<TransactionItem>>,
        List<TransactionItem>,
        FutureOr<List<TransactionItem>>>
    with
        $FutureModifier<List<TransactionItem>>,
        $FutureProvider<List<TransactionItem>> {
  const TransactionsForYearProvider._(
      {required TransactionsForYearFamily super.from,
      required (
        int, {
        String? searchText,
      })
          super.argument})
      : super(
          retry: null,
          name: r'transactionsForYearProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$transactionsForYearHash();

  @override
  String toString() {
    return r'transactionsForYearProvider'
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
      String? searchText,
    });
    return transactionsForYear(
      ref,
      argument.$1,
      searchText: argument.searchText,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TransactionsForYearProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$transactionsForYearHash() =>
    r'eeed6aceaa50b34c1c20e5f3b690305077544b44';

final class TransactionsForYearFamily extends $Family
    with
        $FunctionalFamilyOverride<
            FutureOr<List<TransactionItem>>,
            (
              int, {
              String? searchText,
            })> {
  const TransactionsForYearFamily._()
      : super(
          retry: null,
          name: r'transactionsForYearProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  TransactionsForYearProvider call(
    int year, {
    String? searchText,
  }) =>
      TransactionsForYearProvider._(argument: (
        year,
        searchText: searchText,
      ), from: this);

  @override
  String toString() => r'transactionsForYearProvider';
}

@ProviderFor(transactionKpisForYear)
const transactionKpisForYearProvider = TransactionKpisForYearFamily._();

final class TransactionKpisForYearProvider extends $FunctionalProvider<
        AsyncValue<TransactionKpisData>,
        TransactionKpisData,
        FutureOr<TransactionKpisData>>
    with
        $FutureModifier<TransactionKpisData>,
        $FutureProvider<TransactionKpisData> {
  const TransactionKpisForYearProvider._(
      {required TransactionKpisForYearFamily super.from,
      required int super.argument})
      : super(
          retry: null,
          name: r'transactionKpisForYearProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$transactionKpisForYearHash();

  @override
  String toString() {
    return r'transactionKpisForYearProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<TransactionKpisData> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<TransactionKpisData> create(Ref ref) {
    final argument = this.argument as int;
    return transactionKpisForYear(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TransactionKpisForYearProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$transactionKpisForYearHash() =>
    r'7ddbf528287aeae38365f311058bba74727d231e';

final class TransactionKpisForYearFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<TransactionKpisData>, int> {
  const TransactionKpisForYearFamily._()
      : super(
          retry: null,
          name: r'transactionKpisForYearProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  TransactionKpisForYearProvider call(
    int year,
  ) =>
      TransactionKpisForYearProvider._(argument: year, from: this);

  @override
  String toString() => r'transactionKpisForYearProvider';
}
