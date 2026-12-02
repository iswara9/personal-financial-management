import 'package:drift/drift.dart';

import '../app_database.dart';
import '../../models/provider_types.dart';
import '../../utils/date_formatter.dart';

class BudgetDao extends DatabaseAccessor<AppDatabase> {
  BudgetDao(super.db);

  Future<void> insertBudget(BudgetsTableCompanion budget) async {
    await into(db.budgetsTable).insert(budget);
  }

  Future<void> updateBudget(BudgetsTableCompanion budget) async {
    await (update(db.budgetsTable)
          ..where((t) => t.budgetId.equals(budget.budgetId.value)))
        .write(budget);
  }

  Future<int> deleteBudget(String budgetId) async {
    return (delete(db.budgetsTable)
          ..where((t) => t.budgetId.equals(budgetId)))
        .go();
  }

  Future<BudgetsTableData?> getBudgetById(String id) async {
    return (select(db.budgetsTable)
          ..where((t) => t.budgetId.equals(id)))
        .getSingleOrNull();
  }

  /// Returns all budgets with their current-period spending calculated.
  Future<List<BudgetProgressItem>> getAllBudgetProgress({
    bool activeOnly = true,
  }) async {
    final rows = await db.customSelect(
      '''
      SELECT b.budget_id, b.name, b.category_id, b.subcategory_id,
             b.target_amount, b.period_type, b.start_date, b.is_active, b.notes,
             c.name  AS category_name,
             s.name  AS subcategory_name
      FROM budgets b
      LEFT JOIN categories c ON c.category_id = b.category_id
      LEFT JOIN subcategories s ON s.subcategory_id = b.subcategory_id
      ${activeOnly ? 'WHERE b.is_active = 1' : ''}
      ORDER BY b.name
      ''',
    ).get();

    final result = <BudgetProgressItem>[];

    for (final row in rows) {
      final categoryId = row.read<String?>('category_id');
      final subcategoryId = row.read<String?>('subcategory_id');
      final startDateStr = row.read<String>('start_date');
      final periodType = row.read<String>('period_type');

      final (periodStart, periodEnd) =
          _currentPeriod(startDateStr, periodType);

      final spent = await _querySpent(
        periodStart: periodStart,
        periodEnd: periodEnd,
        categoryId: categoryId,
        subcategoryId: subcategoryId,
      );

      result.add(BudgetProgressItem(
        budgetId: row.read<String>('budget_id'),
        name: row.read<String>('name'),
        categoryId: categoryId,
        categoryName: row.read<String?>('category_name'),
        subcategoryId: subcategoryId,
        subcategoryName: row.read<String?>('subcategory_name'),
        targetAmount: row.read<int>('target_amount'),
        spentAmount: spent,
        periodType: periodType,
        currentPeriodStart: periodStart,
        currentPeriodEnd: periodEnd,
        isActive: row.read<int>('is_active'),
        notes: row.read<String?>('notes'),
      ));
    }

    return result;
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  Future<int> _querySpent({
    required String periodStart,
    required String periodEnd,
    required String? categoryId,
    required String? subcategoryId,
  }) async {
    if (categoryId == null) return 0;

    final String sql;
    final List<Variable<Object>> vars;

    if (subcategoryId != null) {
      sql = '''
        SELECT COALESCE(SUM(amount), 0) AS spent FROM transactions
        WHERE type = 'EXPENSE'
          AND transaction_date >= ? AND transaction_date <= ?
          AND category_id = ? AND subcategory_id = ?
      ''';
      vars = [
        Variable(periodStart),
        Variable(periodEnd),
        Variable(categoryId),
        Variable(subcategoryId),
      ];
    } else {
      sql = '''
        SELECT COALESCE(SUM(amount), 0) AS spent FROM transactions
        WHERE type = 'EXPENSE'
          AND transaction_date >= ? AND transaction_date <= ?
          AND category_id = ?
      ''';
      vars = [
        Variable(periodStart),
        Variable(periodEnd),
        Variable(categoryId),
      ];
    }

    final row = await db.customSelect(sql, variables: vars).getSingle();
    return row.read<int>('spent');
  }

  /// Computes the current period's start and end ISO dates for a given anchor
  /// and period type.
  (String, String) _currentPeriod(String anchorDateStr, String periodType) {
    final anchor = DateTime.parse(anchorDateStr);
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);

    switch (periodType) {
      case 'MONTHLY':
        var start = DateTime(todayDate.year, todayDate.month, anchor.day);
        if (start.isAfter(todayDate)) {
          start = DateTime(todayDate.year, todayDate.month - 1, anchor.day);
        }
        final end = DateTime(start.year, start.month + 1, anchor.day)
            .subtract(const Duration(days: 1));
        return (toIsoDate(start), toIsoDate(end));

      case 'QUARTERLY':
        if (anchor.isAfter(todayDate)) {
          final end = DateTime(anchor.year, anchor.month + 3, anchor.day)
              .subtract(const Duration(days: 1));
          return (toIsoDate(anchor), toIsoDate(end));
        }
        var pStart = anchor;
        while (true) {
          final next =
              DateTime(pStart.year, pStart.month + 3, pStart.day);
          if (next.isAfter(todayDate)) break;
          pStart = next;
        }
        final qEnd = DateTime(pStart.year, pStart.month + 3, pStart.day)
            .subtract(const Duration(days: 1));
        return (toIsoDate(pStart), toIsoDate(qEnd));

      case 'YEARLY':
        if (anchor.isAfter(todayDate)) {
          final end =
              DateTime(anchor.year + 1, anchor.month, anchor.day)
                  .subtract(const Duration(days: 1));
          return (toIsoDate(anchor), toIsoDate(end));
        }
        var pStart = anchor;
        while (true) {
          final next =
              DateTime(pStart.year + 1, pStart.month, pStart.day);
          if (next.isAfter(todayDate)) break;
          pStart = next;
        }
        final yEnd =
            DateTime(pStart.year + 1, pStart.month, pStart.day)
                .subtract(const Duration(days: 1));
        return (toIsoDate(pStart), toIsoDate(yEnd));

      default:
        return (anchorDateStr, anchorDateStr);
    }
  }
}
