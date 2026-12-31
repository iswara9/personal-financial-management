import 'package:drift/drift.dart';

import '../app_database.dart';
import '../../models/provider_types.dart';

class TransactionDao extends DatabaseAccessor<AppDatabase> {
  TransactionDao(super.db);

  Future<void> insertTransaction(TransactionsTableCompanion tx) async {
    await into(db.transactionsTable).insert(tx);
  }

  Future<bool> updateTransaction(TransactionsTableCompanion tx) async {
    return update(db.transactionsTable).replace(tx);
  }

  Future<int> deleteTransaction(String id) async {
    return (delete(db.transactionsTable)
          ..where((t) => t.transactionId.equals(id)))
        .go();
  }

  Future<TransactionsTableData?> getById(String id) async {
    return (select(db.transactionsTable)
          ..where((t) => t.transactionId.equals(id)))
        .getSingleOrNull();
  }

  Future<List<TransactionsTableData>> getTransactionsForPeriod(
    String periodCode, {
    String? type,
    String? categoryId,
    String? searchText,
    int? minAmount,
    int? maxAmount,
    int? limit,
    int offset = 0,
  }) async {
    final q = select(db.transactionsTable)
      ..where((t) {
        Expression<bool> cond = t.periodCode.equals(periodCode);
        if (type != null) cond = cond & t.type.equals(type);
        if (categoryId != null) cond = cond & t.categoryId.equals(categoryId);
        if (minAmount != null) {
          cond = cond & t.amount.isBiggerOrEqualValue(minAmount);
        }
        if (maxAmount != null) {
          cond = cond & t.amount.isSmallerOrEqualValue(maxAmount);
        }
        if (searchText != null && searchText.isNotEmpty) {
          cond = cond & t.description.like('%$searchText%') |
              t.notes.like('%$searchText%');
        }
        return cond;
      })
      ..orderBy([(t) => OrderingTerm.desc(t.transactionDate)]);

    if (limit != null) q.limit(limit, offset: offset);
    return q.get();
  }

  /// SUM of amounts for a given period and transaction type. Returns 0 if none.
  /// How many transactions fall strictly before [isoDate].
  ///
  /// Net worth only counts cash movements from the opening balance date
  /// onward, so moving that date forward silently drops everything before it.
  /// This is what lets a caller name the number instead of leaving the user to
  /// notice their net worth changed.
  Future<int> countBefore(String isoDate) async {
    final row = await db.customSelect(
      'SELECT COUNT(*) AS n FROM transactions WHERE transaction_date < ?',
      variables: [Variable(isoDate)],
    ).getSingle();
    return row.read<int>('n');
  }

  Future<int> getTotalByTypeForPeriod(
    String periodCode,
    String type,
  ) async {
    final row = await db.customSelect(
      'SELECT COALESCE(SUM(amount), 0) AS total '
      'FROM transactions '
      'WHERE period_code = ? AND type = ?',
      variables: [Variable(periodCode), Variable(type)],
    ).getSingle();
    return row.read<int>('total');
  }

  /// Where a period's (or a year's) money came from and went to, grouped by
  /// transaction type and then by category, largest first.
  ///
  /// Exactly one of [periodCode] / [year] should be given. Investment moves
  /// have no category, so they are labelled by their instrument instead —
  /// "Reksa Dana" says more than a blank cell.
  Future<List<FlowBreakdownRow>> getFlowBreakdown({
    String? periodCode,
    int? year,
  }) async {
    final where = periodCode != null
        ? 't.period_code = ?'
        : "CAST(('20' || SUBSTR(t.period_code, 5, 2)) AS INTEGER) = ?";
    final arg = periodCode != null ? Variable(periodCode) : Variable(year);

    final rows = await db.customSelect(
      '''
      SELECT t.type AS type,
             COALESCE(c.name, i.investment_name, '(uncategorised)') AS label,
             SUM(t.amount) AS total,
             COUNT(*) AS n
      FROM transactions t
      LEFT JOIN categories c ON c.category_id = t.category_id
      LEFT JOIN investment_records r ON r.transaction_id = t.transaction_id
      LEFT JOIN investments i ON i.investment_id = r.investment_id
      WHERE $where
      GROUP BY t.type, label
      ORDER BY total DESC
      ''',
      variables: [arg],
    ).get();

    return [
      for (final r in rows)
        FlowBreakdownRow(
          type: r.read<String>('type'),
          categoryName: r.read<String>('label'),
          total: r.read<int>('total'),
          count: r.read<int>('n'),
        ),
    ];
  }

  /// Total income within a date range (for cash balance formula).
  Future<int> getTotalByTypeBetweenDates(
    String type,
    String fromDate,
    String toDate,
  ) async {
    final row = await db.customSelect(
      'SELECT COALESCE(SUM(amount), 0) AS total '
      'FROM transactions '
      'WHERE type = ? AND transaction_date >= ? AND transaction_date <= ?',
      variables: [Variable(type), Variable(fromDate), Variable(toDate)],
    ).getSingle();
    return row.read<int>('total');
  }

  /// Latest 10 EXPENSE + INVESTMENT_CONTRIBUTION transactions for a period.
  Future<List<TransactionsTableData>> getRecentExpenses(
    String periodCode, {
    int limit = 10,
  }) async {
    return (select(db.transactionsTable)
          ..where(
            (t) =>
                t.periodCode.equals(periodCode) &
                t.type.isIn(['EXPENSE', 'INVESTMENT_CONTRIBUTION']),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.transactionDate)])
          ..limit(limit))
        .get();
  }

  /// The pseudo category keys the expense-by-category queries produce, which
  /// the "Top 10 expenses" picker hands back: investment contributions carry
  /// no category of their own, and an expense with none reads as 'unknown'.
  static const investmentCategoryKey = '__inv__';
  static const uncategorisedKey = 'unknown';

  /// Top N largest transactions for a period.
  ///
  /// Null [categoryKey] means all spending: EXPENSE only, the same definition
  /// as the PDF report's "Largest expenses", so the two lists agree. Money moved
  /// into investments is still owned, so it is left out unless the investment
  /// pseudo key is chosen. Otherwise [categoryKey] narrows it to one category —
  /// a category id, or one of the two pseudo keys above.
  Future<List<TransactionsTableData>> getTopExpenses(
    String periodCode, {
    int limit = 10,
    String? categoryKey,
  }) async {
    return (select(db.transactionsTable)
          ..where((t) {
            final inPeriod = t.periodCode.equals(periodCode);
            return switch (categoryKey) {
              null => inPeriod & t.type.equals('EXPENSE'),
              investmentCategoryKey =>
                inPeriod & t.type.equals('INVESTMENT_CONTRIBUTION'),
              uncategorisedKey =>
                inPeriod & t.type.equals('EXPENSE') & t.categoryId.isNull(),
              final id =>
                inPeriod & t.type.equals('EXPENSE') & t.categoryId.equals(id),
            };
          })
          ..orderBy([(t) => OrderingTerm.desc(t.amount)])
          ..limit(limit))
        .get();
  }

  /// The SQL form of [getTopExpenses]'s category filter, for the raw yearly
  /// query. Returns the clause and the one variable it may need.
  static (String, List<Variable>) _topExpenseFilter(String? categoryKey) =>
      switch (categoryKey) {
        null => ("type = 'EXPENSE'", const []),
        investmentCategoryKey => ("type = 'INVESTMENT_CONTRIBUTION'", const []),
        uncategorisedKey => (
            "type = 'EXPENSE' AND category_id IS NULL",
            const []
          ),
        final id => ("type = 'EXPENSE' AND category_id = ?", [Variable(id)]),
      };

  /// Expense totals grouped by category for a period (for doughnut chart).
  Future<List<CategoryTotal>> getExpenseByCategory(
    String periodCode,
  ) async {
    final rows = await db.customSelect(
      'SELECT category_id, COALESCE(SUM(amount), 0) AS total '
      'FROM transactions '
      'WHERE period_code = ? AND type = \'EXPENSE\' '
      'GROUP BY category_id '
      'ORDER BY total DESC',
      variables: [Variable(periodCode)],
    ).get();
    return rows
        .map(
          (r) => CategoryTotal(
            categoryId: r.read<String>('category_id'),
            total: r.read<int>('total'),
          ),
        )
        .toList();
  }

  /// Trend data: total income, expense, savings for each of 12 periods in a year.
  Future<List<TrendEntry>> getTrendForYear(int financialYear) async {
    final rows = await db.customSelect(
      '''
      SELECT
        period_code,
        COALESCE(SUM(CASE type WHEN 'INCOME' THEN amount
                               WHEN 'INVESTMENT_WITHDRAWAL' THEN amount
                               ELSE 0 END), 0) AS income,
        COALESCE(SUM(CASE type WHEN 'EXPENSE' THEN amount
                               WHEN 'INVESTMENT_CONTRIBUTION' THEN amount
                               ELSE 0 END), 0) AS expense
      FROM transactions
      WHERE CAST(('20' || SUBSTR(period_code, 5, 2)) AS INTEGER) = ?
        AND type IN ('INCOME', 'EXPENSE', 'INVESTMENT_CONTRIBUTION', 'INVESTMENT_WITHDRAWAL')
      GROUP BY period_code
      ORDER BY MIN(transaction_date)
      ''',
      variables: [Variable(financialYear)],
    ).get();
    return rows
        .map(
          (r) => TrendEntry(
            periodCode: r.read<String>('period_code'),
            income: r.read<int>('income'),
            expense: r.read<int>('expense'),
          ),
        )
        .toList();
  }

  /// SUM of amounts for a given financial year and transaction type.
  Future<int> getTotalByTypeForYear(int year, String type) async {
    final row = await db.customSelect(
      'SELECT COALESCE(SUM(amount), 0) AS total '
      'FROM transactions '
      "WHERE CAST(('20' || SUBSTR(period_code, 5, 2)) AS INTEGER) = ? AND type = ?",
      variables: [Variable(year), Variable(type)],
    ).getSingle();
    return row.read<int>('total');
  }

  /// Expense totals by category with resolved names for a full financial [year].
  Future<List<CategoryExpense>> getExpenseByCategoryWithNamesForYear(
      int year) async {
    final rows = await db.customSelect(
      '''
      SELECT
        CASE WHEN t.type LIKE 'INVESTMENT%' THEN '__inv__'
             ELSE t.category_id END AS eff_cat_id,
        CASE WHEN t.type LIKE 'INVESTMENT%' THEN 'Investment'
             ELSE COALESCE(c.name, t.category_id, 'Uncategorized')
             END AS eff_cat_name,
        COALESCE(SUM(
          CASE WHEN t.type = 'INVESTMENT_WITHDRAWAL' THEN -t.amount
               ELSE t.amount END
        ), 0) AS total
      FROM transactions t
      LEFT JOIN categories c ON c.category_id = t.category_id
      WHERE CAST(('20' || SUBSTR(t.period_code, 5, 2)) AS INTEGER) = ?
        AND t.type IN ('EXPENSE', 'INVESTMENT_CONTRIBUTION', 'INVESTMENT_WITHDRAWAL')
      GROUP BY eff_cat_id
      HAVING total > 0
      ORDER BY total DESC
      ''',
      variables: [Variable(year)],
    ).get();
    return rows
        .map(
          (r) => CategoryExpense(
            categoryId: r.readNullable<String>('eff_cat_id') ?? 'unknown',
            categoryName:
                r.readNullable<String>('eff_cat_name') ?? 'Uncategorized',
            total: r.read<int>('total'),
          ),
        )
        .toList();
  }

  /// Latest 10 EXPENSE + INVESTMENT_CONTRIBUTION transactions for a full [year].
  Future<List<TransactionItem>> getRecentExpenseItemsForYear(
    int year, {
    int limit = 10,
  }) async {
    final rows = await db.customSelect(
      'SELECT transaction_id, transaction_date, type, category_id, '
      'subcategory_id, description, amount, period_code, '
      'recurring_id, notes, created_at, updated_at '
      'FROM transactions '
      "WHERE CAST(('20' || SUBSTR(period_code, 5, 2)) AS INTEGER) = ? AND type IN ('EXPENSE', 'INVESTMENT_CONTRIBUTION') "
      'ORDER BY transaction_date DESC '
      'LIMIT ?',
      variables: [Variable(year), Variable(limit)],
    ).get();
    return rows
        .map(
          (r) => TransactionItem(
            transactionId: r.read<String>('transaction_id'),
            transactionDate: r.read<String>('transaction_date'),
            type: r.read<String>('type'),
            categoryId: r.readNullable<String>('category_id'),
            subcategoryId: r.readNullable<String>('subcategory_id'),
            description: r.readNullable<String>('description'),
            amount: r.read<int>('amount'),
            periodCode: r.read<String>('period_code'),
            recurringId: r.readNullable<String>('recurring_id'),
            notes: r.readNullable<String>('notes'),
            createdAt: r.read<String>('created_at'),
            updatedAt: r.read<String>('updated_at'),
          ),
        )
        .toList();
  }

  /// Top N transactions by amount for a full [year]; [categoryKey] filters as
  /// in [getTopExpenses] (null = spending only).
  Future<List<TransactionItem>> getTopExpenseItemsForYear(
    int year, {
    int limit = 10,
    String? categoryKey,
  }) async {
    final (filter, filterVars) = _topExpenseFilter(categoryKey);
    final rows = await db.customSelect(
      'SELECT transaction_id, transaction_date, type, category_id, '
      'subcategory_id, description, amount, period_code, '
      'recurring_id, notes, created_at, updated_at '
      'FROM transactions '
      "WHERE CAST(('20' || SUBSTR(period_code, 5, 2)) AS INTEGER) = ? "
      'AND $filter '
      'ORDER BY amount DESC '
      'LIMIT ?',
      variables: [Variable(year), ...filterVars, Variable(limit)],
    ).get();
    return rows
        .map(
          (r) => TransactionItem(
            transactionId: r.read<String>('transaction_id'),
            transactionDate: r.read<String>('transaction_date'),
            type: r.read<String>('type'),
            categoryId: r.readNullable<String>('category_id'),
            subcategoryId: r.readNullable<String>('subcategory_id'),
            description: r.readNullable<String>('description'),
            amount: r.read<int>('amount'),
            periodCode: r.read<String>('period_code'),
            recurringId: r.readNullable<String>('recurring_id'),
            notes: r.readNullable<String>('notes'),
            createdAt: r.read<String>('created_at'),
            updatedAt: r.read<String>('updated_at'),
          ),
        )
        .toList();
  }

  /// All recurring rules (active + inactive).
  Future<List<RecurringScheduleEntry>> getRecurringRules() async {
    final rows = await db
        .customSelect(
          'SELECT recurring_id, next_run_date, is_active FROM recurring_transactions',
        )
        .get();
    return rows
        .map(
          (r) => RecurringScheduleEntry(
            recurringId: r.read<String>('recurring_id'),
            nextRunDate: r.read<String>('next_run_date'),
            isActive: r.read<int>('is_active') == 1,
          ),
        )
        .toList();
  }

  /// Active categories filtered by type ('INCOME' or 'EXPENSE').
  Future<List<CategoriesTableData>> getCategoriesByType(String type) async {
    final rows = await db.customSelect(
      'SELECT * FROM categories WHERE type = ? AND is_active = 1 ORDER BY name',
      variables: [Variable(type)],
    ).get();
    return rows
        .map(
          (r) => CategoriesTableData(
            categoryId: r.read<String>('category_id'),
            name: r.read<String>('name'),
            type: r.read<String>('type'),
            isActive: r.read<int>('is_active'),
          ),
        )
        .toList();
  }

  /// Active subcategories for a given category.
  Future<List<SubcategoriesTableData>> getSubcategoriesForCategory(
      String categoryId) async {
    final rows = await db.customSelect(
      'SELECT * FROM subcategories WHERE category_id = ? AND is_active = 1 ORDER BY name',
      variables: [Variable(categoryId)],
    ).get();
    return rows
        .map(
          (r) => SubcategoriesTableData(
            subcategoryId: r.read<String>('subcategory_id'),
            categoryId: r.read<String>('category_id'),
            name: r.read<String>('name'),
            isActive: r.read<int>('is_active'),
          ),
        )
        .toList();
  }

  /// All recurring transaction rules ordered by description.
  Future<List<RecurringTransactionsTableData>> getAllRecurringRules() async {
    return (select(db.recurringTransactionsTable)
          ..orderBy([(t) => OrderingTerm.asc(t.description)]))
        .get();
  }

  /// Expense totals by category with resolved names for [periodCode].
  /// Investment contributions/withdrawals are grouped under a virtual
  /// "__inv__" / "Investment" category (net shown; excluded when net ≤ 0).
  Future<List<CategoryExpense>> getExpenseByCategoryWithNames(
      String periodCode) async {
    // Use non-conflicting alias names (eff_cat_id / eff_cat_name) to avoid
    // SQLite GROUP BY resolving to the raw t.category_id column instead of
    // the computed CASE expression.
    final rows = await db.customSelect(
      '''
      SELECT
        CASE WHEN t.type LIKE 'INVESTMENT%' THEN '__inv__'
             ELSE t.category_id END AS eff_cat_id,
        CASE WHEN t.type LIKE 'INVESTMENT%' THEN 'Investment'
             ELSE COALESCE(c.name, t.category_id, 'Uncategorized')
             END AS eff_cat_name,
        COALESCE(SUM(
          CASE WHEN t.type = 'INVESTMENT_WITHDRAWAL' THEN -t.amount
               ELSE t.amount END
        ), 0) AS total
      FROM transactions t
      LEFT JOIN categories c ON c.category_id = t.category_id
      WHERE t.period_code = ?
        AND t.type IN ('EXPENSE', 'INVESTMENT_CONTRIBUTION', 'INVESTMENT_WITHDRAWAL')
      GROUP BY eff_cat_id
      HAVING total > 0
      ORDER BY total DESC
      ''',
      variables: [Variable(periodCode)],
    ).get();
    return rows
        .map(
          (r) => CategoryExpense(
            categoryId: r.readNullable<String>('eff_cat_id') ?? 'unknown',
            categoryName:
                r.readNullable<String>('eff_cat_name') ?? 'Uncategorized',
            total: r.read<int>('total'),
          ),
        )
        .toList();
  }

  /// Map of category_id → name for active categories.
  Future<Map<String, String>> getCategoryNameMap() async {
    final rows = await db
        .customSelect(
          'SELECT category_id, name FROM categories WHERE is_active = 1',
        )
        .get();
    return {
      for (final r in rows)
        r.read<String>('category_id'): r.read<String>('name')
    };
  }

  // ── Plain-Dart wrappers (safe for Riverpod provider return types) ──────────

  /// All transactions in a financial [year], newest first.
  Future<List<TransactionItem>> getTransactionItemsForYear(
    int year, {
    String? searchText,
  }) async {
    var sql = 'SELECT transaction_id, transaction_date, type, category_id, '
        'subcategory_id, description, amount, period_code, '
        'recurring_id, notes, created_at, updated_at '
        'FROM transactions '
        "WHERE CAST(('20' || SUBSTR(period_code, 5, 2)) AS INTEGER) = ?";
    final vars = <Variable>[Variable(year)];
    if (searchText != null && searchText.isNotEmpty) {
      sql += ' AND (description LIKE ? OR notes LIKE ?)';
      vars.addAll([Variable('%$searchText%'), Variable('%$searchText%')]);
    }
    sql += ' ORDER BY transaction_date DESC';
    final rows = await db.customSelect(sql, variables: vars).get();
    return rows
        .map((r) => TransactionItem(
              transactionId: r.read<String>('transaction_id'),
              transactionDate: r.read<String>('transaction_date'),
              type: r.read<String>('type'),
              categoryId: r.readNullable<String>('category_id'),
              subcategoryId: r.readNullable<String>('subcategory_id'),
              description: r.readNullable<String>('description'),
              amount: r.read<int>('amount'),
              periodCode: r.read<String>('period_code'),
              recurringId: r.readNullable<String>('recurring_id'),
              notes: r.readNullable<String>('notes'),
              createdAt: r.read<String>('created_at'),
              updatedAt: r.read<String>('updated_at'),
            ))
        .toList();
  }

  Future<List<TransactionItem>> getTransactionItemsForPeriod(
    String periodCode, {
    String? type,
    String? categoryId,
    String? searchText,
  }) async {
    final rows = await getTransactionsForPeriod(
      periodCode,
      type: type,
      categoryId: categoryId,
      searchText: searchText,
    );
    return rows
        .map(
          (r) => TransactionItem(
            transactionId: r.transactionId,
            transactionDate: r.transactionDate,
            type: r.type,
            categoryId: r.categoryId,
            subcategoryId: r.subcategoryId,
            description: r.description,
            amount: r.amount,
            periodCode: r.periodCode,
            recurringId: r.recurringId,
            notes: r.notes,
            createdAt: r.createdAt,
            updatedAt: r.updatedAt,
          ),
        )
        .toList();
  }

  Future<List<TransactionItem>> getRecentExpenseItems(
    String periodCode, {
    int limit = 10,
  }) async {
    final rows = await getRecentExpenses(periodCode, limit: limit);
    return rows
        .map(
          (r) => TransactionItem(
            transactionId: r.transactionId,
            transactionDate: r.transactionDate,
            type: r.type,
            categoryId: r.categoryId,
            subcategoryId: r.subcategoryId,
            description: r.description,
            amount: r.amount,
            periodCode: r.periodCode,
            recurringId: r.recurringId,
            notes: r.notes,
            createdAt: r.createdAt,
            updatedAt: r.updatedAt,
          ),
        )
        .toList();
  }

  Future<List<TransactionItem>> getTopExpenseItems(
    String periodCode, {
    int limit = 10,
    String? categoryKey,
  }) async {
    final rows = await getTopExpenses(
      periodCode,
      limit: limit,
      categoryKey: categoryKey,
    );
    return rows
        .map(
          (r) => TransactionItem(
            transactionId: r.transactionId,
            transactionDate: r.transactionDate,
            type: r.type,
            categoryId: r.categoryId,
            subcategoryId: r.subcategoryId,
            description: r.description,
            amount: r.amount,
            periodCode: r.periodCode,
            recurringId: r.recurringId,
            notes: r.notes,
            createdAt: r.createdAt,
            updatedAt: r.updatedAt,
          ),
        )
        .toList();
  }

  Future<List<CategoryItem>> getCategoryItemsByType(String type) async {
    final rows = await getCategoriesByType(type);
    return rows
        .map(
          (r) => CategoryItem(
            categoryId: r.categoryId,
            name: r.name,
            type: r.type,
            isActive: r.isActive,
          ),
        )
        .toList();
  }

  Future<List<SubcategoryItem>> getSubcategoryItemsForCategory(
      String categoryId) async {
    final rows = await getSubcategoriesForCategory(categoryId);
    return rows
        .map(
          (r) => SubcategoryItem(
            subcategoryId: r.subcategoryId,
            categoryId: r.categoryId,
            name: r.name,
            isActive: r.isActive,
          ),
        )
        .toList();
  }

  Future<List<RecurringRuleItem>> getAllRecurringRuleItems() async {
    final rows = await getAllRecurringRules();
    return rows
        .map(
          (r) => RecurringRuleItem(
            recurringId: r.recurringId,
            description: r.description,
            type: r.type,
            categoryId: r.categoryId,
            subcategoryId: r.subcategoryId,
            investmentId: r.investmentId,
            goalId: r.goalId,
            amount: r.amount,
            frequency: r.frequency,
            startDate: r.startDate,
            endDate: r.endDate,
            nextRunDate: r.nextRunDate,
            isActive: r.isActive,
            createdAt: r.createdAt,
            updatedAt: r.updatedAt,
          ),
        )
        .toList();
  }
}
