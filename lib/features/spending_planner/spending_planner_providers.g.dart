// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'spending_planner_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(bucketLists)
const bucketListsProvider = BucketListsFamily._();

final class BucketListsProvider extends $FunctionalProvider<
        AsyncValue<List<BucketListProgress>>,
        List<BucketListProgress>,
        FutureOr<List<BucketListProgress>>>
    with
        $FutureModifier<List<BucketListProgress>>,
        $FutureProvider<List<BucketListProgress>> {
  const BucketListsProvider._(
      {required BucketListsFamily super.from, required bool super.argument})
      : super(
          retry: null,
          name: r'bucketListsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$bucketListsHash();

  @override
  String toString() {
    return r'bucketListsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<BucketListProgress>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<BucketListProgress>> create(Ref ref) {
    final argument = this.argument as bool;
    return bucketLists(
      ref,
      includeArchived: argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is BucketListsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$bucketListsHash() => r'1156a9230c6f684df7cf483462c21bbe3f885a9b';

final class BucketListsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<BucketListProgress>>, bool> {
  const BucketListsFamily._()
      : super(
          retry: null,
          name: r'bucketListsProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  BucketListsProvider call({
    bool includeArchived = true,
  }) =>
      BucketListsProvider._(argument: includeArchived, from: this);

  @override
  String toString() => r'bucketListsProvider';
}

@ProviderFor(bucketListDetail)
const bucketListDetailProvider = BucketListDetailFamily._();

final class BucketListDetailProvider extends $FunctionalProvider<
        AsyncValue<BucketListProgress?>,
        BucketListProgress?,
        FutureOr<BucketListProgress?>>
    with
        $FutureModifier<BucketListProgress?>,
        $FutureProvider<BucketListProgress?> {
  const BucketListDetailProvider._(
      {required BucketListDetailFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'bucketListDetailProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$bucketListDetailHash();

  @override
  String toString() {
    return r'bucketListDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<BucketListProgress?> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<BucketListProgress?> create(Ref ref) {
    final argument = this.argument as String;
    return bucketListDetail(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is BucketListDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$bucketListDetailHash() => r'3502d4984a4c6cd75ef88ae25cfba182828ab364';

final class BucketListDetailFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<BucketListProgress?>, String> {
  const BucketListDetailFamily._()
      : super(
          retry: null,
          name: r'bucketListDetailProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  BucketListDetailProvider call(
    String id,
  ) =>
      BucketListDetailProvider._(argument: id, from: this);

  @override
  String toString() => r'bucketListDetailProvider';
}

@ProviderFor(bucketListItems)
const bucketListItemsProvider = BucketListItemsFamily._();

final class BucketListItemsProvider extends $FunctionalProvider<
        AsyncValue<List<BucketListItem>>,
        List<BucketListItem>,
        FutureOr<List<BucketListItem>>>
    with
        $FutureModifier<List<BucketListItem>>,
        $FutureProvider<List<BucketListItem>> {
  const BucketListItemsProvider._(
      {required BucketListItemsFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'bucketListItemsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$bucketListItemsHash();

  @override
  String toString() {
    return r'bucketListItemsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<BucketListItem>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<BucketListItem>> create(Ref ref) {
    final argument = this.argument as String;
    return bucketListItems(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is BucketListItemsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$bucketListItemsHash() => r'6c0e42e6a2bd270db39a0a4c5002d656c3ea5818';

final class BucketListItemsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<BucketListItem>>, String> {
  const BucketListItemsFamily._()
      : super(
          retry: null,
          name: r'bucketListItemsProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  BucketListItemsProvider call(
    String id,
  ) =>
      BucketListItemsProvider._(argument: id, from: this);

  @override
  String toString() => r'bucketListItemsProvider';
}

@ProviderFor(bucketListTypes)
const bucketListTypesProvider = BucketListTypesProvider._();

final class BucketListTypesProvider extends $FunctionalProvider<
        AsyncValue<List<String>>, List<String>, FutureOr<List<String>>>
    with $FutureModifier<List<String>>, $FutureProvider<List<String>> {
  const BucketListTypesProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'bucketListTypesProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$bucketListTypesHash();

  @$internal
  @override
  $FutureProviderElement<List<String>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<String>> create(Ref ref) {
    return bucketListTypes(ref);
  }
}

String _$bucketListTypesHash() => r'7109481d002a9171dff8ca0c90c46fedd962ee30';

@ProviderFor(bucketListCategorySpend)
const bucketListCategorySpendProvider = BucketListCategorySpendFamily._();

final class BucketListCategorySpendProvider extends $FunctionalProvider<
        AsyncValue<List<BucketListCategorySpend>>,
        List<BucketListCategorySpend>,
        FutureOr<List<BucketListCategorySpend>>>
    with
        $FutureModifier<List<BucketListCategorySpend>>,
        $FutureProvider<List<BucketListCategorySpend>> {
  const BucketListCategorySpendProvider._(
      {required BucketListCategorySpendFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'bucketListCategorySpendProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$bucketListCategorySpendHash();

  @override
  String toString() {
    return r'bucketListCategorySpendProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<BucketListCategorySpend>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<BucketListCategorySpend>> create(Ref ref) {
    final argument = this.argument as String;
    return bucketListCategorySpend(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is BucketListCategorySpendProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$bucketListCategorySpendHash() =>
    r'cd6065bb59a59b503ade06d202a4c8126a9d7d1f';

final class BucketListCategorySpendFamily extends $Family
    with
        $FunctionalFamilyOverride<FutureOr<List<BucketListCategorySpend>>,
            String> {
  const BucketListCategorySpendFamily._()
      : super(
          retry: null,
          name: r'bucketListCategorySpendProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  BucketListCategorySpendProvider call(
    String id,
  ) =>
      BucketListCategorySpendProvider._(argument: id, from: this);

  @override
  String toString() => r'bucketListCategorySpendProvider';
}

@ProviderFor(bucketListTransactions)
const bucketListTransactionsProvider = BucketListTransactionsFamily._();

final class BucketListTransactionsProvider extends $FunctionalProvider<
        AsyncValue<List<TransactionItem>>,
        List<TransactionItem>,
        FutureOr<List<TransactionItem>>>
    with
        $FutureModifier<List<TransactionItem>>,
        $FutureProvider<List<TransactionItem>> {
  const BucketListTransactionsProvider._(
      {required BucketListTransactionsFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'bucketListTransactionsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$bucketListTransactionsHash();

  @override
  String toString() {
    return r'bucketListTransactionsProvider'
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
    return bucketListTransactions(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is BucketListTransactionsProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$bucketListTransactionsHash() =>
    r'b35aa0c8a03df7e905167e4c862753e3f6bc045d';

final class BucketListTransactionsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<TransactionItem>>, String> {
  const BucketListTransactionsFamily._()
      : super(
          retry: null,
          name: r'bucketListTransactionsProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  BucketListTransactionsProvider call(
    String id,
  ) =>
      BucketListTransactionsProvider._(argument: id, from: this);

  @override
  String toString() => r'bucketListTransactionsProvider';
}
