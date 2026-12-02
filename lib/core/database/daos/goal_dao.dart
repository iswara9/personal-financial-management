import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/goals_table.dart';
import '../views/goal_progress_view.dart';
import '../../models/provider_types.dart';

class GoalDao extends DatabaseAccessor<AppDatabase> {
  GoalDao(super.db);

  Future<void> insertGoal(GoalsTableCompanion goal) async {
    await into(db.goalsTable).insert(goal);
  }

  Future<bool> updateGoal(GoalsTableCompanion goal) async {
    return update(db.goalsTable).replace(goal);
  }

  /// Hard-deletes a goal. The domain layer must verify no linked records exist first.
  Future<int> deleteGoal(String id) async {
    return (delete(db.goalsTable)..where((t) => t.goalId.equals(id))).go();
  }

  Future<GoalsTableData?> getGoalById(String id) async {
    return (select(db.goalsTable)..where((t) => t.goalId.equals(id)))
        .getSingleOrNull();
  }

  Future<List<GoalsTableData>> getAllGoals() async {
    return (select(db.goalsTable)
          ..orderBy([(t) => OrderingTerm.asc(t.goalName)]))
        .get();
  }

  Future<List<GoalsTableData>> getInProgressGoals() async {
    return (select(db.goalsTable)
          ..where((t) => t.status.equals('IN_PROGRESS'))
          ..orderBy([(t) => OrderingTerm.asc(t.goalName)]))
        .get();
  }

  // ── v_goal_progress queries ───────────────────────────────────────────────

  Future<GoalProgress?> getGoalProgress(String goalId) async {
    final row = await db.customSelect(
      'SELECT * FROM v_goal_progress WHERE goal_id = ?',
      variables: [Variable(goalId)],
    ).getSingleOrNull();
    return row == null ? null : _rowToProgress(row);
  }

  Future<List<GoalProgress>> getAllGoalProgress({
    bool includeCompleted = false,
  }) async {
    final whereClause = includeCompleted
        ? "status IN ('IN_PROGRESS','COMPLETED')"
        : "status = 'IN_PROGRESS'";
    final rows = await db.customSelect(
      'SELECT * FROM v_goal_progress WHERE $whereClause ORDER BY goal_name',
    ).get();
    return rows.map(_rowToProgress).toList();
  }

  GoalProgress _rowToProgress(QueryRow r) => GoalProgress(
        goalId: r.read<String>('goal_id'),
        goalName: r.read<String>('goal_name'),
        targetAmount: r.read<int>('target_amount'),
        status: r.read<String>('status'),
        linkedBalance: r.read<int>('linked_balance'),
        currentAmount: r.read<int>('current_amount'),
        progressPct: r.read<double>('progress_pct'),
        remainingAmount: r.read<int>('remaining_amount'),
      );

  // ── Auto-complete helpers (called by GoalAutoCompleteService) ────────────

  Future<void> setCompleted(String goalId, String completedAt) async {
    await (update(db.goalsTable)..where((t) => t.goalId.equals(goalId)))
        .write(
      GoalsTableCompanion(
        status: const Value('COMPLETED'),
        completedAt: Value(completedAt),
        autoCompleteSuspended: const Value(0),
        updatedAt: Value(DateTime.now().toIso8601String()),
      ),
    );
  }

  Future<void> setInProgress(
    String goalId, {
    required bool suspendAutoComplete,
    bool clearCompletedAt = false,
  }) async {
    await (update(db.goalsTable)..where((t) => t.goalId.equals(goalId)))
        .write(
      GoalsTableCompanion(
        status: const Value('IN_PROGRESS'),
        completedAt: clearCompletedAt ? const Value(null) : const Value.absent(),
        autoCompleteSuspended: Value(suspendAutoComplete ? 1 : 0),
        updatedAt: Value(DateTime.now().toIso8601String()),
      ),
    );
  }

  Future<void> clearSuspension(String goalId) async {
    await (update(db.goalsTable)..where((t) => t.goalId.equals(goalId)))
        .write(
      GoalsTableCompanion(
        autoCompleteSuspended: const Value(0),
        updatedAt: Value(DateTime.now().toIso8601String()),
      ),
    );
  }

  /// Returns the live linked balance for a goal from the view.
  Future<int> getLinkedBalance(String goalId) async {
    final row = await db.customSelect(
      'SELECT linked_balance FROM v_goal_progress WHERE goal_id = ?',
      variables: [Variable(goalId)],
    ).getSingleOrNull();
    return row?.read<int>('linked_balance') ?? 0;
  }

  Future<List<GoalItem>> getInProgressGoalItems() async {
    final rows = await getInProgressGoals();
    return rows
        .map(
          (r) => GoalItem(
            goalId: r.goalId,
            goalName: r.goalName,
            goalCategory: r.goalCategory,
            targetAmount: r.targetAmount,
            startDate: r.startDate,
            targetDate: r.targetDate,
            status: r.status,
            completedAt: r.completedAt,
            autoCompleteSuspended: r.autoCompleteSuspended,
            notes: r.notes,
            createdAt: r.createdAt,
            updatedAt: r.updatedAt,
          ),
        )
        .toList();
  }
}
