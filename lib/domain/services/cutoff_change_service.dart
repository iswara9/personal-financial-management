import '../../core/database/app_database.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/period_calculator.dart';

/// Handles the atomic reassignment of all transactions when the cut-off day changes.
///
/// Every step runs inside a single DB transaction:
///   1. Save the new cut-off day to settings.
///   2. Load all transactions and compute the new period_code for each.
///   3. Upsert the required financial_periods rows with the new cut-off day.
///   4. Update every transaction's period_code.
///   5. Append an entry to period_config_history for auditing.
///
/// Original transaction_date values are never touched.
/// Old financial_periods rows from the previous cut-off are intentionally left
/// in place — removing them risks deleting the current period when it has no
/// transactions yet, which causes providers to fail on re-evaluation.
class CutoffChangeService {
  const CutoffChangeService(this._db);

  final AppDatabase _db;

  /// Atomically reassigns all transactions to the correct period for
  /// [newCutoffDay] (1–28).  Returns the total number of transactions
  /// that were processed.
  Future<int> reassignAllTransactions(int newCutoffDay) {
    assert(newCutoffDay >= 1 && newCutoffDay <= 28);

    return _db.transaction<int>(() async {
      // ── 1. Persist the new setting ──────────────────────────────────────────
      await _db.customStatement(
        "INSERT OR REPLACE INTO settings(setting_key, setting_value) VALUES('cut_off_day', ?)",
        [newCutoffDay.toString()],
      );

      // ── 2. Load all transactions and compute new periods ────────────────────
      // txNewCode  : transaction_id  → new period_code
      // newPeriods : period_code     → (start, end, year) for upsert
      final rows = await _db.customSelect(
        'SELECT transaction_id, transaction_date FROM transactions',
      ).get();

      final txNewCode = <String, String>{};
      final newPeriods = <String, _PeriodInfo>{};

      for (final row in rows) {
        final txId = row.read<String>('transaction_id');
        final date = DateTime.parse(row.read<String>('transaction_date'));
        final code = financialPeriodCode(date, newCutoffDay);
        txNewCode[txId] = code;

        if (!newPeriods.containsKey(code)) {
          final start = periodStartDate(date, newCutoffDay);
          final end = periodEndDate(date, newCutoffDay);
          newPeriods[code] = _PeriodInfo(
            startDate: toIsoDate(start),
            endDate: toIsoDate(end),
            financialYear: financialYearFromCode(code),
          );
        }
      }

      // ── 3. Upsert required financial_periods rows ───────────────────────────
      for (final entry in newPeriods.entries) {
        final p = entry.value;
        await _db.customStatement(
          'INSERT OR REPLACE INTO financial_periods '
          '(period_code, start_date, end_date, financial_year, cutoff_day) '
          'VALUES (?, ?, ?, ?, ?)',
          [entry.key, p.startDate, p.endDate, p.financialYear, newCutoffDay],
        );
      }

      // ── 4. Update each transaction's period_code ────────────────────────────
      for (final entry in txNewCode.entries) {
        await _db.customStatement(
          'UPDATE transactions SET period_code = ? WHERE transaction_id = ?',
          [entry.value, entry.key],
        );
      }

      // ── 5. Log the change for auditing ──────────────────────────────────────
      final today = DateTime.now().toIso8601String().substring(0, 10);
      await _db.customStatement(
        'INSERT INTO period_config_history (cutoff_day, effective_from) VALUES (?, ?)',
        [newCutoffDay, today],
      );

      return rows.length;
    });
  }
}

class _PeriodInfo {
  final String startDate;
  final String endDate;
  final int financialYear;

  const _PeriodInfo({
    required this.startDate,
    required this.endDate,
    required this.financialYear,
  });
}
