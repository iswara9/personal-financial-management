import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/models/provider_types.dart';
import '../../providers/database_provider.dart';

part 'spending_allocation_providers.g.dart';

// Monthly / yearly pairs, matching the convention the other dashboard
// providers already use (xxx(periodCode) and xxxForYear(year)).

@riverpod
Future<SpendingAllocation> spendingAllocation(
  Ref ref,
  String periodCode,
) async {
  final db = ref.watch(databaseProvider);
  return db.spendingBucketDao.getSnapshot(periodCode: periodCode);
}

@riverpod
Future<SpendingAllocation> spendingAllocationForYear(Ref ref, int year) async {
  final db = ref.watch(databaseProvider);
  return db.spendingBucketDao.getSnapshot(year: year);
}

@riverpod
Future<List<BucketCategorySpend>> spendingBreakdown(
  Ref ref,
  String periodCode,
) async {
  final db = ref.watch(databaseProvider);
  return db.spendingBucketDao.getBreakdown(periodCode: periodCode);
}

@riverpod
Future<List<BucketCategorySpend>> spendingBreakdownForYear(
  Ref ref,
  int year,
) async {
  final db = ref.watch(databaseProvider);
  return db.spendingBucketDao.getBreakdown(year: year);
}

/// The bucket a transaction would inherit from the category chain, used by the
/// transaction form to decide whether to ask the user at all.
@riverpod
Future<String?> inheritedBucket(
  Ref ref, {
  String? categoryId,
  String? subcategoryId,
}) async {
  final db = ref.watch(databaseProvider);
  return db.spendingBucketDao.inheritedBucket(
    categoryId: categoryId,
    subcategoryId: subcategoryId,
  );
}
