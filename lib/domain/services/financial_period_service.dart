import '../../core/database/app_database.dart';
import '../../core/database/tables/financial_periods_table.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/period_calculator.dart';

/// Ensures the [financial_periods] row for a given transaction date exists
/// and returns its period_code. Creates the row on first use.
///
/// The period rule is chosen by TRANSACTION DATE, never by entry time (AC-14).
class FinancialPeriodService {
  const FinancialPeriodService(this._db);

  final AppDatabase _db;

  /// Returns the period_code for [date] using the current cut-off day.
  /// Creates the period row in [financial_periods] if it does not yet exist.
  Future<String> getOrCreatePeriodCode(DateTime date) async {
    final cutoffDay = await _db.settingsDao.getCutoffDay();
    final code = financialPeriodCode(date, cutoffDay);

    final existing = await _db.financialPeriodDao.getPeriodByCode(code);
    if (existing != null) return code;

    final start = periodStartDate(date, cutoffDay);
    final end = periodEndDate(date, cutoffDay);

    await _db.financialPeriodDao.insertPeriod(
      FinancialPeriodsTableCompanion.insert(
        periodCode: code,
        startDate: toIsoDate(start),
        endDate: toIsoDate(end),
        financialYear: financialYearFromCode(code),
        cutoffDay: cutoffDay,
      ),
    );

    return code;
  }

  /// Ensures all 12 period rows for [financialYear] exist (creates missing ones).
  /// Used when initialising the dashboard for a year that has no data yet.
  Future<void> ensureYearPeriods(int financialYear) async {
    final cutoffDay = await _db.settingsDao.getCutoffDay();

    for (var month = 1; month <= 12; month++) {
      // The period "Jan-26" ends in January; we probe a date that lands in that period.
      // Use the cutoff day itself as a convenient probe date in the target month.
      final probeDate = DateTime(
        financialYear,
        month,
        cutoffDay == 1 ? 1 : cutoffDay - 1,
      );
      await getOrCreatePeriodCode(probeDate);
    }
  }

  /// Returns the period_code for today.
  Future<String> currentPeriodCode() =>
      getOrCreatePeriodCode(DateTime.now());
}
