/// Data class for the v_bucket_list_progress SQL view.
/// Queried via [BucketListDao.getAllProgress] / [BucketListDao.getProgress].
class BucketListProgress {
  final String bucketListId;
  final String name;
  final String? bucketType;
  final String? targetDate;
  final String? goalId;
  final String status; // 'ACTIVE' | 'COMPLETED' | 'CANCELLED'
  final String? notes;

  /// The lump sum the user set for the whole purpose, if any.
  final int? budgetAmount;

  final int itemCount;
  final int purchasedCount;

  /// Sum of every item's estimated cost — the plan.
  final int plannedAmount;

  /// Live sum of tagged expenses, less tagged income (refunds) — the reality.
  final int spentAmount;

  const BucketListProgress({
    required this.bucketListId,
    required this.name,
    this.bucketType,
    this.targetDate,
    this.goalId,
    required this.status,
    this.notes,
    this.budgetAmount,
    required this.itemCount,
    required this.purchasedCount,
    required this.plannedAmount,
    required this.spentAmount,
  });

  /// True once a lump sum has been set for the plan as a whole.
  bool get hasBudget => (budgetAmount ?? 0) > 0;

  /// The number the plan is judged against: the lump sum when one was set,
  /// otherwise the itemised total. Keeping this in one place is what lets a
  /// plan work either way round — budget first and itemise later, or itemise
  /// first and never name a ceiling.
  int get effectiveBudget => hasBudget ? budgetAmount! : plannedAmount;

  /// Lump sum not yet accounted for by any item. Negative when the items
  /// already estimate more than the plan allows for, which is a problem worth
  /// seeing before any money moves.
  int get unallocatedAmount => hasBudget ? budgetAmount! - plannedAmount : 0;

  bool get isOverAllocated => hasBudget && plannedAmount > budgetAmount!;

  /// Budget left. Negative once spending passes the plan — not clamped,
  /// because an overrun is exactly what the user needs to see.
  int get remainingAmount => effectiveBudget - spentAmount;

  bool get isOverBudget => effectiveBudget > 0 && spentAmount > effectiveBudget;

  /// Spend against plan, uncapped so an overrun reads above 100.
  /// 0 when nothing has been estimated, so the bar stays empty rather than
  /// jumping to a meaningless full.
  double get spentPct =>
      effectiveBudget <= 0 ? 0 : 100.0 * spentAmount / effectiveBudget;

  /// Itemised total against the lump sum — how much of the plan is spoken for.
  double get allocatedPct =>
      !hasBudget ? 0 : 100.0 * plannedAmount / budgetAmount!;

  /// Checklist completion, which is a different question from the money.
  double get itemsPct => itemCount <= 0 ? 0 : 100.0 * purchasedCount / itemCount;
}

/// Spend on one bucket list broken down by the transactions' own categories,
/// so a trip can be read as "Transport 9.7M · Lodging 5.9M" while those same
/// transactions keep their normal place in the monthly reports.
class BucketListCategorySpend {
  final String categoryId;
  final String categoryName;
  final int total;

  const BucketListCategorySpend({
    required this.categoryId,
    required this.categoryName,
    required this.total,
  });
}

/// Totals are subqueries rather than joins: a bucket list with no items and no
/// tagged transactions must still appear, and three LEFT JOINs over two
/// one-to-many tables would multiply the sums.
/// Views hold no data, so the repair path drops before it creates: a plain
/// `CREATE VIEW IF NOT EXISTS` would leave an older definition in place on
/// every database that already ran, and the new column would never appear.
const kBucketListProgressViewDropSql =
    'DROP VIEW IF EXISTS v_bucket_list_progress';

const kBucketListProgressViewSql = '''
CREATE VIEW IF NOT EXISTS v_bucket_list_progress AS
  SELECT
    b.bucket_list_id,
    b.name,
    b.bucket_type,
    b.target_date,
    b.budget_amount,
    b.goal_id,
    b.status,
    b.notes,
    b.created_at,
    b.updated_at,
    (SELECT COUNT(*) FROM bucket_list_items i
       WHERE i.bucket_list_id = b.bucket_list_id) AS item_count,
    (SELECT COUNT(*) FROM bucket_list_items i
       WHERE i.bucket_list_id = b.bucket_list_id AND i.is_purchased = 1)
      AS purchased_count,
    (SELECT COALESCE(SUM(i.estimated_cost), 0) FROM bucket_list_items i
       WHERE i.bucket_list_id = b.bucket_list_id) AS planned_amount,
    (SELECT COALESCE(SUM(
         CASE t.type
           WHEN 'EXPENSE' THEN  t.amount
           WHEN 'INCOME'  THEN -t.amount
           ELSE 0
         END), 0)
       FROM transactions t
       WHERE t.bucket_list_id = b.bucket_list_id) AS spent_amount
  FROM bucket_lists b
''';
