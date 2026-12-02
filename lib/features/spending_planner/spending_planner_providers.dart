import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/database/views/bucket_list_progress_view.dart';
import '../../core/models/provider_types.dart';
import '../../providers/database_provider.dart';

part 'spending_planner_providers.g.dart';

@riverpod
Future<List<BucketListProgress>> bucketLists(
  Ref ref, {
  bool includeArchived = true,
}) async {
  final db = ref.watch(databaseProvider);
  return db.bucketListDao.getAllProgress(includeArchived: includeArchived);
}

@riverpod
Future<BucketListProgress?> bucketListDetail(Ref ref, String id) async {
  final db = ref.watch(databaseProvider);
  return db.bucketListDao.getProgress(id);
}

@riverpod
Future<List<BucketListItem>> bucketListItems(Ref ref, String id) async {
  final db = ref.watch(databaseProvider);
  return db.bucketListDao.getItems(id);
}

@riverpod
Future<List<String>> bucketListTypes(Ref ref) async {
  final db = ref.watch(databaseProvider);
  return db.bucketListDao.getTypes();
}

@riverpod
Future<List<BucketListCategorySpend>> bucketListCategorySpend(
  Ref ref,
  String id,
) async {
  final db = ref.watch(databaseProvider);
  return db.bucketListDao.getCategorySpend(id);
}

@riverpod
Future<List<TransactionItem>> bucketListTransactions(Ref ref, String id) async {
  final db = ref.watch(databaseProvider);
  return db.bucketListDao.getTaggedTransactions(id);
}
