import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/database/app_database.dart';
import '../../core/models/provider_types.dart';
import '../../providers/database_provider.dart';

part 'investment_providers.g.dart';

@riverpod
Future<List<InvestmentItem>> allInvestments(Ref ref) async {
  final db = ref.watch(databaseProvider);
  return db.investmentDao.getAllInvestmentItems();
}

@riverpod
Future<List<InstrumentSummaryItem>> instrumentSummary(Ref ref) async {
  final db = ref.watch(databaseProvider);
  return db.investmentDao.getInstrumentSummary();
}

@riverpod
Future<int> investmentKpiTotal(Ref ref) async {
  final db = ref.watch(databaseProvider);
  final today = DateTime.now().toIso8601String().substring(0, 10);
  return db.investmentDao.getTotalInvestedAmountAsOf(today);
}

@riverpod
Future<int> investmentKpiAllocated(Ref ref) async {
  final db = ref.watch(databaseProvider);
  final today = DateTime.now().toIso8601String().substring(0, 10);
  return db.investmentDao.getGoalAllocatedAsOf(today);
}

@riverpod
Future<List<InvestmentRecordItem>> allRecords(Ref ref) async {
  final db = ref.watch(databaseProvider);
  return db.investmentDao.getAllRecordItems();
}

@riverpod
Future<List<InvestmentRecordItem>> recordsForPeriod(
  Ref ref,
  String periodCode,
) async {
  final db = ref.watch(databaseProvider);
  return db.investmentDao.getRecordItemsForPeriod(periodCode);
}

@riverpod
Future<List<InvestmentRecordItem>> recordsForYear(
  Ref ref,
  int year,
) async {
  final db = ref.watch(databaseProvider);
  return db.investmentDao.getRecordItemsForYear(year);
}

@riverpod
Future<List<GoalItem>> activeGoals(Ref ref) async {
  final db = ref.watch(databaseProvider);
  return db.goalDao.getInProgressGoalItems();
}
