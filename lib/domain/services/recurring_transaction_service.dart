import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/database/app_database.dart';
import '../../core/database/tables/investment_records_table.dart';
import '../../core/database/tables/recurring_transactions_table.dart';
import '../../core/database/tables/transactions_table.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/period_calculator.dart';
import 'financial_period_service.dart';
import 'goal_auto_complete_service.dart';

const _uuid = Uuid();

/// Generates all due recurring transaction instances up to [now] (catch-up).
///
/// Idempotent: the UNIQUE index (recurring_id, transaction_date) ensures
/// re-running generates no duplicates (AC-8).
///
/// An INVESTMENT_CONTRIBUTION also creates the matching investment_records row
/// atomically (AC-18).
class RecurringTransactionService {
  RecurringTransactionService(this._db)
      : _periodService = FinancialPeriodService(_db),
        _goalService = GoalAutoCompleteService(_db);

  final AppDatabase _db;
  final FinancialPeriodService _periodService;
  final GoalAutoCompleteService _goalService;

  /// Entry point: called on app launch and resume.
  Future<List<String>> generateDueInstances(DateTime now) async {
    final rules = await _db.customSelect(
      '''
      SELECT
        recurring_id, description, type, category_id, subcategory_id,
        investment_id, goal_id, amount, frequency, start_date, end_date,
        next_run_date, is_active
      FROM recurring_transactions
      WHERE is_active = 1
      ''',
    ).get();

    final generated = <String>[];

    for (final rule in rules) {
      final recurringId = rule.read<String>('recurring_id');
      final type = rule.read<String>('type');
      final frequency = rule.read<String>('frequency');
      final startDate = fromIsoDate(rule.read<String>('start_date'));
      final endDateRaw = rule.read<String?>('end_date');
      final endDate = endDateRaw != null ? fromIsoDate(endDateRaw) : null;
      final nextRunRaw = rule.read<String>('next_run_date');
      var nextRun = fromIsoDate(nextRunRaw);

      // Collect all due dates up to now
      final dueDates = <DateTime>[];
      while (!nextRun.isAfter(now)) {
        if (endDate != null && nextRun.isAfter(endDate)) break;
        dueDates.add(nextRun);
        nextRun = _advance(nextRun, frequency, startDate);
      }

      for (final dueDate = dueDates.isEmpty ? null : dueDates.first;
          dueDate != null;
          ) {
        // inner loop is below
        break;
      }

      for (final due in dueDates) {
        final isoDate = toIsoDate(due);
        final alreadyExists = await _transactionExists(recurringId, isoDate);
        if (alreadyExists) continue;

        final txId = _uuid.v4();
        final periodCode =
            await _periodService.getOrCreatePeriodCode(due);
        final now2 = DateTime.now().toIso8601String();

        await _db.transaction(() async {
          await _db.transactionDao.insertTransaction(
            TransactionsTableCompanion.insert(
              transactionId: txId,
              transactionDate: isoDate,
              type: type,
              categoryId: Value(rule.read<String?>('category_id')),
              subcategoryId: Value(rule.read<String?>('subcategory_id')),
              description: Value(rule.read<String>('description')),
              amount: rule.read<int>('amount'),
              periodCode: periodCode,
              recurringId: Value(recurringId),
              notes: const Value(null),
              createdAt: now2,
              updatedAt: now2,
            ),
          );

          if (type == 'INVESTMENT_CONTRIBUTION') {
            final investmentId = rule.read<String?>('investment_id');
            if (investmentId == null) {
              // Rule without an instrument is rejected (AC-18)
              throw StateError(
                'Recurring rule $recurringId has no investment_id',
              );
            }
            final goalId = rule.read<String?>('goal_id');
            final recordId = _uuid.v4();

            await _db.investmentDao.insertRecord(
              InvestmentRecordsTableCompanion.insert(
                investmentRecordId: recordId,
                investmentId: investmentId,
                transactionId: Value(txId),
                recordType: 'CONTRIBUTION',
                investmentDate: isoDate,
                amount: rule.read<int>('amount'),
                goalId: Value(goalId),
                notes: const Value(null),
                createdAt: now2,
                updatedAt: now2,
              ),
            );

            // Auto-complete evaluation in the same DB transaction
            if (goalId != null) {
              await _goalService.onInvestmentRecordChanged(goalId);
            }
          }
        });

        generated.add(txId);
      }

      // Advance next_run_date past now
      var updatedNextRun = fromIsoDate(nextRunRaw);
      while (!updatedNextRun.isAfter(now)) {
        if (endDate != null && updatedNextRun.isAfter(endDate)) break;
        updatedNextRun = _advance(updatedNextRun, frequency, startDate);
      }
      if (toIsoDate(updatedNextRun) != nextRunRaw) {
        await _db.customStatement(
          'UPDATE recurring_transactions SET next_run_date = ?, updated_at = ? WHERE recurring_id = ?',
          [
            toIsoDate(updatedNextRun),
            DateTime.now().toIso8601String(),
            recurringId,
          ],
        );
      }
    }

    return generated;
  }

  Future<bool> _transactionExists(String recurringId, String isoDate) async {
    final row = await _db.customSelect(
      'SELECT 1 FROM transactions WHERE recurring_id = ? AND transaction_date = ? LIMIT 1',
      variables: [Variable(recurringId), Variable(isoDate)],
    ).getSingleOrNull();
    return row != null;
  }

  /// Advances [current] by one period of [frequency], using [ruleStart]
  /// for the anchor day (to handle day-29/30/31 clamping correctly).
  DateTime _advance(DateTime current, String frequency, DateTime ruleStart) {
    switch (frequency) {
      case 'DAILY':
        return current.add(const Duration(days: 1));
      case 'WEEKDAYS':
        var next = current.add(const Duration(days: 1));
        // Skip Saturday (6) and Sunday (7)
        while (next.weekday == DateTime.saturday ||
            next.weekday == DateTime.sunday) {
          next = next.add(const Duration(days: 1));
        }
        return next;
      case 'WEEKLY':
        return current.add(const Duration(days: 7));
      case 'MONTHLY':
        final targetDay = ruleStart.day;
        final nextMonth = current.month == 12
            ? DateTime(current.year + 1, 1, 1)
            : DateTime(current.year, current.month + 1, 1);
        final lastDay = DateTime(nextMonth.year, nextMonth.month + 1, 0).day;
        return DateTime(
          nextMonth.year,
          nextMonth.month,
          targetDay > lastDay ? lastDay : targetDay,
        );
      case 'YEARLY':
        final targetMonth = ruleStart.month;
        final targetDay = ruleStart.day;
        final nextYear = current.year + 1;
        final lastDay =
            DateTime(nextYear, targetMonth + 1, 0).day;
        return DateTime(
          nextYear,
          targetMonth,
          targetDay > lastDay ? lastDay : targetDay,
        );
      default:
        throw ArgumentError('Unknown frequency: $frequency');
    }
  }
}
