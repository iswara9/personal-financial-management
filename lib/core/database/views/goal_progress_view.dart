/// Data class for the v_goal_progress SQL view.
/// Queried via [GoalDao.getGoalProgress] / [GoalDao.getAllGoalProgress].
class GoalProgress {
  final String goalId;
  final String goalName;
  final int targetAmount;
  final String status; // 'IN_PROGRESS' | 'COMPLETED' | 'CANCELLED'

  /// Live sum of linked contributions minus withdrawals.
  final int linkedBalance;
  final int currentAmount; // same as linkedBalance

  /// Capped at 100.0. COMPLETED goals always show 100.0.
  final double progressPct;

  /// 0 for COMPLETED goals, max(target - current, 0) for IN_PROGRESS.
  final int remainingAmount;

  const GoalProgress({
    required this.goalId,
    required this.goalName,
    required this.targetAmount,
    required this.status,
    required this.linkedBalance,
    required this.currentAmount,
    required this.progressPct,
    required this.remainingAmount,
  });
}

/// Dropped before every create — see _createViews in app_database.dart.
const kGoalProgressViewDropSql = 'DROP VIEW IF EXISTS v_goal_progress';

const kGoalProgressViewSql = '''
CREATE VIEW IF NOT EXISTS v_goal_progress AS
  SELECT
    g.goal_id,
    g.goal_name,
    g.target_amount,
    g.status,
    b.linked_balance,
    b.linked_balance AS current_amount,
    CASE WHEN g.status = 'COMPLETED'
         THEN 100.0
         ELSE MIN(100.0, 100.0 * b.linked_balance / g.target_amount)
    END AS progress_pct,
    CASE WHEN g.status = 'COMPLETED'
         THEN 0
         ELSE MAX(g.target_amount - b.linked_balance, 0)
    END AS remaining_amount
  FROM goals g
  JOIN (
    SELECT g2.goal_id,
      COALESCE(
        SUM(CASE r.record_type
          WHEN 'CONTRIBUTION'    THEN  r.amount
          WHEN 'OPENING_BALANCE' THEN  r.amount
          WHEN 'WITHDRAWAL'      THEN -r.amount
        END), 0
      ) AS linked_balance
    FROM goals g2
    LEFT JOIN investment_records r ON r.goal_id = g2.goal_id
    GROUP BY g2.goal_id
  ) b ON b.goal_id = g.goal_id
''';
