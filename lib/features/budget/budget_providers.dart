import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/models/provider_types.dart';
import '../../providers/database_provider.dart';

part 'budget_providers.g.dart';

@riverpod
Future<List<BudgetProgressItem>> allBudgetProgress(Ref ref) async {
  final db = ref.watch(databaseProvider);
  return db.budgetDao.getAllBudgetProgress(activeOnly: true);
}
