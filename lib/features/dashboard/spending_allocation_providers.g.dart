// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'spending_allocation_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(spendingAllocation)
const spendingAllocationProvider = SpendingAllocationFamily._();

final class SpendingAllocationProvider extends $FunctionalProvider<
        AsyncValue<SpendingAllocation>,
        SpendingAllocation,
        FutureOr<SpendingAllocation>>
    with
        $FutureModifier<SpendingAllocation>,
        $FutureProvider<SpendingAllocation> {
  const SpendingAllocationProvider._(
      {required SpendingAllocationFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'spendingAllocationProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$spendingAllocationHash();

  @override
  String toString() {
    return r'spendingAllocationProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<SpendingAllocation> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<SpendingAllocation> create(Ref ref) {
    final argument = this.argument as String;
    return spendingAllocation(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SpendingAllocationProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$spendingAllocationHash() =>
    r'33137c73bfc5d6b58147e2e06eca95b31192f832';

final class SpendingAllocationFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<SpendingAllocation>, String> {
  const SpendingAllocationFamily._()
      : super(
          retry: null,
          name: r'spendingAllocationProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  SpendingAllocationProvider call(
    String periodCode,
  ) =>
      SpendingAllocationProvider._(argument: periodCode, from: this);

  @override
  String toString() => r'spendingAllocationProvider';
}

@ProviderFor(spendingAllocationForYear)
const spendingAllocationForYearProvider = SpendingAllocationForYearFamily._();

final class SpendingAllocationForYearProvider extends $FunctionalProvider<
        AsyncValue<SpendingAllocation>,
        SpendingAllocation,
        FutureOr<SpendingAllocation>>
    with
        $FutureModifier<SpendingAllocation>,
        $FutureProvider<SpendingAllocation> {
  const SpendingAllocationForYearProvider._(
      {required SpendingAllocationForYearFamily super.from,
      required int super.argument})
      : super(
          retry: null,
          name: r'spendingAllocationForYearProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$spendingAllocationForYearHash();

  @override
  String toString() {
    return r'spendingAllocationForYearProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<SpendingAllocation> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<SpendingAllocation> create(Ref ref) {
    final argument = this.argument as int;
    return spendingAllocationForYear(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SpendingAllocationForYearProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$spendingAllocationForYearHash() =>
    r'3caa9ee3bcb2d7335793841963bf814277b4d399';

final class SpendingAllocationForYearFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<SpendingAllocation>, int> {
  const SpendingAllocationForYearFamily._()
      : super(
          retry: null,
          name: r'spendingAllocationForYearProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  SpendingAllocationForYearProvider call(
    int year,
  ) =>
      SpendingAllocationForYearProvider._(argument: year, from: this);

  @override
  String toString() => r'spendingAllocationForYearProvider';
}

@ProviderFor(spendingBreakdown)
const spendingBreakdownProvider = SpendingBreakdownFamily._();

final class SpendingBreakdownProvider extends $FunctionalProvider<
        AsyncValue<List<BucketCategorySpend>>,
        List<BucketCategorySpend>,
        FutureOr<List<BucketCategorySpend>>>
    with
        $FutureModifier<List<BucketCategorySpend>>,
        $FutureProvider<List<BucketCategorySpend>> {
  const SpendingBreakdownProvider._(
      {required SpendingBreakdownFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'spendingBreakdownProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$spendingBreakdownHash();

  @override
  String toString() {
    return r'spendingBreakdownProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<BucketCategorySpend>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<BucketCategorySpend>> create(Ref ref) {
    final argument = this.argument as String;
    return spendingBreakdown(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SpendingBreakdownProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$spendingBreakdownHash() => r'd2fb28b4876a68bfba218fad9fe7bf9e93245acc';

final class SpendingBreakdownFamily extends $Family
    with
        $FunctionalFamilyOverride<FutureOr<List<BucketCategorySpend>>, String> {
  const SpendingBreakdownFamily._()
      : super(
          retry: null,
          name: r'spendingBreakdownProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  SpendingBreakdownProvider call(
    String periodCode,
  ) =>
      SpendingBreakdownProvider._(argument: periodCode, from: this);

  @override
  String toString() => r'spendingBreakdownProvider';
}

@ProviderFor(spendingBreakdownForYear)
const spendingBreakdownForYearProvider = SpendingBreakdownForYearFamily._();

final class SpendingBreakdownForYearProvider extends $FunctionalProvider<
        AsyncValue<List<BucketCategorySpend>>,
        List<BucketCategorySpend>,
        FutureOr<List<BucketCategorySpend>>>
    with
        $FutureModifier<List<BucketCategorySpend>>,
        $FutureProvider<List<BucketCategorySpend>> {
  const SpendingBreakdownForYearProvider._(
      {required SpendingBreakdownForYearFamily super.from,
      required int super.argument})
      : super(
          retry: null,
          name: r'spendingBreakdownForYearProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$spendingBreakdownForYearHash();

  @override
  String toString() {
    return r'spendingBreakdownForYearProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<BucketCategorySpend>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<BucketCategorySpend>> create(Ref ref) {
    final argument = this.argument as int;
    return spendingBreakdownForYear(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SpendingBreakdownForYearProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$spendingBreakdownForYearHash() =>
    r'5fbbfe1323c50dc5511c8025ba9a770b92ba8c36';

final class SpendingBreakdownForYearFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<BucketCategorySpend>>, int> {
  const SpendingBreakdownForYearFamily._()
      : super(
          retry: null,
          name: r'spendingBreakdownForYearProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  SpendingBreakdownForYearProvider call(
    int year,
  ) =>
      SpendingBreakdownForYearProvider._(argument: year, from: this);

  @override
  String toString() => r'spendingBreakdownForYearProvider';
}

/// The bucket a transaction would inherit from the category chain, used by the
/// transaction form to decide whether to ask the user at all.

@ProviderFor(inheritedBucket)
const inheritedBucketProvider = InheritedBucketFamily._();

/// The bucket a transaction would inherit from the category chain, used by the
/// transaction form to decide whether to ask the user at all.

final class InheritedBucketProvider
    extends $FunctionalProvider<AsyncValue<String?>, String?, FutureOr<String?>>
    with $FutureModifier<String?>, $FutureProvider<String?> {
  /// The bucket a transaction would inherit from the category chain, used by the
  /// transaction form to decide whether to ask the user at all.
  const InheritedBucketProvider._(
      {required InheritedBucketFamily super.from,
      required ({
        String? categoryId,
        String? subcategoryId,
      })
          super.argument})
      : super(
          retry: null,
          name: r'inheritedBucketProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$inheritedBucketHash();

  @override
  String toString() {
    return r'inheritedBucketProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String?> create(Ref ref) {
    final argument = this.argument as ({
      String? categoryId,
      String? subcategoryId,
    });
    return inheritedBucket(
      ref,
      categoryId: argument.categoryId,
      subcategoryId: argument.subcategoryId,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is InheritedBucketProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$inheritedBucketHash() => r'46173028282875775de6ce79f6ddc7f41cbcbe9e';

/// The bucket a transaction would inherit from the category chain, used by the
/// transaction form to decide whether to ask the user at all.

final class InheritedBucketFamily extends $Family
    with
        $FunctionalFamilyOverride<
            FutureOr<String?>,
            ({
              String? categoryId,
              String? subcategoryId,
            })> {
  const InheritedBucketFamily._()
      : super(
          retry: null,
          name: r'inheritedBucketProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// The bucket a transaction would inherit from the category chain, used by the
  /// transaction form to decide whether to ask the user at all.

  InheritedBucketProvider call({
    String? categoryId,
    String? subcategoryId,
  }) =>
      InheritedBucketProvider._(argument: (
        categoryId: categoryId,
        subcategoryId: subcategoryId,
      ), from: this);

  @override
  String toString() => r'inheritedBucketProvider';
}
