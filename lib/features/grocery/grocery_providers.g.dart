// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'grocery_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(groceryItems)
const groceryItemsProvider = GroceryItemsFamily._();

final class GroceryItemsProvider extends $FunctionalProvider<
        AsyncValue<List<GroceryItem>>,
        List<GroceryItem>,
        FutureOr<List<GroceryItem>>>
    with
        $FutureModifier<List<GroceryItem>>,
        $FutureProvider<List<GroceryItem>> {
  const GroceryItemsProvider._(
      {required GroceryItemsFamily super.from, required String? super.argument})
      : super(
          retry: null,
          name: r'groceryItemsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$groceryItemsHash();

  @override
  String toString() {
    return r'groceryItemsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<GroceryItem>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<GroceryItem>> create(Ref ref) {
    final argument = this.argument as String?;
    return groceryItems(
      ref,
      searchText: argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is GroceryItemsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$groceryItemsHash() => r'caa42af976912b7bbddb56265bcb5f3778ec2346';

final class GroceryItemsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<GroceryItem>>, String?> {
  const GroceryItemsFamily._()
      : super(
          retry: null,
          name: r'groceryItemsProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  GroceryItemsProvider call({
    String? searchText,
  }) =>
      GroceryItemsProvider._(argument: searchText, from: this);

  @override
  String toString() => r'groceryItemsProvider';
}

@ProviderFor(groceryCategories)
const groceryCategoriesProvider = GroceryCategoriesProvider._();

final class GroceryCategoriesProvider extends $FunctionalProvider<
        AsyncValue<List<String>>, List<String>, FutureOr<List<String>>>
    with $FutureModifier<List<String>>, $FutureProvider<List<String>> {
  const GroceryCategoriesProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'groceryCategoriesProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$groceryCategoriesHash();

  @$internal
  @override
  $FutureProviderElement<List<String>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<String>> create(Ref ref) {
    return groceryCategories(ref);
  }
}

String _$groceryCategoriesHash() => r'1ccb96d4cb58b9b17b8061a7d6fd09a55f82af43';
