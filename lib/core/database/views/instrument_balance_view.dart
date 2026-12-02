/// Data class for the v_instrument_balance SQL view.
/// Queried via [InvestmentDao.getInstrumentBalances].
class InstrumentBalance {
  final String investmentId;

  /// Total contributions minus total withdrawals for this instrument.
  /// Never negative after invariant triggers pass.
  final int investedAmount;

  const InstrumentBalance({
    required this.investmentId,
    required this.investedAmount,
  });
}

/// Dropped before every create — see _createViews in app_database.dart.
const kInstrumentBalanceViewDropSql = 'DROP VIEW IF EXISTS v_instrument_balance';

const kInstrumentBalanceViewSql = '''
CREATE VIEW IF NOT EXISTS v_instrument_balance AS
  SELECT i.investment_id,
    COALESCE(
      SUM(CASE r.record_type
        WHEN 'CONTRIBUTION'    THEN  r.amount
        WHEN 'OPENING_BALANCE' THEN  r.amount
        WHEN 'WITHDRAWAL'      THEN -r.amount
      END), 0
    ) AS invested_amount
  FROM investments i
  LEFT JOIN investment_records r ON r.investment_id = i.investment_id
  GROUP BY i.investment_id
''';
