// Needs / wants / investment classification and portion tests.
// Run with: flutter test test/features/spending_allocation_test.dart

import 'dart:io';

import 'package:drift/backends.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finlife/core/database/app_database.dart';
import 'package:finlife/core/models/provider_types.dart';
import 'package:finlife/features/dashboard/dashboard_screen.dart';
import 'package:finlife/features/dashboard/spending_allocation_section.dart';
import 'package:finlife/providers/database_provider.dart';

AppDatabase _openTestDb() => AppDatabase.forTesting(NativeDatabase.memory());

Future<void> _seedPeriods(AppDatabase db) async {
  for (final (code, year) in [('Nov-26', 2026), ('Dec-26', 2026), ('Jan-27', 2027)]) {
    await db.customStatement(
      'INSERT OR IGNORE INTO financial_periods'
      '(period_code, start_date, end_date, financial_year, cutoff_day) '
      "VALUES(?, '2026-10-25', '2026-11-24', ?, 25)",
      [code, year],
    );
  }
}

var _txCounter = 0;

Future<void> _tx(
  AppDatabase db, {
  required String type,
  required int amount,
  String? categoryId,
  String? subcategoryId,
  String periodCode = 'Nov-26',
}) async {
  await _seedPeriods(db);
  final now = DateTime.now().toIso8601String();
  await db.transactionDao.insertTransaction(
    TransactionsTableCompanion.insert(
      transactionId: 'tx-${_txCounter++}',
      transactionDate: '2026-11-01',
      type: type,
      amount: amount,
      periodCode: periodCode,
      categoryId: Value(categoryId),
      subcategoryId: Value(subcategoryId),
      createdAt: now,
      updatedAt: now,
    ),
  );
}

void main() {
  setUp(() => _txCounter = 0);

  // ── TC-SA-001: the seeded suggestion ──────────────────────────────────────

  group('TC-SA-001 — the seeded classification', () {
    test('subcategories of one category land in different buckets', () async {
      final db = _openTestDb();

      // This is the whole reason classification lives on subcategories:
      // Groceries and Dining Out share a category but not a bucket.
      final rows = await db.customSelect(
        'SELECT subcategory_id, spending_bucket FROM subcategories '
        "WHERE subcategory_id IN ('sc_liv_grocery','sc_ent_dining')",
      ).get();
      final buckets = {
        for (final r in rows)
          r.read<String>('subcategory_id'): r.read<String?>('spending_bucket'),
      };
      expect(buckets['sc_liv_grocery'], 'NEEDS');
      expect(buckets['sc_ent_dining'], 'WANTS');

      await db.close();
    });

    test('Other Expense is left unclassified rather than guessed', () async {
      final db = _openTestDb();
      final row = await db.customSelect(
        "SELECT spending_bucket FROM categories WHERE category_id = 'cat_other_expense'",
      ).getSingle();
      expect(row.read<String?>('spending_bucket'), isNull);
      await db.close();
    });

    test('income categories are never bucketed', () async {
      final db = _openTestDb();
      final rows = await db.customSelect(
        "SELECT spending_bucket FROM categories WHERE type = 'INCOME'",
      ).get();
      expect(rows, isNotEmpty);
      for (final r in rows) {
        expect(r.read<String?>('spending_bucket'), isNull);
      }
      await db.close();
    });

    test('the agreed judgement calls are needs, Donation is not', () async {
      final db = _openTestDb();
      final rows = await db.customSelect(
        'SELECT subcategory_id, spending_bucket FROM subcategories',
      ).get();
      final b = {
        for (final r in rows)
          r.read<String>('subcategory_id'): r.read<String?>('spending_bucket'),
      };
      expect(b['sc_tax_zakat'], 'NEEDS');
      expect(b['sc_trn_public'], 'NEEDS');
      expect(b['sc_hlt_gym'], 'NEEDS');
      expect(b['sc_hlt_courses'], 'NEEDS');
      // Sedekah is voluntary and would be a want by the commitment test, but
      // the user chose to keep it beside Zakat.
      expect(b['sc_tax_sedekah'], 'NEEDS');
      await db.close();
    });
  });

  // ── TC-SA-002: the snapshot maths ─────────────────────────────────────────

  group('TC-SA-002 — portion maths', () {
    test('portions are shares of what was allocated, and sum to 100',
        () async {
      final db = _openTestDb();
      await _tx(db, type: 'INCOME', amount: 20000000, categoryId: 'cat_salary');
      await _tx(
        db,
        type: 'EXPENSE',
        amount: 9800000,
        categoryId: 'cat_living',
        subcategoryId: 'sc_liv_grocery',
      );
      await _tx(
        db,
        type: 'EXPENSE',
        amount: 7200000,
        categoryId: 'cat_fam_ent',
        subcategoryId: 'sc_ent_gadgets',
      );
      await _tx(db, type: 'INVESTMENT_CONTRIBUTION', amount: 2000000);

      final s = await db.spendingBucketDao.getSnapshot(periodCode: 'Nov-26');
      expect(s.income, 20000000);
      expect(s.needs, 9800000);
      expect(s.wants, 7200000);
      expect(s.unclassified, 0);
      expect(s.invested, 2000000);

      // Denominator is what went out, not income: 9.8 + 7.2 + 2.0 = 19.0M.
      expect(s.allocated, 19000000);
      expect(s.needsPct, closeTo(51.58, 0.01));
      expect(s.wantsPct, closeTo(37.89, 0.01));
      expect(s.investedPct, closeTo(10.53, 0.01));
      expect(
        s.needsPct + s.wantsPct + s.investedPct + s.unclassifiedPct,
        closeTo(100.0, 0.001),
      );

      // Income is carried for context but never divides anything.
      expect(s.income, 20000000);

      await db.close();
    });

    test('withdrawals reduce the invested figure', () async {
      final db = _openTestDb();
      await _tx(db, type: 'INCOME', amount: 10000000, categoryId: 'cat_salary');
      await _tx(db, type: 'INVESTMENT_CONTRIBUTION', amount: 3000000);
      await _tx(db, type: 'INVESTMENT_WITHDRAWAL', amount: 1000000);

      final s = await db.spendingBucketDao.getSnapshot(periodCode: 'Nov-26');
      expect(s.invested, 2000000);
      // Nothing was spent, so investment is the whole allocation.
      expect(s.allocated, 2000000);
      expect(s.investedPct, 100.0);

      await db.close();
    });

    test('a net withdrawal counts as zero allocation, not a negative slice',
        () async {
      // Otherwise the stacked bar would have to render a negative segment.
      final db = _openTestDb();
      await _tx(db, type: 'INVESTMENT_CONTRIBUTION', amount: 1000000);
      await _tx(db, type: 'INVESTMENT_WITHDRAWAL', amount: 3000000);
      await _tx(
        db,
        type: 'EXPENSE',
        amount: 5000000,
        categoryId: 'cat_living',
        subcategoryId: 'sc_liv_grocery',
      );

      final s = await db.spendingBucketDao.getSnapshot(periodCode: 'Nov-26');
      // The real figure is preserved for the legend...
      expect(s.invested, -2000000);
      // ...but it contributes nothing to the split.
      expect(s.investedShare, 0);
      expect(s.allocated, 5000000);
      expect(s.investedPct, 0);
      expect(s.needsPct, 100.0);

      await db.close();
    });

    test('works with no income at all — income is not the denominator',
        () async {
      // The case the old target-based card could not render: with a cutoff
      // day of 25, income routinely lands in a different period to the spend.
      final db = _openTestDb();
      await _tx(
        db,
        type: 'EXPENSE',
        amount: 400000,
        categoryId: 'cat_living',
        subcategoryId: 'sc_liv_grocery',
      );
      await _tx(
        db,
        type: 'EXPENSE',
        amount: 100000,
        categoryId: 'cat_fam_ent',
        subcategoryId: 'sc_ent_dining',
      );

      final s = await db.spendingBucketDao.getSnapshot(periodCode: 'Nov-26');
      expect(s.income, 0);
      expect(s.hasData, isTrue);
      expect(s.needsPct, 80.0);
      expect(s.wantsPct, 20.0);

      await db.close();
    });

    test('an empty period reports no data rather than dividing by zero',
        () async {
      final db = _openTestDb();
      final s = await db.spendingBucketDao.getSnapshot(periodCode: 'Nov-26');
      expect(s.hasData, isFalse);
      expect(s.allocated, 0);
      expect(s.needsPct, 0);
      expect(s.investedPct, 0);
      await db.close();
    });
  });

  // ── TC-SA-003: resolution order ───────────────────────────────────────────

  group('TC-SA-003 — subcategory wins, category is the fallback', () {
    test('a transaction with no subcategory uses the category bucket',
        () async {
      final db = _openTestDb();
      await _tx(db, type: 'INCOME', amount: 10000000, categoryId: 'cat_salary');
      // Entertainment falls back to WANTS.
      await _tx(db, type: 'EXPENSE', amount: 1000000, categoryId: 'cat_fam_ent');
      // Living Expenses falls back to NEEDS.
      await _tx(db, type: 'EXPENSE', amount: 2000000, categoryId: 'cat_living');

      final s = await db.spendingBucketDao.getSnapshot(periodCode: 'Nov-26');
      expect(s.wants, 1000000);
      expect(s.needs, 2000000);

      await db.close();
    });

    test('the subcategory overrides a conflicting category bucket', () async {
      final db = _openTestDb();
      await _tx(db, type: 'INCOME', amount: 10000000, categoryId: 'cat_salary');
      // Dining Out is WANTS even though its category Food defaults to NEEDS.
      await _tx(
        db,
        type: 'EXPENSE',
        amount: 1500000,
        categoryId: 'cat_fam_ent',
        subcategoryId: 'sc_ent_dining',
      );

      final s = await db.spendingBucketDao.getSnapshot(periodCode: 'Nov-26');
      expect(s.wants, 1500000);
      expect(s.needs, 0);

      await db.close();
    });

    test('an unclassified category is reported separately, not absorbed',
        () async {
      final db = _openTestDb();
      await _tx(db, type: 'INCOME', amount: 10000000, categoryId: 'cat_salary');
      await _tx(db, type: 'EXPENSE', amount: 800000, categoryId: 'cat_other_expense');

      final s = await db.spendingBucketDao.getSnapshot(periodCode: 'Nov-26');
      expect(s.needs, 0);
      expect(s.wants, 0);
      expect(s.unclassified, 800000);
      // It is the only thing allocated in the period, so it is the whole bar.
      expect(s.unclassifiedPct, 100.0);

      await db.close();
    });
  });

  // ── TC-SA-004: overriding a suggestion ────────────────────────────────────

  group('TC-SA-004 — the user can override a suggestion', () {
    test('moving a subcategory leaves its siblings alone', () async {
      final db = _openTestDb();
      await _tx(db, type: 'INCOME', amount: 10000000, categoryId: 'cat_salary');
      await _tx(
        db,
        type: 'EXPENSE',
        amount: 1000000,
        categoryId: 'cat_fam_ent',
        subcategoryId: 'sc_ent_dining',
      );
      await _tx(
        db,
        type: 'EXPENSE',
        amount: 3000000,
        categoryId: 'cat_living',
        subcategoryId: 'sc_liv_grocery',
      );

      // Dining Out starts as a want.
      var s = await db.spendingBucketDao.getSnapshot(periodCode: 'Nov-26');
      expect(s.wants, 1000000);
      expect(s.needs, 3000000);

      await db.spendingBucketDao.setBucket(
        categoryId: 'cat_fam_ent',
        subcategoryId: 'sc_ent_dining',
        bucket: 'NEEDS',
      );

      // It moved; Groceries is untouched and the category default is untouched.
      s = await db.spendingBucketDao.getSnapshot(periodCode: 'Nov-26');
      expect(s.wants, 0);
      expect(s.needs, 4000000);

      final sibling = await db.customSelect(
        "SELECT spending_bucket FROM subcategories WHERE subcategory_id = 'sc_liv_grocery'",
      ).getSingle();
      expect(sibling.read<String?>('spending_bucket'), 'NEEDS');

      await db.close();
    });

    test('classifying an unclassified category writes the category itself',
        () async {
      final db = _openTestDb();
      await _tx(db, type: 'INCOME', amount: 10000000, categoryId: 'cat_salary');
      await _tx(db, type: 'EXPENSE', amount: 800000, categoryId: 'cat_other_expense');

      await db.spendingBucketDao.setBucket(
        categoryId: 'cat_other_expense',
        subcategoryId: null,
        bucket: 'WANTS',
      );

      final s = await db.spendingBucketDao.getSnapshot(periodCode: 'Nov-26');
      expect(s.unclassified, 0);
      expect(s.wants, 800000);

      await db.close();
    });

    test('an override survives the beforeOpen re-seed', () async {
      // The repair pass re-seeds on every open, so this is the test that the
      // "only fill nulls" rule actually holds.
      final dir = await Directory.systemTemp.createTemp('finlife_sr');
      final file = File('${dir.path}/finlife.sqlite');

      final first = AppDatabase.forTesting(NativeDatabase(file));
      await first.spendingBucketDao.setBucket(
        categoryId: 'cat_fam_ent',
        subcategoryId: 'sc_ent_dining',
        bucket: 'NEEDS',
      );
      await first.close();

      final second = AppDatabase.forTesting(NativeDatabase(file));
      final row = await second.customSelect(
        "SELECT spending_bucket FROM subcategories WHERE subcategory_id = 'sc_ent_dining'",
      ).getSingle();
      // Would be back to 'WANTS' if the seed overwrote rather than filled.
      expect(row.read<String?>('spending_bucket'), 'NEEDS');
      await second.close();
    });
  });

  // ── TC-SA-005: breakdown for the drill-down sheet ─────────────────────────

  group('TC-SA-005 — the drill-down breakdown', () {
    test('one row per category/subcategory pair, largest first', () async {
      final db = _openTestDb();
      await _tx(
        db,
        type: 'EXPENSE',
        amount: 3000000,
        categoryId: 'cat_living',
        subcategoryId: 'sc_liv_grocery',
      );
      await _tx(
        db,
        type: 'EXPENSE',
        amount: 1000000,
        categoryId: 'cat_fam_ent',
        subcategoryId: 'sc_ent_dining',
      );
      await _tx(db, type: 'EXPENSE', amount: 500000, categoryId: 'cat_other_expense');
      // Income must not appear in a spending breakdown.
      await _tx(db, type: 'INCOME', amount: 9000000, categoryId: 'cat_salary');

      final rows = await db.spendingBucketDao.getBreakdown(periodCode: 'Nov-26');
      expect(rows, hasLength(3));
      expect(rows[0].label, 'Living Expenses › Groceries & Home Meal');
      expect(rows[0].bucket, 'NEEDS');
      expect(rows[0].total, 3000000);
      expect(rows[1].label, 'Entertainment › Dining Out');
      expect(rows[1].bucket, 'WANTS');
      expect(rows[2].label, 'Other Expense');
      expect(rows[2].bucket, isNull);

      await db.close();
    });
  });

  // ── TC-SA-006: yearly aggregation ─────────────────────────────────────────

  group('TC-SA-006 — yearly mode sums the right periods', () {
    test('the year filter derives the year from the period code', () async {
      final db = _openTestDb();
      await _tx(
        db,
        type: 'EXPENSE',
        amount: 1000000,
        categoryId: 'cat_living',
        subcategoryId: 'sc_liv_grocery',
        periodCode: 'Nov-26',
      );
      await _tx(
        db,
        type: 'EXPENSE',
        amount: 2000000,
        categoryId: 'cat_living',
        subcategoryId: 'sc_liv_grocery',
        periodCode: 'Dec-26',
      );
      await _tx(
        db,
        type: 'EXPENSE',
        amount: 4000000,
        categoryId: 'cat_living',
        subcategoryId: 'sc_liv_grocery',
        periodCode: 'Jan-27',
      );

      expect(
        (await db.spendingBucketDao.getSnapshot(year: 2026)).needs,
        3000000,
      );
      expect(
        (await db.spendingBucketDao.getSnapshot(year: 2027)).needs,
        4000000,
      );

      await db.close();
    });
  });

  // ── TC-SA-007: the v6 -> v7 migration ─────────────────────────────────────

  group('TC-SA-007 — v6 -> v7 migration', () {
    test('a v6 database gains the columns and the suggested buckets',
        () async {
      final dir = await Directory.systemTemp.createTemp('finlife_v7');
      final file = File('${dir.path}/finlife.sqlite');

      final seed = AppDatabase.forTesting(NativeDatabase(file));
      await seed.customSelect('SELECT 1').get();
      await seed.close();

      // Rewind: rebuild both tables without spending_bucket, as v6 had them.
      //
      // The keys and UNIQUE constraints are declared explicitly rather than
      // relying on CREATE TABLE ... AS SELECT, which copies rows but not
      // constraints. Without them INSERT OR IGNORE has nothing to ignore
      // against, and re-seeding would silently duplicate every row — a
      // failure mode of the test, not of the migration.
      final raw = NativeDatabase(file);
      await raw.ensureOpen(_V7NoopUser());
      await raw.runCustom('''
        CREATE TABLE cat_v6 (
          category_id TEXT NOT NULL PRIMARY KEY,
          name TEXT NOT NULL,
          type TEXT NOT NULL,
          is_active INTEGER NOT NULL DEFAULT 1,
          UNIQUE(name, type)
        )
      ''', const []);
      await raw.runCustom(
        'INSERT INTO cat_v6 SELECT category_id, name, type, is_active FROM categories',
        const [],
      );
      await raw.runCustom('''
        CREATE TABLE sub_v6 (
          subcategory_id TEXT NOT NULL PRIMARY KEY,
          category_id TEXT NOT NULL,
          name TEXT NOT NULL,
          is_active INTEGER NOT NULL DEFAULT 1,
          UNIQUE(category_id, name)
        )
      ''', const []);
      await raw.runCustom(
        'INSERT INTO sub_v6 SELECT subcategory_id, category_id, name, is_active '
        'FROM subcategories',
        const [],
      );
      await raw.runCustom('DROP TABLE subcategories', const []);
      await raw.runCustom('DROP TABLE categories', const []);
      await raw.runCustom('ALTER TABLE cat_v6 RENAME TO categories', const []);
      await raw.runCustom('ALTER TABLE sub_v6 RENAME TO subcategories', const []);
      await raw.runCustom('PRAGMA user_version = 6', const []);
      await raw.close();

      final db = AppDatabase.forTesting(NativeDatabase(file));

      final version = await db.customSelect('PRAGMA user_version').getSingle();
      expect(version.data.values.first, db.schemaVersion);

      // The columns are there and the suggestions landed.
      final row = await db.customSelect(
        'SELECT spending_bucket FROM subcategories '
        "WHERE subcategory_id = 'sc_ent_dining'",
      ).getSingle();
      expect(row.read<String?>('spending_bucket'), 'WANTS');

      // And the snapshot query runs against the upgraded schema.
      final s = await db.spendingBucketDao.getSnapshot(year: 2026);
      expect(s.needs, 0);

      await db.close();
    });

  });

  group('TC-SA-008 — the dashboard band renders', _renderTests);
  group('TC-SA-009 — per-transaction override', _overrideTests);
}

class _V7NoopUser extends QueryExecutorUser {
  @override
  int get schemaVersion => 7;

  @override
  Future<void> beforeOpen(_, __) async {}
}

// ── TC-SA-008: the dashboard band renders ───────────────────────────────────
//
// The band was inserted into both dashboard layouts, and the wide one is a
// non-scrolling Column of Expanded rows — the place where a new fixed-height
// child can cause an overflow. These check it does not.

Widget _app(Widget child, AppDatabase db) => ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: MaterialApp(home: Scaffold(body: child)),
    );

void _renderTests() {
  testWidgets('band renders the three portions and no targets', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final db = _openTestDb();
    await _tx(db, type: 'INCOME', amount: 20000000, categoryId: 'cat_salary');
    await _tx(
      db,
      type: 'EXPENSE',
      amount: 9800000,
      categoryId: 'cat_living',
      subcategoryId: 'sc_liv_grocery',
    );
    await _tx(
      db,
      type: 'EXPENSE',
      amount: 7200000,
      categoryId: 'cat_fam_ent',
      subcategoryId: 'sc_ent_gadgets',
    );
    await _tx(db, type: 'INVESTMENT_CONTRIBUTION', amount: 2000000);

    await tester.pumpWidget(
      _app(
        const SpendingAllocationSection(
          periodCode: 'Nov-26',
          isYearly: false,
          selectedYear: 2026,
        ),
        db,
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Needs · Wants · Invest'), findsOneWidget);
    expect(find.text('Needs'), findsOneWidget);
    expect(find.text('Wants'), findsOneWidget);
    expect(find.text('Invest'), findsOneWidget);

    // Portions of the 19.0M allocated, not of income.
    expect(find.text('52%'), findsOneWidget);
    expect(find.text('38%'), findsOneWidget);
    expect(find.text('11%'), findsOneWidget);

    // Income is context in the subtitle, never a denominator.
    expect(find.textContaining('of Rp 20.000.000 income'), findsOneWidget);

    // No target or judgement language anywhere.
    expect(find.textContaining('target'), findsNothing);
    expect(find.textContaining('pts over'), findsNothing);
    expect(find.textContaining('pts short'), findsNothing);
    expect(find.textContaining('50/30/20'), findsNothing);

    await db.close();
  });

  testWidgets('band stacks on a narrow phone width without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final db = _openTestDb();
    await _tx(db, type: 'INCOME', amount: 20000000, categoryId: 'cat_salary');
    await _tx(
      db,
      type: 'EXPENSE',
      amount: 9800000,
      categoryId: 'cat_living',
      subcategoryId: 'sc_liv_grocery',
    );
    await _tx(
      db,
      type: 'EXPENSE',
      amount: 7200000,
      categoryId: 'cat_fam_ent',
      subcategoryId: 'sc_ent_gadgets',
    );

    await tester.pumpWidget(
      _app(
        const SpendingAllocationSection(
          periodCode: 'Nov-26',
          isYearly: false,
          selectedYear: 2026,
        ),
        db,
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Needs'), findsOneWidget);
    expect(find.text('Wants'), findsOneWidget);
    expect(find.text('Invest'), findsOneWidget);

    await db.close();
  });

  testWidgets('still shows the split when the period recorded no income',
      (tester) async {
    // The case that broke the old target-based card: it could only say "no
    // income recorded in this period" and show nothing at all.
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final db = _openTestDb();
    await _tx(
      db,
      type: 'EXPENSE',
      amount: 400000,
      categoryId: 'cat_living',
      subcategoryId: 'sc_liv_grocery',
    );
    await _tx(
      db,
      type: 'EXPENSE',
      amount: 100000,
      categoryId: 'cat_fam_ent',
      subcategoryId: 'sc_ent_dining',
    );

    await tester.pumpWidget(
      _app(
        const SpendingAllocationSection(
          periodCode: 'Nov-26',
          isYearly: false,
          selectedYear: 2026,
        ),
        db,
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('80%'), findsOneWidget);
    expect(find.text('20%'), findsOneWidget);
    // No income to reference, so the subtitle is just the total.
    expect(find.textContaining('income'), findsNothing);

    await db.close();
  });

  testWidgets('an empty period says so instead of rendering an empty bar',
      (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final db = _openTestDb();
    await tester.pumpWidget(
      _app(
        const SpendingAllocationSection(
          periodCode: 'Nov-26',
          isYearly: false,
          selectedYear: 2026,
        ),
        db,
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.textContaining('Nothing recorded'), findsOneWidget);

    await db.close();
  });

  testWidgets('unclassified spending gets its own slice', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final db = _openTestDb();
    await _tx(db, type: 'INCOME', amount: 10000000, categoryId: 'cat_salary');
    await _tx(
      db,
      type: 'EXPENSE',
      amount: 600000,
      categoryId: 'cat_living',
      subcategoryId: 'sc_liv_grocery',
    );
    await _tx(db, type: 'EXPENSE', amount: 400000, categoryId: 'cat_other_expense');

    await tester.pumpWidget(
      _app(
        const SpendingAllocationSection(
          periodCode: 'Nov-26',
          isYearly: false,
          selectedYear: 2026,
        ),
        db,
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Unclassified'), findsOneWidget);
    expect(find.text('40%'), findsOneWidget);

    await db.close();
  });

  testWidgets('tapping a bucket opens the drill-down sheet', (tester) async {
    tester.view.physicalSize = const Size(1400, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final db = _openTestDb();
    await _tx(db, type: 'INCOME', amount: 10000000, categoryId: 'cat_salary');
    await _tx(
      db,
      type: 'EXPENSE',
      amount: 1000000,
      categoryId: 'cat_fam_ent',
      subcategoryId: 'sc_ent_dining',
    );

    await tester.pumpWidget(
      _app(
        const SpendingAllocationSection(
          periodCode: 'Nov-26',
          isYearly: false,
          selectedYear: 2026,
        ),
        db,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Wants'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Needs or wants?'), findsOneWidget);
    expect(find.text('Entertainment › Dining Out'), findsOneWidget);

    await db.close();
  });

  testWidgets('the whole wide dashboard still lays out with the band added',
      (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final db = _openTestDb();
    await db.financialPeriodDao.getCurrentPeriodCode();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: DashboardScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Needs · Wants · Invest'), findsOneWidget);

    await db.close();
  });
}

// ── TC-SA-009: per-transaction override (v9) ────────────────────────────────

void _overrideTests() {
  test('an override beats both the subcategory and the category', () async {
    final db = _openTestDb();
    // Dining Out defaults to WANTS under Entertainment.
    await _tx(
      db,
      type: 'EXPENSE',
      amount: 1000000,
      categoryId: 'cat_fam_ent',
      subcategoryId: 'sc_ent_dining',
    );
    var s = await db.spendingBucketDao.getSnapshot(periodCode: 'Nov-26');
    expect(s.wants, 1000000);

    await db.customStatement(
      "UPDATE transactions SET spending_bucket = 'NEEDS' "
      "WHERE transaction_id = 'tx-0'",
    );

    s = await db.spendingBucketDao.getSnapshot(periodCode: 'Nov-26');
    expect(s.wants, 0);
    expect(s.needs, 1000000);
    await db.close();
  });

  test('classifies an Other Expense row without touching its siblings',
      () async {
    // The case the feature exists for: one umroh payment classified, every
    // other Other Expense left alone.
    final db = _openTestDb();
    await _tx(db, type: 'EXPENSE', amount: 40000000, categoryId: 'cat_other_expense');
    await _tx(db, type: 'EXPENSE', amount: 50000, categoryId: 'cat_other_expense');

    await db.customStatement(
      "UPDATE transactions SET spending_bucket = 'WANTS' "
      "WHERE transaction_id = 'tx-0'",
    );

    final s = await db.spendingBucketDao.getSnapshot(periodCode: 'Nov-26');
    expect(s.wants, 40000000);
    // The sibling keeps no bucket at all.
    expect(s.unclassified, 50000);
    expect(s.needs, 0);
    await db.close();
  });

  test('the breakdown splits an overridden group from an inherited one',
      () async {
    final db = _openTestDb();
    await _tx(db, type: 'EXPENSE', amount: 40000000, categoryId: 'cat_other_expense');
    await _tx(db, type: 'EXPENSE', amount: 50000, categoryId: 'cat_other_expense');
    await db.customStatement(
      "UPDATE transactions SET spending_bucket = 'WANTS' "
      "WHERE transaction_id = 'tx-0'",
    );

    final rows = await db.spendingBucketDao.getBreakdown(periodCode: 'Nov-26');
    // Same category, two rows, because the groups must stay homogeneous.
    expect(rows, hasLength(2));

    final overridden = rows.firstWhere((r) => r.isOverride);
    expect(overridden.total, 40000000);
    expect(overridden.bucket, 'WANTS');

    final inherited = rows.firstWhere((r) => !r.isOverride);
    expect(inherited.total, 50000);
    expect(inherited.bucket, isNull);
    await db.close();
  });

  test('inheritedBucket reports what the form needs to decide', () async {
    final db = _openTestDb();
    final dao = db.spendingBucketDao;

    // A classified subcategory: the form stays silent.
    expect(
      await dao.inheritedBucket(
        categoryId: 'cat_fam_ent',
        subcategoryId: 'sc_ent_dining',
      ),
      'WANTS',
    );
    // No subcategory, but the category classifies: still silent.
    expect(
      await dao.inheritedBucket(
        categoryId: 'cat_living',
        subcategoryId: null,
      ),
      'NEEDS',
    );
    // Other Expense classifies nothing — this is when the form asks.
    expect(
      await dao.inheritedBucket(
        categoryId: 'cat_other_expense',
        subcategoryId: null,
      ),
      isNull,
    );
    // No category chosen yet.
    expect(
      await dao.inheritedBucket(categoryId: null, subcategoryId: null),
      isNull,
    );
    await db.close();
  });

  test('clearing an override falls back to the category chain', () async {
    final db = _openTestDb();
    await _tx(
      db,
      type: 'EXPENSE',
      amount: 1000000,
      categoryId: 'cat_fam_ent',
      subcategoryId: 'sc_ent_dining',
    );
    await db.customStatement(
      "UPDATE transactions SET spending_bucket = 'NEEDS' WHERE transaction_id = 'tx-0'",
    );
    expect(
      (await db.spendingBucketDao.getSnapshot(periodCode: 'Nov-26')).needs,
      1000000,
    );

    await db.customStatement(
      "UPDATE transactions SET spending_bucket = NULL WHERE transaction_id = 'tx-0'",
    );
    final s = await db.spendingBucketDao.getSnapshot(periodCode: 'Nov-26');
    expect(s.needs, 0);
    expect(s.wants, 1000000);
    await db.close();
  });

  test('v8 database gains the column on upgrade', () async {
    final dir = await Directory.systemTemp.createTemp('finlife_v9');
    final file = File('${dir.path}/finlife.sqlite');

    final seed = AppDatabase.forTesting(NativeDatabase(file));
    await seed.customSelect('SELECT 1').get();
    await seed.close();

    // A v8 database has every other column but not this one. Rebuilding
    // transactions would drop its indexes, so the column is simply removed.
    final raw = NativeDatabase(file);
    await raw.ensureOpen(_V7NoopUser());
    await raw.runCustom(
      'ALTER TABLE transactions DROP COLUMN spending_bucket',
      const [],
    );
    await raw.runCustom('PRAGMA user_version = 8', const []);
    await raw.close();

    final db = AppDatabase.forTesting(NativeDatabase(file));
    final cols = await db.customSelect('PRAGMA table_info(transactions)').get();
    expect(
      cols.any((r) => r.read<String>('name') == 'spending_bucket'),
      isTrue,
    );
    // And the resolution query runs against it.
    expect(
      (await db.spendingBucketDao.getSnapshot(year: 2026)).allocated,
      0,
    );
    await db.close();
  });
}
