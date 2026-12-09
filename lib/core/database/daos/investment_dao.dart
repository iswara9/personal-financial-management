import 'package:drift/drift.dart';

import '../app_database.dart';
import '../views/instrument_balance_view.dart';
import '../../models/provider_types.dart';

class InvestmentDao extends DatabaseAccessor<AppDatabase> {
  InvestmentDao(super.db);

  // ── Instruments ──────────────────────────────────────────────────────────

  Future<void> insertInvestment(InvestmentsTableCompanion investment) async {
    await into(db.investmentsTable).insert(investment);
  }

  Future<void> updateInvestment(InvestmentsTableCompanion investment) async {
    await (update(db.investmentsTable)
          ..where((t) => t.investmentId.equals(investment.investmentId.value)))
        .write(investment);
  }

  Future<List<InvestmentsTableData>> getAllInvestments() async {
    return (select(db.investmentsTable)
          ..orderBy([(t) => OrderingTerm.asc(t.investmentName)]))
        .get();
  }

  Future<InvestmentsTableData?> getInvestmentById(String id) async {
    return (select(db.investmentsTable)
          ..where((t) => t.investmentId.equals(id)))
        .getSingleOrNull();
  }

  // ── Investment records ───────────────────────────────────────────────────

  Future<void> insertRecord(InvestmentRecordsTableCompanion record) async {
    await into(db.investmentRecordsTable).insert(record);
  }

  Future<bool> updateRecord(InvestmentRecordsTableCompanion record) async {
    return update(db.investmentRecordsTable).replace(record);
  }

  Future<int> deleteRecord(String id) async {
    return (delete(db.investmentRecordsTable)
          ..where((t) => t.investmentRecordId.equals(id)))
        .go();
  }

  Future<InvestmentRecordsTableData?> getRecordById(String id) async {
    return (select(db.investmentRecordsTable)
          ..where((t) => t.investmentRecordId.equals(id)))
        .getSingleOrNull();
  }

  Future<InvestmentRecordsTableData?> getRecordByTransactionId(
    String txId,
  ) async {
    return (select(db.investmentRecordsTable)
          ..where((t) => t.transactionId.equals(txId)))
        .getSingleOrNull();
  }

  Future<List<InvestmentRecordsTableData>> getRecordsForInvestment(
    String investmentId,
  ) async {
    return (select(db.investmentRecordsTable)
          ..where((t) => t.investmentId.equals(investmentId))
          ..orderBy([(t) => OrderingTerm.desc(t.investmentDate)]))
        .get();
  }

  // ── Balances ─────────────────────────────────────────────────────────────

  Future<List<InstrumentBalance>> getInstrumentBalances() async {
    final rows = await db
        .customSelect('SELECT investment_id, invested_amount FROM v_instrument_balance')
        .get();
    return rows
        .map(
          (r) => InstrumentBalance(
            investmentId: r.read<String>('investment_id'),
            investedAmount: r.read<int>('invested_amount'),
          ),
        )
        .toList();
  }

  Future<int> getInstrumentBalance(String investmentId) async {
    final row = await db.customSelect(
      'SELECT invested_amount FROM v_instrument_balance WHERE investment_id = ?',
      variables: [Variable(investmentId)],
    ).getSingleOrNull();
    return row?.read<int>('invested_amount') ?? 0;
  }

  /// Current invested amount per instrument, keyed by lower-cased name.
  ///
  /// The withdrawal guard (trg_ir_ai) checks the instrument's *running* total
  /// after every insert, and v_instrument_balance sums every record with no
  /// date filter. So a bulk import has to know what each instrument already
  /// holds before it can tell a withdrawal that is genuinely too large from
  /// one that is merely being written out of order.
  Future<Map<String, int>> getInstrumentBalancesByName() async {
    final rows = await db.customSelect('''
      SELECT LOWER(i.investment_name) AS name, b.invested_amount
      FROM investments i
      JOIN v_instrument_balance b ON b.investment_id = i.investment_id
    ''').get();
    return {
      for (final r in rows)
        r.read<String>('name'): r.read<int>('invested_amount'),
    };
  }

  /// Lower-cased names of every instrument that already carries an
  /// OPENING_BALANCE record.
  ///
  /// An opening balance states what a holding was worth before tracking began,
  /// so it is entered once. Importing the same sheet twice would otherwise add
  /// a second one and double that holding's contribution to net worth, with
  /// nothing on screen to show why.
  Future<Set<String>> getInstrumentNamesWithOpeningBalance() async {
    final rows = await db.customSelect(
      '''
      SELECT DISTINCT LOWER(i.investment_name) AS name
      FROM investment_records r
      JOIN investments i ON i.investment_id = r.investment_id
      WHERE r.record_type = 'OPENING_BALANCE'
      ''',
    ).get();
    return {for (final r in rows) r.read<String>('name')};
  }

  /// Total invested amount across all instruments as of [asOfDate] (ISO-8601).
  Future<int> getTotalInvestedAmountAsOf(String asOfDate) async {
    final row = await db.customSelect(
      '''
      SELECT COALESCE(
        SUM(CASE record_type
              WHEN 'CONTRIBUTION'    THEN  amount
              WHEN 'OPENING_BALANCE' THEN  amount
              WHEN 'WITHDRAWAL'      THEN -amount END),
        0
      ) AS invested_amount
      FROM investment_records
      WHERE investment_date <= ?
      ''',
      variables: [Variable(asOfDate)],
    ).getSingle();
    return row.read<int>('invested_amount');
  }

  /// Goal-allocated amount = SUM of contributions-withdrawals where goal_id IS NOT NULL,
  /// as of [asOfDate].
  Future<int> getGoalAllocatedAsOf(String asOfDate) async {
    final row = await db.customSelect(
      '''
      SELECT COALESCE(
        SUM(CASE record_type
              WHEN 'CONTRIBUTION'    THEN  amount
              WHEN 'OPENING_BALANCE' THEN  amount
              WHEN 'WITHDRAWAL'      THEN -amount END),
        0
      ) AS allocated
      FROM investment_records
      WHERE goal_id IS NOT NULL AND investment_date <= ?
      ''',
      variables: [Variable(asOfDate)],
    ).getSingle();
    return row.read<int>('allocated');
  }

  /// All investment records ordered by date descending.
  Future<List<InvestmentRecordsTableData>> getAllRecords() async {
    return (select(db.investmentRecordsTable)
          ..orderBy([(t) => OrderingTerm.desc(t.investmentDate)]))
        .get();
  }

  // ── Plain-Dart wrappers (safe for Riverpod provider return types) ──────────

  Future<List<InvestmentItem>> getAllInvestmentItems() async {
    final rows = await getAllInvestments();
    return rows
        .map(
          (r) => InvestmentItem(
            investmentId: r.investmentId,
            investmentName: r.investmentName,
            investmentType: r.investmentType,
            notes: r.notes,
            createdAt: r.createdAt,
            updatedAt: r.updatedAt,
          ),
        )
        .toList();
  }

  Future<List<InvestmentRecordItem>> getAllRecordItems() async {
    final rows = await getAllRecords();
    return rows
        .map(
          (r) => InvestmentRecordItem(
            investmentRecordId: r.investmentRecordId,
            investmentId: r.investmentId,
            transactionId: r.transactionId,
            recordType: r.recordType,
            investmentDate: r.investmentDate,
            amount: r.amount,
            goalId: r.goalId,
            notes: r.notes,
            createdAt: r.createdAt,
            updatedAt: r.updatedAt,
          ),
        )
        .toList();
  }

  Future<List<InvestmentRecordItem>> getRecordItemsForPeriod(
    String periodCode,
  ) async {
    final rows = await db.customSelect(
      '''
      SELECT ir.investment_record_id, ir.investment_id, ir.transaction_id,
             ir.record_type, ir.investment_date, ir.amount, ir.goal_id,
             ir.notes, ir.created_at, ir.updated_at
      FROM investment_records ir
      JOIN transactions t ON t.transaction_id = ir.transaction_id
      WHERE t.period_code = ?
      ORDER BY ir.investment_date DESC
      ''',
      variables: [Variable(periodCode)],
    ).get();
    return rows
        .map(
          (r) => InvestmentRecordItem(
            investmentRecordId: r.read<String>('investment_record_id'),
            investmentId: r.read<String>('investment_id'),
            transactionId: r.readNullable<String>('transaction_id'),
            recordType: r.read<String>('record_type'),
            investmentDate: r.read<String>('investment_date'),
            amount: r.read<int>('amount'),
            goalId: r.read<String?>('goal_id'),
            notes: r.read<String?>('notes'),
            createdAt: r.read<String>('created_at'),
            updatedAt: r.read<String>('updated_at'),
          ),
        )
        .toList();
  }

  /// Investment records for a full calendar [year], newest first.
  Future<List<InvestmentRecordItem>> getRecordItemsForYear(int year) async {
    final rows = await db.customSelect(
      '''
      SELECT investment_record_id, investment_id, transaction_id,
             record_type, investment_date, amount, goal_id,
             notes, created_at, updated_at
      FROM investment_records
      WHERE SUBSTR(investment_date, 1, 4) = ?
      ORDER BY investment_date DESC
      ''',
      variables: [Variable(year.toString())],
    ).get();
    return rows
        .map((r) => InvestmentRecordItem(
              investmentRecordId: r.read<String>('investment_record_id'),
              investmentId: r.read<String>('investment_id'),
              transactionId: r.readNullable<String>('transaction_id'),
              recordType: r.read<String>('record_type'),
              investmentDate: r.read<String>('investment_date'),
              amount: r.read<int>('amount'),
              goalId: r.readNullable<String>('goal_id'),
              notes: r.readNullable<String>('notes'),
              createdAt: r.read<String>('created_at'),
              updatedAt: r.read<String>('updated_at'),
            ))
        .toList();
  }

  /// Per-instrument summary for the Investment Summary dashboard table.
  Future<List<InstrumentSummaryItem>> getInstrumentSummary() async {
    final rows = await db.customSelect('''
      SELECT
        i.investment_id,
        i.investment_name,
        i.investment_type,
        COALESCE(SUM(CASE r.record_type WHEN 'CONTRIBUTION' THEN r.amount
                                        WHEN 'OPENING_BALANCE' THEN r.amount
                                        ELSE 0 END), 0) AS contributions,
        COALESCE(SUM(CASE r.record_type WHEN 'WITHDRAWAL'   THEN r.amount ELSE 0 END), 0) AS withdrawals,
        COALESCE(SUM(CASE r.record_type WHEN 'CONTRIBUTION'    THEN  r.amount
                                        WHEN 'OPENING_BALANCE' THEN  r.amount
                                        WHEN 'WITHDRAWAL'      THEN -r.amount END), 0) AS invested_amount,
        COALESCE(SUM(CASE WHEN r.goal_id IS NOT NULL
          THEN (CASE r.record_type WHEN 'CONTRIBUTION'    THEN  r.amount
                                   WHEN 'OPENING_BALANCE' THEN  r.amount
                                   WHEN 'WITHDRAWAL'      THEN -r.amount END)
          ELSE 0 END), 0) AS goal_linked
      FROM investments i
      LEFT JOIN investment_records r ON r.investment_id = i.investment_id
      GROUP BY i.investment_id, i.investment_name, i.investment_type
      ORDER BY i.investment_name
    ''').get();

    return rows
        .map(
          (r) => InstrumentSummaryItem(
            investmentId: r.read<String>('investment_id'),
            investmentName: r.read<String>('investment_name'),
            investmentType: r.read<String>('investment_type'),
            contributions: r.read<int>('contributions'),
            withdrawals: r.read<int>('withdrawals'),
            investedAmount: r.read<int>('invested_amount'),
            goalLinked: r.read<int>('goal_linked'),
          ),
        )
        .toList();
  }
}
