import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/database/views/goal_progress_view.dart';
import '../../core/models/provider_types.dart';
import '../../providers/database_provider.dart';

part 'goal_providers.g.dart';

@riverpod
Future<List<GoalProgress>> allGoalProgress(
  Ref ref, {
  bool includeCompleted = false,
}) async {
  final db = ref.watch(databaseProvider);
  return db.goalDao.getAllGoalProgress(includeCompleted: includeCompleted);
}

@riverpod
Future<GoalSummaryData> goalSummary(Ref ref) async {
  final db = ref.watch(databaseProvider);
  final all = await db.goalDao.getAllGoalProgress(includeCompleted: true);

  final inProgressCount =
      all.where((g) => g.status == 'IN_PROGRESS').length;
  final completedCount =
      all.where((g) => g.status == 'COMPLETED').length;
  final totalTarget = all
      .where((g) => g.status == 'IN_PROGRESS')
      .fold<int>(0, (sum, g) => sum + g.targetAmount);

  return GoalSummaryData(
    inProgressCount: inProgressCount,
    completedCount: completedCount,
    totalTarget: totalTarget,
  );
}
