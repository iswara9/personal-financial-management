import '../../core/database/app_database.dart';

/// Implements goal auto-complete, reopen, and suspension logic (baseline §5).
///
/// All status changes must run inside the SAME database transaction as the
/// investment record or goal change that triggered them (enforced by callers
/// using [AppDatabase.transaction]).
class GoalAutoCompleteService {
  const GoalAutoCompleteService(this._db);

  final AppDatabase _db;

  /// Evaluates auto-complete for [goalId] after a contribution was added,
  /// edited, or re-tagged into this goal, or after the target was changed.
  ///
  /// Rules:
  ///   – If status == CANCELLED: no-op.
  ///   – If auto_complete_suspended == 1: no-op (suspension is active).
  ///   – If linked_balance >= target_amount and status == IN_PROGRESS:
  ///       → set COMPLETED, record completed_at.
  Future<void> evaluateAutoComplete(String goalId) async {
    final goal = await _db.goalDao.getGoalById(goalId);
    if (goal == null) return;

    if (goal.status == 'CANCELLED') return;
    if (goal.autoCompleteSuspended == 1) return;
    if (goal.status == 'COMPLETED') return;

    final balance = await _db.goalDao.getLinkedBalance(goalId);
    if (balance >= goal.targetAmount) {
      await _db.goalDao.setCompleted(
        goalId,
        DateTime.now().toIso8601String(),
      );
    }
  }

  /// Reopens a completed goal (user-initiated action).
  ///
  /// Sets status = IN_PROGRESS, clears completed_at, sets auto_complete_suspended = 1.
  /// Auto-complete is NOT re-evaluated here; that happens on the next contribution
  /// or target change (AC-16).
  Future<void> handleReopen(String goalId) async {
    await _db.goalDao.setInProgress(
      goalId,
      suspendAutoComplete: true,
      clearCompletedAt: true,
    );
  }

  /// Handles a target amount change on a goal.
  ///
  /// Rules (baseline §5):
  ///   – If COMPLETED: set IN_PROGRESS, clear suspension, then evaluate.
  ///   – If IN_PROGRESS: clear suspension, evaluate.
  ///   – If CANCELLED: no-op.
  Future<void> handleTargetChange(String goalId) async {
    final goal = await _db.goalDao.getGoalById(goalId);
    if (goal == null) return;
    if (goal.status == 'CANCELLED') return;

    if (goal.status == 'COMPLETED') {
      await _db.goalDao.setInProgress(
        goalId,
        suspendAutoComplete: false,
        clearCompletedAt: false,
      );
    } else {
      // IN_PROGRESS: just clear any existing suspension
      await _db.goalDao.clearSuspension(goalId);
    }

    // Re-evaluate: if the balance is still at or above the new target, complete again.
    await evaluateAutoComplete(goalId);
  }

  /// Called when a new contribution is recorded for a goal that was reopened
  /// (auto_complete_suspended == 1). Clears the suspension and re-evaluates.
  Future<void> handleNewContributionToSuspendedGoal(String goalId) async {
    final goal = await _db.goalDao.getGoalById(goalId);
    if (goal == null) return;
    if (goal.autoCompleteSuspended != 1) return;

    await _db.goalDao.clearSuspension(goalId);
    await evaluateAutoComplete(goalId);
  }

  /// Convenience: called after any investment record change that affects a goal.
  /// Handles both the suspended-goal case and the normal evaluate case.
  Future<void> onInvestmentRecordChanged(String? goalId) async {
    if (goalId == null) return;
    final goal = await _db.goalDao.getGoalById(goalId);
    if (goal == null) return;

    if (goal.autoCompleteSuspended == 1) {
      await handleNewContributionToSuspendedGoal(goalId);
    } else {
      await evaluateAutoComplete(goalId);
    }
  }
}
