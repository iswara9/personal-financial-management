/// Named classes for data shapes used in Riverpod providers and DAOs.
/// Record types cannot be used as provider return types with riverpod_generator.

class TrendEntry {
  final String periodCode;
  final int income;
  final int expense;

  const TrendEntry({
    required this.periodCode,
    required this.income,
    required this.expense,
  });
}

class NetWorthEntry {
  final String periodCode;
  final int netWorth;

  const NetWorthEntry({required this.periodCode, required this.netWorth});
}

class CategoryExpense {
  final String categoryId;
  final String categoryName;
  final int total;

  const CategoryExpense({
    required this.categoryId,
    required this.categoryName,
    required this.total,
  });
}

/// One line of the income / expense breakdown: how much of a KPI card's
/// figure came from a given category of a given transaction type, and over how
/// many entries.
///
/// [type] is the raw transaction type, so the sheet can group INCOME apart
/// from INVESTMENT_WITHDRAWAL — both count as money coming in, but only the
/// first is what the list's "Income" filter shows.
class FlowBreakdownRow {
  final String type;
  final String categoryName;
  final int total;
  final int count;

  const FlowBreakdownRow({
    required this.type,
    required this.categoryName,
    required this.total,
    required this.count,
  });
}

class CategoryTotal {
  final String categoryId;
  final int total;

  const CategoryTotal({required this.categoryId, required this.total});
}

class InstrumentSummaryItem {
  final String investmentId;
  final String investmentName;
  final String investmentType;
  final int contributions;
  final int withdrawals;
  final int investedAmount;
  final int goalLinked;

  const InstrumentSummaryItem({
    required this.investmentId,
    required this.investmentName,
    required this.investmentType,
    required this.contributions,
    required this.withdrawals,
    required this.investedAmount,
    required this.goalLinked,
  });
}

class PeriodEntry {
  final String periodCode;
  final String startDate;
  final String endDate;

  const PeriodEntry({
    required this.periodCode,
    required this.startDate,
    required this.endDate,
  });
}

class InvestmentKpisData {
  final int totalInvestment;
  final int goalAllocated;
  final int unallocated;

  const InvestmentKpisData({
    required this.totalInvestment,
    required this.goalAllocated,
    required this.unallocated,
  });
}

class TransactionKpisData {
  final int income;
  final int expense;
  final int savings;

  const TransactionKpisData({
    required this.income,
    required this.expense,
    required this.savings,
  });
}

class GoalSummaryData {
  final int inProgressCount;
  final int completedCount;
  final int totalTarget;

  const GoalSummaryData({
    required this.inProgressCount,
    required this.completedCount,
    required this.totalTarget,
  });
}

class RecurringScheduleEntry {
  final String recurringId;
  final String nextRunDate;
  final bool isActive;

  const RecurringScheduleEntry({
    required this.recurringId,
    required this.nextRunDate,
    required this.isActive,
  });
}

// Plain Dart mirrors of drift-generated DataClass types.
// Providers must use these instead of XxxTableData to avoid
// riverpod_generator traversing into drift's Dart-3.13 source.

class TransactionItem {
  final String transactionId;
  final String transactionDate;
  final String type;
  final String? categoryId;
  final String? subcategoryId;
  final String? description;
  final int amount;
  final String periodCode;
  final String? recurringId;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  const TransactionItem({
    required this.transactionId,
    required this.transactionDate,
    required this.type,
    this.categoryId,
    this.subcategoryId,
    this.description,
    required this.amount,
    required this.periodCode,
    this.recurringId,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });
}

class CategoryItem {
  final String categoryId;
  final String name;
  final String type;
  final int isActive;

  const CategoryItem({
    required this.categoryId,
    required this.name,
    required this.type,
    required this.isActive,
  });
}

class SubcategoryItem {
  final String subcategoryId;
  final String categoryId;
  final String name;
  final int isActive;

  const SubcategoryItem({
    required this.subcategoryId,
    required this.categoryId,
    required this.name,
    required this.isActive,
  });
}

class RecurringRuleItem {
  final String recurringId;
  final String description;
  final String type;
  final String? categoryId;
  final String? subcategoryId;
  final String? investmentId;
  final String? goalId;
  final int amount;
  final String frequency;
  final String startDate;
  final String? endDate;
  final String nextRunDate;
  final int isActive;
  final String createdAt;
  final String updatedAt;

  const RecurringRuleItem({
    required this.recurringId,
    required this.description,
    required this.type,
    this.categoryId,
    this.subcategoryId,
    this.investmentId,
    this.goalId,
    required this.amount,
    required this.frequency,
    required this.startDate,
    this.endDate,
    required this.nextRunDate,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });
}

class InvestmentItem {
  final String investmentId;
  final String investmentName;
  final String investmentType;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  const InvestmentItem({
    required this.investmentId,
    required this.investmentName,
    required this.investmentType,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });
}

class InvestmentRecordItem {
  final String investmentRecordId;
  final String investmentId;

  /// Null for OPENING_BALANCE records, which move no cash.
  final String? transactionId;
  final String recordType;
  final String investmentDate;
  final int amount;
  final String? goalId;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  const InvestmentRecordItem({
    required this.investmentRecordId,
    required this.investmentId,
    this.transactionId,
    required this.recordType,
    required this.investmentDate,
    required this.amount,
    this.goalId,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });
}

class BudgetProgressItem {
  final String budgetId;
  final String name;
  final String? categoryId;
  final String? categoryName;
  final String? subcategoryId;
  final String? subcategoryName;
  final int targetAmount;
  final int spentAmount;
  final String periodType;
  final String currentPeriodStart;
  final String currentPeriodEnd;
  final int isActive;
  final String? notes;

  const BudgetProgressItem({
    required this.budgetId,
    required this.name,
    this.categoryId,
    this.categoryName,
    this.subcategoryId,
    this.subcategoryName,
    required this.targetAmount,
    required this.spentAmount,
    required this.periodType,
    required this.currentPeriodStart,
    required this.currentPeriodEnd,
    required this.isActive,
    this.notes,
  });

  double get progressRatio =>
      targetAmount > 0 ? (spentAmount / targetAmount).clamp(0.0, 1.0) : 0.0;
  int get remaining => targetAmount - spentAmount;
  bool get isOverBudget => spentAmount > targetAmount;
}

class GoalItem {
  final String goalId;
  final String goalName;
  final String? goalCategory;
  final int targetAmount;
  final String startDate;
  final String? targetDate;
  final String status;
  final String? completedAt;
  final int autoCompleteSuspended;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  const GoalItem({
    required this.goalId,
    required this.goalName,
    this.goalCategory,
    required this.targetAmount,
    required this.startDate,
    this.targetDate,
    required this.status,
    this.completedAt,
    required this.autoCompleteSuspended,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });
}

/// Plain wrapper for a grocery_items row.
/// Providers must not return drift DataClass types — see the riverpod/drift
/// analyzer constraint documented for this project.
class GroceryItem {
  final String groceryItemId;
  final String name;
  final String? category;
  final double quantity;
  final String unit;
  final int? unitPrice;
  final String? purchaseDate;
  final String? expiryDate;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  const GroceryItem({
    required this.groceryItemId,
    required this.name,
    this.category,
    required this.quantity,
    required this.unit,
    this.unitPrice,
    this.purchaseDate,
    this.expiryDate,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });
}

/// A single line parsed from a scanned receipt, before the user confirms it.
/// Kept separate from [GroceryItem] because nothing is persisted until the
/// review screen is accepted.
class ParsedReceiptLine {
  final String name;
  final double quantity;
  final String unit;
  final int? unitPrice;

  const ParsedReceiptLine({
    required this.name,
    required this.quantity,
    required this.unit,
    this.unitPrice,
  });
}

/// One planned purchase on a spending plan.
///
/// [actualAmount] and [actualDate] are not stored on the row — they are read
/// through a LEFT JOIN on the linked transaction, so an item whose expense was
/// later deleted degrades to "no actual yet" instead of dangling.
class BucketListItem {
  final String bucketListItemId;
  final String bucketListId;
  final String name;
  final int estimatedCost;
  final int isPurchased;
  final String? transactionId;
  final String? notes;
  final int sortOrder;
  final String createdAt;
  final String updatedAt;

  final int? actualAmount;
  final String? actualDate;

  const BucketListItem({
    required this.bucketListItemId,
    required this.bucketListId,
    required this.name,
    required this.estimatedCost,
    required this.isPurchased,
    this.transactionId,
    this.notes,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
    this.actualAmount,
    this.actualDate,
  });

  bool get purchased => isPurchased == 1;

  /// Difference between what was actually paid and what was planned.
  /// Null while either side is unknown, so the UI can stay silent rather than
  /// claiming a variance of zero.
  int? get variance =>
      actualAmount == null || estimatedCost == 0
          ? null
          : actualAmount! - estimatedCost;
}

/// How one period's money divided between needs, wants and investment.
///
/// Deliberately carries no target ratios. 50/30/20 is one opinion among many,
/// and the point here is to show the user their actual split so they can judge
/// it against their own appetite — not to grade them against a rule.
///
/// The denominator is what was *allocated* (spent plus invested), not income.
/// That matters for two reasons: the three portions then sum to 100%, which is
/// what "portion" means; and the card still works in a period where income
/// landed outside the cutoff window, which with a cutoff day of 25 is common.
class SpendingAllocation {
  /// Context only — never the denominator. Shown so the user can see how the
  /// split relates to what came in.
  final int income;

  /// Classified expenses. [unclassified] is kept as its own slice rather than
  /// folded into either bucket, so the portions never quietly lie.
  final int needs;
  final int wants;
  final int unclassified;

  /// Investment contributions less withdrawals. Negative in a period where
  /// more was taken out than put in.
  final int invested;

  const SpendingAllocation({
    required this.income,
    required this.needs,
    required this.wants,
    required this.unclassified,
    required this.invested,
  });

  int get totalSpent => needs + wants + unclassified;

  /// Investment's contribution to the denominator. A net withdrawal puts money
  /// back in the user's pocket rather than allocating it, so it counts as zero
  /// here — the real (negative) figure is still shown in the legend.
  int get investedShare => invested > 0 ? invested : 0;

  /// Everything the period allocated. The denominator for every portion.
  int get allocated => needs + wants + unclassified + investedShare;

  bool get hasData => allocated > 0;

  double _pct(int v) => allocated <= 0 ? 0 : 100.0 * v / allocated;

  double get needsPct => _pct(needs);
  double get wantsPct => _pct(wants);
  double get unclassifiedPct => _pct(unclassified);
  double get investedPct => _pct(investedShare);
}

/// One category (or category/subcategory pair) that saw spending, and the
/// bucket it resolved to. Drives the drill-down sheet.
class BucketCategorySpend {
  final String? categoryId;
  final String? subcategoryId;
  final String categoryName;
  final String? subcategoryName;

  /// 'NEEDS' | 'WANTS' | null when nothing has classified it.
  final String? bucket;

  /// True when the bucket came from an override on the transactions
  /// themselves rather than from the category chain. Such a group cannot be
  /// moved by reclassifying its category, so the UI offers no move menu.
  final bool isOverride;

  final int total;

  const BucketCategorySpend({
    this.categoryId,
    this.subcategoryId,
    required this.categoryName,
    this.subcategoryName,
    this.bucket,
    this.isOverride = false,
    required this.total,
  });

  /// 'Food & Beverages › Dining Out', or just the category when there is no
  /// subcategory.
  String get label =>
      subcategoryName == null ? categoryName : '$categoryName › $subcategoryName';
}
