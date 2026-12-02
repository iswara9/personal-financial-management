import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/models/provider_types.dart';
import '../../providers/database_provider.dart';

part 'grocery_providers.g.dart';

@riverpod
Future<List<GroceryItem>> groceryItems(
  Ref ref, {
  String? searchText,
}) async {
  final db = ref.watch(databaseProvider);
  return db.groceryDao.getAllItems(searchText: searchText);
}

@riverpod
Future<List<String>> groceryCategories(Ref ref) async {
  final db = ref.watch(databaseProvider);
  return db.groceryDao.getCategories();
}
