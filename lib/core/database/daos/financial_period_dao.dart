import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/financial_periods_table.dart';
import '../../utils/date_formatter.dart';
import '../../utils/period_calculator.dart';

class FinancialPeriodDao extends DatabaseAccessor<AppDatabase> {
  FinancialPeriodDao(super.db);

  Future<FinancialPeriodsTableData?> getPeriodByCode(String code) async {
    return (select(db.financialPeriodsTable)
          ..where((t) => t.periodCode.equals(code)))
        .getSingleOrNull();
  }

  Future<void> insertPeriod(FinancialPeriodsTableCompanion period) async {
    await into(db.financialPeriodsTable).insertOnConflictUpdate(period);
  }

  Future<List<FinancialPeriodsTableData>> getPeriodsForYear(int year) async {
    return (select(db.financialPeriodsTable)
          ..where((t) => t.financialYear.equals(year))
          ..orderBy([(t) => OrderingTerm.asc(t.startDate)]))
        .get();
  }

  Future<List<FinancialPeriodsTableData>> getAllPeriods() async {
    return (select(db.financialPeriodsTable)
          ..orderBy([(t) => OrderingTerm.asc(t.startDate)]))
        .get();
  }

  /// Returns all distinct financial years with period data, ascending.
  Future<List<int>> getFinancialYears() async {
    final rows = await db.customSelect(
      'SELECT DISTINCT financial_year FROM financial_periods ORDER BY financial_year',
    ).get();
    return rows.map((r) => r.read<int>('financial_year')).toList();
  }

  Future<FinancialPeriodsTableData?> getPeriodContainingDate(
    String isoDate,
  ) async {
    return (select(db.financialPeriodsTable)
          ..where(
            (t) => t.startDate.isSmallerOrEqualValue(isoDate) &
                t.endDate.isBiggerOrEqualValue(isoDate),
          ))
        .getSingleOrNull();
  }

  /// Returns the period_code for today, creating the row if it doesn't exist.
  Future<String> getCurrentPeriodCode() async {
    final cutoffDay = await db.settingsDao.getCutoffDay();
    final now = DateTime.now();
    final code = financialPeriodCode(now, cutoffDay);
    final existing = await getPeriodByCode(code);
    if (existing != null) return code;
    final start = periodStartDate(now, cutoffDay);
    final end = periodEndDate(now, cutoffDay);
    await insertPeriod(FinancialPeriodsTableCompanion.insert(
      periodCode: code,
      startDate: toIsoDate(start),
      endDate: toIsoDate(end),
      financialYear: financialYearFromCode(code),
      cutoffDay: cutoffDay,
    ));
    return code;
  }
}
