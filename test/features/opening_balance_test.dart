// Verifies OPENING_BALANCE investment records and the net-worth trend SQL.
// Run with: flutter test test/features/opening_balance_test.dart

import 'package:drift/drift.dart' show Value, Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finlife/core/database/app_database.dart';

AppDatabase _openTestDb() => AppDatabase.forTesting(NativeDatabase.memory());

Future<void> _seedPeriod(AppDatabase db, String code, String start, String end) {
  return db.customStatement(
    'INSERT OR IGNORE INTO financial_periods(period_code, start_date, end_date, financial_year, cutoff_day) '
    'VALUES(?,?,?,?,?)',
    [code, start, end, 2000 + int.parse(code.split('-')[1]), 25],
  );
}

void main() {
  late AppDatabase db;

  setUp(() async {
    db = _openTestDb();
    await db.customSelect('SELECT 1').get(); // force onCreate
  });

  tearDown(() async => db.close());

  test('OPENING_BALANCE record needs no linked transaction', () async {
    await db.customStatement(
      'INSERT INTO investments(investment_id, investment_name, investment_type, created_at, updated_at) '
      "VALUES('inv-1','Mutual Funds','Mutual Fund','now','now')",
    );

    await db.investmentDao.insertRecord(
      InvestmentRecordsTableCompanion.insert(
        investmentRecordId: 'rec-ob',
        investmentId: 'inv-1',
        transactionId: const Value(null),
        recordType: 'OPENING_BALANCE',
        investmentDate: '2026-01-01',
        amount: 50000000,
        createdAt: 'now',
        updatedAt: 'now',
      ),
    );

    // Counts toward the portfolio total...
    final total = await db.investmentDao.getTotalInvestedAmountAsOf('2026-12-31');
    expect(total, 50000000);

    // ...and toward the instrument balance view the triggers rely on.
    final balance = await db.investmentDao.getInstrumentBalance('inv-1');
    expect(balance, 50000000);

    // ...but writes no transaction, so it never touches cash.
    final txCount = await db
        .customSelect('SELECT COUNT(*) AS c FROM transactions')
        .getSingle();
    expect(txCount.read<int>('c'), 0);
  });

  test('two OPENING_BALANCE records coexist under the unique tx index', () async {
    await db.customStatement(
      'INSERT INTO investments(investment_id, investment_name, investment_type, created_at, updated_at) '
      "VALUES('inv-1','Mutual Funds','Mutual Fund','now','now')",
    );
    await db.customStatement(
      'INSERT INTO investments(investment_id, investment_name, investment_type, created_at, updated_at) '
      "VALUES('inv-2','Stocks','Stock','now','now')",
    );

    for (final (id, inv, amt) in [
      ('rec-1', 'inv-1', 50000000),
      ('rec-2', 'inv-2', 1000000),
    ]) {
      await db.investmentDao.insertRecord(
        InvestmentRecordsTableCompanion.insert(
          investmentRecordId: id,
          investmentId: inv,
          transactionId: const Value(null),
          recordType: 'OPENING_BALANCE',
          investmentDate: '2026-01-01',
          amount: amt,
          createdAt: 'now',
          updatedAt: 'now',
        ),
      );
    }

    expect(
      await db.investmentDao.getTotalInvestedAmountAsOf('2026-12-31'),
      51000000,
    );
  });

  test('net worth trend matches the KPI formula period by period', () async {
    await db.settingsDao.setOpeningCashBalance(10000000);
    await db.settingsDao.setOpeningBalanceDate('2026-01-01');

    await _seedPeriod(db, 'Jan-26', '2025-12-26', '2026-01-25');
    await _seedPeriod(db, 'Feb-26', '2026-01-26', '2026-02-25');

    await db.customStatement(
      'INSERT INTO investments(investment_id, investment_name, investment_type, created_at, updated_at) '
      "VALUES('inv-1','Mutual Funds','Mutual Fund','now','now')",
    );

    // Pre-existing holding, no cash movement.
    await db.investmentDao.insertRecord(
      InvestmentRecordsTableCompanion.insert(
        investmentRecordId: 'rec-ob',
        investmentId: 'inv-1',
        transactionId: const Value(null),
        recordType: 'OPENING_BALANCE',
        investmentDate: '2026-01-01',
        amount: 50000000,
        createdAt: 'now',
        updatedAt: 'now',
      ),
    );

    // Salary in January.
    await db.customStatement(
      'INSERT INTO transactions(transaction_id, transaction_date, type, amount, period_code, created_at, updated_at) '
      "VALUES('tx-inc','2026-01-10','INCOME',5000000,'Jan-26','now','now')",
    );

    // February: move 2jt of cash into the fund (contribution + linked tx).
    await db.customStatement(
      'INSERT INTO transactions(transaction_id, transaction_date, type, amount, period_code, created_at, updated_at) '
      "VALUES('tx-con','2026-02-01','INVESTMENT_CONTRIBUTION',2000000,'Feb-26','now','now')",
    );
    await db.investmentDao.insertRecord(
      InvestmentRecordsTableCompanion.insert(
        investmentRecordId: 'rec-con',
        investmentId: 'inv-1',
        transactionId: const Value('tx-con'),
        recordType: 'CONTRIBUTION',
        investmentDate: '2026-02-01',
        amount: 2000000,
        createdAt: 'now',
        updatedAt: 'now',
      ),
    );

    final rows = await db.customSelect(
      '''
      SELECT period_code,
        COALESCE((
          SELECT SUM(CASE type
                     WHEN 'INCOME'                  THEN  amount
                     WHEN 'EXPENSE'                 THEN -amount
                     WHEN 'INVESTMENT_CONTRIBUTION' THEN -amount
                     WHEN 'INVESTMENT_WITHDRAWAL'   THEN  amount
                     ELSE 0 END)
          FROM transactions
          WHERE type IN ('INCOME','EXPENSE',
                         'INVESTMENT_CONTRIBUTION','INVESTMENT_WITHDRAWAL')
            AND transaction_date >= ?
            AND transaction_date <= p.end_date
        ), 0) AS cash_balance,
        COALESCE((
          SELECT SUM(CASE record_type
                     WHEN 'CONTRIBUTION'    THEN  amount
                     WHEN 'OPENING_BALANCE' THEN  amount
                     WHEN 'WITHDRAWAL'      THEN -amount
                     ELSE 0 END)
          FROM investment_records
          WHERE investment_date <= p.end_date
        ), 0) AS total_investment
      FROM financial_periods p
      ORDER BY p.start_date
      ''',
      variables: [Variable('2026-01-01')],
    ).get();

    const obBalance = 10000000;
    final netWorth = {
      for (final r in rows)
        r.read<String>('period_code'):
            obBalance + r.read<int>('cash_balance') + r.read<int>('total_investment')
    };

    // Jan: 10jt cash + 5jt salary + 50jt opening holding.
    expect(netWorth['Jan-26'], 65000000);
    // Feb: contributing 2jt moves cash into the fund — net worth is unchanged.
    expect(netWorth['Feb-26'], 65000000);
  });

  test('trend yields one row per period and stops at the last with data',
      () async {
    await db.settingsDao.setOpeningCashBalance(0);
    await db.settingsDao.setOpeningBalanceDate('2026-01-01');

    // Cutoff day 25, so stored end_date differs from the calendar month end.
    // A plain UNION would emit each of these twice.
    await _seedPeriod(db, 'Jan-26', '2025-12-26', '2026-01-25');
    await _seedPeriod(db, 'Feb-26', '2026-01-26', '2026-02-25');
    // Current period auto-created on launch, but holding no data.
    await _seedPeriod(db, 'Nov-26', '2026-10-26', '2026-11-25');

    for (final (id, date, code) in [
      ('tx-1', '2026-01-10', 'Jan-26'),
      ('tx-2', '2026-02-10', 'Feb-26'),
    ]) {
      await db.customStatement(
        'INSERT INTO transactions(transaction_id, transaction_date, type, amount, period_code, created_at, updated_at) '
        "VALUES(?,?,'INCOME',1000000,?,'now','now')",
        [id, date, code],
      );
    }

    final trend = await ref_netWorthTrend(db, 2026);

    // Jan and Feb once each; Nov dropped for having no data.
    expect(trend, ['Jan-26', 'Feb-26']);
  });
}

/// Runs the netWorthTrend SQL and returns the period codes it produced.
Future<List<String>> ref_netWorthTrend(AppDatabase db, int year) async {
  const month = '''CASE SUBSTR(period_code, 1, 3)
        WHEN 'Jan' THEN 1  WHEN 'Feb' THEN 2  WHEN 'Mar' THEN 3
        WHEN 'Apr' THEN 4  WHEN 'May' THEN 5  WHEN 'Jun' THEN 6
        WHEN 'Jul' THEN 7  WHEN 'Aug' THEN 8  WHEN 'Sep' THEN 9
        WHEN 'Oct' THEN 10 WHEN 'Nov' THEN 11 WHEN 'Dec' THEN 12
      END''';
  const yr = "CAST(('20' || SUBSTR(period_code, 5, 2)) AS INTEGER)";
  const sortKey = '($yr * 100 + $month)';
  const firstDay =
      "('20' || SUBSTR(period_code, 5, 2) || '-' || PRINTF('%02d', $month) || '-01')";

  final rows = await db.customSelect('''
    WITH all_periods AS (
      SELECT period_code, start_date, end_date, $sortKey AS sort_key
      FROM financial_periods
      WHERE $yr = ?
      UNION ALL
      SELECT t.period_code,
             DATE($firstDay) AS start_date,
             DATE($firstDay, '+1 month', '-1 day') AS end_date,
             $sortKey AS sort_key
      FROM (
        SELECT DISTINCT period_code FROM transactions WHERE $yr = ?
      ) t
      WHERE NOT EXISTS (
        SELECT 1 FROM financial_periods f WHERE f.period_code = t.period_code
      )
    )
    SELECT period_code
    FROM all_periods
    WHERE all_periods.start_date <= (
      SELECT MAX(d) FROM (
        SELECT MAX(transaction_date) AS d FROM transactions
        UNION ALL
        SELECT MAX(investment_date) AS d FROM investment_records
      )
    )
    ORDER BY sort_key
  ''', variables: [Variable(year), Variable(year)]).get();

  return rows.map((r) => r.read<String>('period_code')).toList();
}
