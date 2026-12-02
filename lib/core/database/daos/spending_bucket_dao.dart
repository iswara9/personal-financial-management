import 'package:drift/drift.dart';

import '../app_database.dart';
import '../../models/provider_types.dart';

/// Resolves a transaction's needs / wants bucket.
///
/// Most specific wins: an override on the row itself, then the subcategory's
/// choice, then the category's. Expressed once here so the snapshot and the
/// breakdown can never disagree.
const _resolvedBucket =
    'COALESCE(t.spending_bucket, s.spending_bucket, c.spending_bucket)';

class SpendingBucketDao extends DatabaseAccessor<AppDatabase> {
  SpendingBucketDao(super.db);

  Future<void>? _schemaReady;

  /// Guarantees the spending_bucket columns exist before the first query of a
  /// session. Same reasoning as [BucketListDao]: on web an upgrade can be cut
  /// short, leaving user_version current while the column is missing, and
  /// `createTable` never adds a missing column.
  ///
  /// Deliberately does NOT re-seed. Seeding belongs to the migration and the
  /// beforeOpen pass; doing it here too would mean a query could silently
  /// rewrite classifications.
  Future<void> _ensureSchema() => _schemaReady ??= _buildSchema();

  Future<void> _buildSchema() async {
    for (final table in ['categories', 'subcategories', 'transactions']) {
      final rows = await db.customSelect('PRAGMA table_info($table)').get();
      final columns = rows.map((r) => r.read<String>('name')).toList();
      // Empty means the table itself is missing, not the column — ALTERing it
      // would throw, and the database-level repair pass creates it instead,
      // already carrying the column.
      if (columns.isEmpty) continue;
      if (!columns.contains('spending_bucket')) {
        await db.customStatement(
          'ALTER TABLE $table ADD COLUMN spending_bucket TEXT',
        );
      }
    }
  }

  /// `period_code = ?` for a month, or the year derived from the code.
  /// Period codes are 'MMM-YY', so the year needs reconstructing from
  /// characters 5-6 — the same expression the dashboard's other yearly
  /// queries use.
  static String _periodFilter({String? periodCode, int? year}) {
    if (periodCode != null) return 't.period_code = ?';
    if (year != null) {
      return "CAST(('20' || SUBSTR(t.period_code, 5, 2)) AS INTEGER) = ?";
    }
    return '1 = 1';
  }

  static List<Variable> _periodVars({String? periodCode, int? year}) {
    if (periodCode != null) return [Variable(periodCode)];
    if (year != null) return [Variable(year)];
    return const [];
  }

  /// The needs / wants / investment split for one period, plus whatever could
  /// not be classified.
  ///
  /// Exactly one of [periodCode] / [year] should be given.
  Future<SpendingAllocation> getSnapshot({
    String? periodCode,
    int? year,
  }) async {
    await _ensureSchema();
    final row = await db.customSelect(
      '''
      SELECT
        COALESCE(SUM(CASE WHEN t.type = 'INCOME' THEN t.amount END), 0)
          AS income,
        COALESCE(SUM(CASE WHEN t.type = 'EXPENSE'
                           AND $_resolvedBucket = 'NEEDS'
                          THEN t.amount END), 0) AS needs,
        COALESCE(SUM(CASE WHEN t.type = 'EXPENSE'
                           AND $_resolvedBucket = 'WANTS'
                          THEN t.amount END), 0) AS wants,
        COALESCE(SUM(CASE WHEN t.type = 'EXPENSE'
                           AND $_resolvedBucket IS NULL
                          THEN t.amount END), 0) AS unclassified,
        COALESCE(SUM(CASE t.type
                       WHEN 'INVESTMENT_CONTRIBUTION' THEN  t.amount
                       WHEN 'INVESTMENT_WITHDRAWAL'   THEN -t.amount
                     END), 0) AS invested
      FROM transactions t
      LEFT JOIN categories c ON c.category_id = t.category_id
      LEFT JOIN subcategories s ON s.subcategory_id = t.subcategory_id
      WHERE ${_periodFilter(periodCode: periodCode, year: year)}
      ''',
      variables: _periodVars(periodCode: periodCode, year: year),
    ).getSingle();

    return SpendingAllocation(
      income: row.read<int>('income'),
      needs: row.read<int>('needs'),
      wants: row.read<int>('wants'),
      unclassified: row.read<int>('unclassified'),
      invested: row.read<int>('invested'),
    );
  }

  /// Every category/subcategory pair that saw spending in the period, with the
  /// bucket it resolved to. Drives the drill-down sheet, where the user can
  /// move anything they disagree with.
  Future<List<BucketCategorySpend>> getBreakdown({
    String? periodCode,
    int? year,
  }) async {
    await _ensureSchema();
    final rows = await db.customSelect(
      '''
      SELECT
        t.category_id AS category_id,
        t.subcategory_id AS subcategory_id,
        c.name AS category_name,
        s.name AS subcategory_name,
        $_resolvedBucket AS bucket,
        CASE WHEN t.spending_bucket IS NULL THEN 0 ELSE 1 END AS is_override,
        SUM(t.amount) AS total
      FROM transactions t
      LEFT JOIN categories c ON c.category_id = t.category_id
      LEFT JOIN subcategories s ON s.subcategory_id = t.subcategory_id
      WHERE t.type = 'EXPENSE'
        AND ${_periodFilter(periodCode: periodCode, year: year)}
      -- Grouped by the override as well as the category, so each group is
      -- homogeneous: without it, overridden and inherited rows under the same
      -- subcategory would collapse together and report one arbitrary bucket.
      GROUP BY t.category_id, t.subcategory_id, t.spending_bucket
      ORDER BY total DESC
      ''',
      variables: _periodVars(periodCode: periodCode, year: year),
    ).get();

    return rows
        .map(
          (r) => BucketCategorySpend(
            categoryId: r.read<String?>('category_id'),
            subcategoryId: r.read<String?>('subcategory_id'),
            categoryName: r.read<String?>('category_name') ?? 'Uncategorised',
            subcategoryName: r.read<String?>('subcategory_name'),
            bucket: r.read<String?>('bucket'),
            isOverride: r.read<int>('is_override') == 1,
            total: r.read<int>('total'),
          ),
        )
        .toList();
  }

  /// The bucket a transaction would inherit from its category chain, or null
  /// when nothing classifies it.
  ///
  /// Drives whether the transaction form shows its override control at all:
  /// a null here means the app genuinely cannot guess, which is the only case
  /// worth asking the user about.
  Future<String?> inheritedBucket({
    required String? categoryId,
    required String? subcategoryId,
  }) async {
    await _ensureSchema();
    if (categoryId == null) return null;
    final row = await db.customSelect(
      '''
      SELECT COALESCE(
        (SELECT spending_bucket FROM subcategories WHERE subcategory_id = ?),
        (SELECT spending_bucket FROM categories WHERE category_id = ?)
      ) AS bucket
      ''',
      variables: [Variable(subcategoryId), Variable(categoryId)],
    ).getSingle();
    return row.read<String?>('bucket');
  }

  /// Moves one line to another bucket.
  ///
  /// Writes to the subcategory when there is one, so the sibling subcategories
  /// of the same category are left alone — moving Dining Out to needs must not
  /// drag Groceries along with it. Only a line with no subcategory writes to
  /// the category, which is also what changes the fallback.
  Future<void> setBucket({
    required String? categoryId,
    required String? subcategoryId,
    required String? bucket,
  }) async {
    await _ensureSchema();
    if (subcategoryId != null) {
      await db.customStatement(
        'UPDATE subcategories SET spending_bucket = ? WHERE subcategory_id = ?',
        [bucket, subcategoryId],
      );
    } else if (categoryId != null) {
      await db.customStatement(
        'UPDATE categories SET spending_bucket = ? WHERE category_id = ?',
        [bucket, categoryId],
      );
    }
  }
}
