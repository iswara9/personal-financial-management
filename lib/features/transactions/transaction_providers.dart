import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/models/provider_types.dart';
import '../../providers/database_provider.dart';

part 'transaction_providers.g.dart';

@riverpod
Future<List<TransactionItem>> transactionsForPeriod(
  Ref ref,
  String periodCode, {
  String? typeFilter,
  String? categoryId,
  String? searchText,
}) async {
  final db = ref.watch(databaseProvider);
  return db.transactionDao.getTransactionItemsForPeriod(
    periodCode,
    type: typeFilter,
    categoryId: categoryId,
    searchText: searchText,
  );
}

@riverpod
Future<List<CategoryItem>> categoriesByType(
  Ref ref,
  String type,
) async {
  final db = ref.watch(databaseProvider);
  return db.transactionDao.getCategoryItemsByType(type);
}

@riverpod
Future<List<SubcategoryItem>> subcategoriesForCategory(
  Ref ref,
  String categoryId,
) async {
  final db = ref.watch(databaseProvider);
  return db.transactionDao.getSubcategoryItemsForCategory(categoryId);
}

@riverpod
Future<List<RecurringRuleItem>> recurringRules(
  Ref ref,
) async {
  final db = ref.watch(databaseProvider);
  return db.transactionDao.getAllRecurringRuleItems();
}

/// What the income / expense cards are made of, for the breakdown sheet.
@riverpod
Future<List<FlowBreakdownRow>> flowBreakdown(
  Ref ref,
  String periodCode,
) async {
  final db = ref.watch(databaseProvider);
  return db.transactionDao.getFlowBreakdown(periodCode: periodCode);
}

@riverpod
Future<List<FlowBreakdownRow>> flowBreakdownForYear(Ref ref, int year) async {
  final db = ref.watch(databaseProvider);
  return db.transactionDao.getFlowBreakdown(year: year);
}

@riverpod
Future<TransactionKpisData> transactionKpis(
  Ref ref,
  String periodCode,
) async {
  final db = ref.watch(databaseProvider);
  final income =
      await db.transactionDao.getTotalByTypeForPeriod(periodCode, 'INCOME');
  final withdrawals = await db.transactionDao
      .getTotalByTypeForPeriod(periodCode, 'INVESTMENT_WITHDRAWAL');
  final expense =
      await db.transactionDao.getTotalByTypeForPeriod(periodCode, 'EXPENSE');
  final contributions = await db.transactionDao
      .getTotalByTypeForPeriod(periodCode, 'INVESTMENT_CONTRIBUTION');
  // Withdrawals are cash inflows (money returning to your wallet) → income.
  // Contributions are cash outflows (money leaving your wallet) → expense.
  final totalIncome = income + withdrawals;
  final totalExpense = expense + contributions;
  final savings = totalIncome - totalExpense;
  return TransactionKpisData(income: totalIncome, expense: totalExpense, savings: savings);
}

@riverpod
Future<List<TransactionItem>> transactionsForYear(
  Ref ref,
  int year, {
  String? searchText,
}) async {
  final db = ref.watch(databaseProvider);
  return db.transactionDao.getTransactionItemsForYear(
    year,
    searchText: searchText,
  );
}

@riverpod
Future<TransactionKpisData> transactionKpisForYear(
  Ref ref,
  int year,
) async {
  final db = ref.watch(databaseProvider);
  final txDao = db.transactionDao;
  final income = await txDao.getTotalByTypeForYear(year, 'INCOME');
  final withdrawals = await txDao.getTotalByTypeForYear(year, 'INVESTMENT_WITHDRAWAL');
  final expense = await txDao.getTotalByTypeForYear(year, 'EXPENSE');
  final contributions = await txDao.getTotalByTypeForYear(year, 'INVESTMENT_CONTRIBUTION');
  final totalIncome = income + withdrawals;
  final totalExpense = expense + contributions;
  final savings = totalIncome - totalExpense;
  return TransactionKpisData(income: totalIncome, expense: totalExpense, savings: savings);
}
