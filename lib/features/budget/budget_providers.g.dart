// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(allBudgetProgress)
const allBudgetProgressProvider = AllBudgetProgressProvider._();

final class AllBudgetProgressProvider extends $FunctionalProvider<
        AsyncValue<List<BudgetProgressItem>>,
        List<BudgetProgressItem>,
        FutureOr<List<BudgetProgressItem>>>
    with
        $FutureModifier<List<BudgetProgressItem>>,
        $FutureProvider<List<BudgetProgressItem>> {
  const AllBudgetProgressProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'allBudgetProgressProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$allBudgetProgressHash();

  @$internal
  @override
  $FutureProviderElement<List<BudgetProgressItem>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<BudgetProgressItem>> create(Ref ref) {
    return allBudgetProgress(ref);
  }
}

String _$allBudgetProgressHash() => r'6a4eb08319c243c01d4f921da02441a1519562dd';
