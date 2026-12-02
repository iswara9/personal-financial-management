// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'goal_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(allGoalProgress)
const allGoalProgressProvider = AllGoalProgressFamily._();

final class AllGoalProgressProvider extends $FunctionalProvider<
        AsyncValue<List<GoalProgress>>,
        List<GoalProgress>,
        FutureOr<List<GoalProgress>>>
    with
        $FutureModifier<List<GoalProgress>>,
        $FutureProvider<List<GoalProgress>> {
  const AllGoalProgressProvider._(
      {required AllGoalProgressFamily super.from, required bool super.argument})
      : super(
          retry: null,
          name: r'allGoalProgressProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$allGoalProgressHash();

  @override
  String toString() {
    return r'allGoalProgressProvider'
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
    return allGoalProgress(
      ref,
      includeCompleted: argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AllGoalProgressProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$allGoalProgressHash() => r'bc4ebf0f807edf1aeea91cb76193219b7cb9bf19';

final class AllGoalProgressFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<GoalProgress>>, bool> {
  const AllGoalProgressFamily._()
      : super(
          retry: null,
          name: r'allGoalProgressProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  AllGoalProgressProvider call({
    bool includeCompleted = false,
  }) =>
      AllGoalProgressProvider._(argument: includeCompleted, from: this);

  @override
  String toString() => r'allGoalProgressProvider';
}

@ProviderFor(goalSummary)
const goalSummaryProvider = GoalSummaryProvider._();

final class GoalSummaryProvider extends $FunctionalProvider<
        AsyncValue<GoalSummaryData>, GoalSummaryData, FutureOr<GoalSummaryData>>
    with $FutureModifier<GoalSummaryData>, $FutureProvider<GoalSummaryData> {
  const GoalSummaryProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'goalSummaryProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$goalSummaryHash();

  @$internal
  @override
  $FutureProviderElement<GoalSummaryData> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<GoalSummaryData> create(Ref ref) {
    return goalSummary(ref);
  }
}

String _$goalSummaryHash() => r'3afd8edc3f9e0827590e524891247e25b1f860ec';
