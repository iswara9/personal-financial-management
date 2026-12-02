// The v8 category redesign: the new taxonomy, its buckets, retirement of the
// old one, and the reset action.
// Run with: flutter test test/features/taxonomy_v8_test.dart

import 'dart:io';

import 'package:drift/backends.dart';
import 'package:drift/drift.dart' show Value, Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finlife/core/database/app_database.dart';

AppDatabase _openTestDb() => AppDatabase.forTesting(NativeDatabase.memory());

/// name -> bucket for every active subcategory.
Future<Map<String, String?>> _activeSubs(AppDatabase db) async {
  final rows = await db.customSelect(
    'SELECT name, spending_bucket FROM subcategories WHERE is_active = 1',
  ).get();
  return {
    for (final r in rows)
      r.read<String>('name'): r.read<String?>('spending_bucket'),
  };
}

Future<Map<String, String?>> _activeCats(AppDatabase db, String type) async {
  final rows = await db.customSelect(
    'SELECT name, spending_bucket FROM categories '
    'WHERE is_active = 1 AND type = ?',
    variables: [Variable(type)],
  ).get();
  return {
    for (final r in rows)
      r.read<String>('name'): r.read<String?>('spending_bucket'),
  };
}

void main() {
  // ── TC-TX-001: the taxonomy itself ────────────────────────────────────────

  group('TC-TX-001 — the new taxonomy', () {
    test('ten expense categories, with the agreed buckets', () async {
      final db = _openTestDb();
      final cats = await _activeCats(db, 'EXPENSE');

      expect(cats.keys, hasLength(10));
      expect(cats['Transportation'], 'NEEDS');
      expect(cats['Tax & Charity'], 'NEEDS');
      expect(cats['Home & Utilities'], 'NEEDS');
      expect(cats['Living Expenses'], 'NEEDS');
      expect(cats['Health & Development'], 'NEEDS');
      expect(cats['Family Support'], 'NEEDS');
      expect(cats['Kids & Education'], 'NEEDS');
      expect(cats['Entertainment'], 'WANTS');
      expect(cats['Gifts'], 'WANTS');
      // The catch-all stays unbucketed so it shows as Unclassified.
      expect(cats.containsKey('Other Expense'), isTrue);
      expect(cats['Other Expense'], isNull);

      await db.close();
    });

    test('income is unchanged and never bucketed', () async {
      final db = _openTestDb();
      final cats = await _activeCats(db, 'INCOME');
      expect(
        cats.keys.toSet(),
        {'Salary', 'Freelance', 'Business', 'Other Income'},
      );
      for (final bucket in cats.values) {
        expect(bucket, isNull);
      }
      await db.close();
    });

    test('41 expense subcategories, each with a bucket', () async {
      final db = _openTestDb();
      final rows = await db.customSelect('''
        SELECT s.name, s.spending_bucket
        FROM subcategories s
        JOIN categories c ON c.category_id = s.category_id
        WHERE s.is_active = 1 AND c.type = 'EXPENSE'
      ''').get();

      expect(rows, hasLength(41));
      for (final r in rows) {
        expect(
          r.read<String?>('spending_bucket'),
          anyOf('NEEDS', 'WANTS'),
          reason: '${r.read<String>('name')} has no bucket',
        );
      }
      await db.close();
    });

    test('the names agreed in the design are present', () async {
      final db = _openTestDb();
      final subs = await _activeSubs(db);

      // The three lines the monthly household hand-over splits into.
      expect(subs['Groceries & Home Meal'], 'NEEDS');
      expect(subs['Household Allowance'], 'NEEDS');
      expect(subs['Domestic Assistant'], 'NEEDS');

      // Named by the user rather than by me.
      expect(subs.containsKey('Domestic Assistant'), isTrue);
      expect(subs.containsKey('ART / Domestic Help'), isFalse);

      // Renamed so the housing-complex dues are unambiguous.
      expect(subs['Neighborhood & Security Fees'], 'NEEDS');

      // Gym membership is a standing commitment, the gear is not.
      expect(subs['Gym & Fitness'], 'NEEDS');
      expect(subs['Sports & Fitness Equipment'], 'WANTS');

      // Obligatory vs voluntary giving are split but both kept as needs.
      expect(subs['Zakat'], 'NEEDS');
      expect(subs['Sedekah'], 'NEEDS');

      await db.close();
    });

    test('every want sits under Entertainment or Gifts', () async {
      // The user's organising rule for the new structure.
      final db = _openTestDb();
      final rows = await db.customSelect('''
        SELECT DISTINCT c.name AS category
        FROM subcategories s
        JOIN categories c ON c.category_id = s.category_id
        WHERE s.is_active = 1 AND s.spending_bucket = 'WANTS'
      ''').get();

      expect(
        rows.map((r) => r.read<String>('category')).toSet(),
        {'Entertainment', 'Gifts'},
      );
      await db.close();
    });

    test('no dropped concepts: nothing references a retired category',
        () async {
      final db = _openTestDb();
      final orphans = await db.customSelect('''
        SELECT s.name FROM subcategories s
        LEFT JOIN categories c ON c.category_id = s.category_id
        WHERE c.category_id IS NULL
      ''').get();
      expect(orphans, isEmpty);
      await db.close();
    });
  });

  // ── TC-TX-002: upgrading an existing database ─────────────────────────────

  group('TC-TX-002 — v7 -> v8 upgrade', () {
    test('old categories are retired, not deleted, and history survives',
        () async {
      final dir = await Directory.systemTemp.createTemp('finlife_v8');
      final file = File('${dir.path}/finlife.sqlite');

      // Build a v7-era database by hand: the old taxonomy plus a transaction
      // pointing at one of the categories about to be replaced.
      final seed = AppDatabase.forTesting(NativeDatabase(file));
      await seed.customSelect('SELECT 1').get();
      await seed.customStatement(
        "INSERT OR IGNORE INTO categories(category_id, name, type, is_active) "
        "VALUES('cat_food','Food & Beverages','EXPENSE',1)",
      );
      await seed.customStatement(
        "INSERT OR IGNORE INTO subcategories"
        "(subcategory_id, category_id, name, is_active) "
        "VALUES('sub_food_grocery','cat_food','Groceries',1)",
      );
      await seed.customStatement(
        'INSERT INTO financial_periods'
        '(period_code, start_date, end_date, financial_year, cutoff_day) '
        "VALUES('Nov-26','2026-10-25','2026-11-24',2026,25)",
      );
      await seed.customStatement(
        "INSERT INTO transactions(transaction_id, transaction_date, type, "
        "category_id, subcategory_id, amount, period_code, created_at, updated_at) "
        "VALUES('t1','2026-11-01','EXPENSE','cat_food','sub_food_grocery',"
        "500000,'Nov-26','n','n')",
      );
      await seed.customStatement('PRAGMA user_version = 7');
      await seed.close();

      final db = AppDatabase.forTesting(NativeDatabase(file));

      final version = await db.customSelect('PRAGMA user_version').getSingle();
      expect(version.data.values.first, db.schemaVersion);

      // Retired, so it no longer appears in pickers...
      final food = await db.customSelect(
        "SELECT is_active FROM categories WHERE category_id = 'cat_food'",
      ).getSingle();
      expect(food.read<int>('is_active'), 0);

      // ...but not deleted, so the transaction still resolves.
      final tx = await db.transactionDao.getById('t1');
      expect(tx, isNotNull);
      expect(tx!.amount, 500000);
      expect(tx.categoryId, 'cat_food');

      // And the new taxonomy is in place alongside it.
      final cats = await _activeCats(db, 'EXPENSE');
      expect(cats.containsKey('Entertainment'), isTrue);
      expect(cats.containsKey('Food & Beverages'), isFalse);

      await db.close();
    });

    test('reused category ids keep their rows rather than colliding',
        () async {
      // Transportation, Tax & Charity, Health & Development and Other Expense
      // kept their ids precisely because UNIQUE(name, type) would reject a
      // second row with the same name.
      final db = _openTestDb();
      for (final id in [
        'cat_transport',
        'cat_charity',
        'cat_health',
        'cat_other_expense',
      ]) {
        final rows = await db.customSelect(
          'SELECT category_id FROM categories WHERE category_id = ?',
          variables: [Variable(id)],
        ).get();
        expect(rows, hasLength(1), reason: '$id should exist exactly once');
      }

      final dupes = await db.customSelect('''
        SELECT name, COUNT(*) AS n FROM categories
        WHERE type = 'EXPENSE' GROUP BY name HAVING n > 1
      ''').get();
      expect(dupes, isEmpty);

      await db.close();
    });

    test('income subcategories survive the retirement sweep', () async {
      // They use the old `sub_` prefix but the income side did not change.
      final db = _openTestDb();
      final subs = await _activeSubs(db);
      expect(subs.containsKey('Project Payment'), isTrue);
      expect(subs.containsKey('Sales Revenue'), isTrue);
      // While the old expense subcategories are gone from the pickers.
      expect(subs.containsKey('Snacks & Coffee'), isFalse);
      expect(subs.containsKey('Travel & Vacation'), isFalse);
      await db.close();
    });

    test('a hand reclassification survives reopening', () async {
      // beforeOpen re-seeds on every open, so this proves the seed still only
      // fills nulls after the taxonomy rewrite.
      final dir = await Directory.systemTemp.createTemp('finlife_v8b');
      final file = File('${dir.path}/finlife.sqlite');

      final first = AppDatabase.forTesting(NativeDatabase(file));
      await first.spendingBucketDao.setBucket(
        categoryId: 'cat_charity',
        subcategoryId: 'sc_tax_sedekah',
        bucket: 'WANTS',
      );
      await first.close();

      final second = AppDatabase.forTesting(NativeDatabase(file));
      final subs = await _activeSubs(second);
      expect(subs['Sedekah'], 'WANTS');
      await second.close();
    });
  });

  // ── TC-TX-003: the reset action ───────────────────────────────────────────

  group('TC-TX-003 — Reset Financial Records', () {
    test('clears records but keeps the taxonomy and settings', () async {
      final db = _openTestDb();
      await db.customStatement(
        'INSERT INTO financial_periods'
        '(period_code, start_date, end_date, financial_year, cutoff_day) '
        "VALUES('Nov-26','2026-10-25','2026-11-24',2026,25)",
      );
      await db.customStatement(
        "INSERT INTO transactions(transaction_id, transaction_date, type, "
        "category_id, amount, period_code, created_at, updated_at) "
        "VALUES('t1','2026-11-01','EXPENSE','cat_living',500000,'Nov-26','n','n')",
      );
      await db.customStatement(
        "INSERT INTO goals(goal_id, goal_name, target_amount, start_date, "
        "created_at, updated_at) VALUES('g1','Bali',20000000,'2026-11-01','n','n')",
      );
      await db.bucketListDao.insertList(
        BucketListsTableCompanion.insert(
          bucketListId: 'bl1',
          name: 'Bali Trip',
          createdAt: 'n',
          updatedAt: 'n',
        ),
      );

      await db.resetFinancialRecords();

      expect(await db.transactionDao.getById('t1'), isNull);
      expect(await db.goalDao.getAllGoals(), isEmpty);
      expect(await db.bucketListDao.getAllProgress(), isEmpty);

      // The taxonomy and settings are the whole point of keeping them.
      expect((await _activeCats(db, 'EXPENSE')).keys, hasLength(10));
      expect(await db.settingsDao.getCutoffDay(), 25);

      await db.close();
    });

    test('a tagged transaction does not block the reset', () async {
      // transactions.bucket_list_id references bucket_lists, so the order of
      // deletes matters; this is the case that would fail if it were wrong.
      final db = _openTestDb();
      await db.customStatement(
        'INSERT INTO financial_periods'
        '(period_code, start_date, end_date, financial_year, cutoff_day) '
        "VALUES('Nov-26','2026-10-25','2026-11-24',2026,25)",
      );
      await db.bucketListDao.insertList(
        BucketListsTableCompanion.insert(
          bucketListId: 'bl1',
          name: 'Bali Trip',
          createdAt: 'n',
          updatedAt: 'n',
        ),
      );
      await db.customStatement(
        "INSERT INTO transactions(transaction_id, transaction_date, type, "
        "category_id, amount, period_code, bucket_list_id, created_at, updated_at) "
        "VALUES('t1','2026-11-01','EXPENSE','cat_living',500000,'Nov-26',"
        "'bl1','n','n')",
      );
      await db.bucketListDao.insertItem(
        BucketListItemsTableCompanion.insert(
          bucketListItemId: 'i1',
          bucketListId: 'bl1',
          name: 'Flight',
          transactionId: const Value('t1'),
          createdAt: 'n',
          updatedAt: 'n',
        ),
      );

      await db.resetFinancialRecords();

      expect(await db.transactionDao.getById('t1'), isNull);
      expect(await db.bucketListDao.getAllProgress(), isEmpty);
      expect(await db.bucketListDao.getItems('bl1'), isEmpty);

      await db.close();
    });

    test('resetting an already empty database is harmless', () async {
      final db = _openTestDb();
      await db.resetFinancialRecords();
      await db.resetFinancialRecords();
      expect((await _activeCats(db, 'EXPENSE')).keys, hasLength(10));
      await db.close();
    });
  });

  // ── TC-TX-004: the v10 Entertainment rename ───────────────────────────────

  group('TC-TX-004 — Family Entertainment renamed to Entertainment', () {
    test('a fresh database uses the short name', () async {
      final db = _openTestDb();
      final cats = await _activeCats(db, 'EXPENSE');
      expect(cats.containsKey('Entertainment'), isTrue);
      expect(cats.containsKey('Family Entertainment'), isFalse);
      expect(cats['Entertainment'], 'WANTS');
      await db.close();
    });

    test('the retired pre-v8 category is removed when nothing uses it',
        () async {
      // It is literally named "Entertainment", and UNIQUE(name, type) would
      // reject the rename while it sits there.
      final db = _openTestDb();
      final rows = await db.customSelect(
        "SELECT name FROM categories WHERE category_id = 'cat_entertainment'",
      ).get();
      expect(rows, isEmpty);
      await db.close();
    });

    test('upgrading renames, and keeps history that still points at the old one',
        () async {
      final dir = await Directory.systemTemp.createTemp('finlife_v10');
      final file = File('${dir.path}/finlife.sqlite');

      // Build a v9-era database: the long name, plus a transaction filed
      // under the legacy Entertainment category.
      final seed = AppDatabase.forTesting(NativeDatabase(file));
      await seed.customSelect('SELECT 1').get();
      await seed.customStatement(
        "UPDATE categories SET name = 'Family Entertainment' "
        "WHERE category_id = 'cat_fam_ent'",
      );
      await seed.customStatement(
        "INSERT OR IGNORE INTO categories(category_id, name, type, is_active) "
        "VALUES('cat_entertainment','Entertainment','EXPENSE',0)",
      );
      await seed.customStatement(
        'INSERT INTO financial_periods'
        '(period_code, start_date, end_date, financial_year, cutoff_day) '
        "VALUES('Nov-26','2026-10-25','2026-11-24',2026,25)",
      );
      await seed.customStatement(
        "INSERT INTO transactions(transaction_id, transaction_date, type, "
        "category_id, amount, period_code, created_at, updated_at) "
        "VALUES('t1','2026-11-01','EXPENSE','cat_entertainment',"
        "250000,'Nov-26','n','n')",
      );
      await seed.customStatement('PRAGMA user_version = 9');
      await seed.close();

      final db = AppDatabase.forTesting(NativeDatabase(file));

      // Renamed, despite the collision.
      final cats = await _activeCats(db, 'EXPENSE');
      expect(cats.containsKey('Entertainment'), isTrue);
      expect(cats.containsKey('Family Entertainment'), isFalse);

      // The referenced legacy row survived, renamed out of the way rather
      // than deleted, so the transaction still resolves.
      final tx = await db.transactionDao.getById('t1');
      expect(tx, isNotNull);
      expect(tx!.categoryId, 'cat_entertainment');
      final legacy = await db.customSelect(
        "SELECT name FROM categories WHERE category_id = 'cat_entertainment'",
      ).getSingle();
      expect(legacy.read<String>('name'), 'Entertainment (old)');

      await db.close();
    });

    test('the rename is idempotent across reopens', () async {
      final dir = await Directory.systemTemp.createTemp('finlife_v10b');
      final file = File('${dir.path}/finlife.sqlite');

      final first = AppDatabase.forTesting(NativeDatabase(file));
      await first.customSelect('SELECT 1').get();
      await first.close();

      // beforeOpen re-runs the rename on every open.
      final second = AppDatabase.forTesting(NativeDatabase(file));
      final cats = await _activeCats(second, 'EXPENSE');
      expect(cats.containsKey('Entertainment'), isTrue);
      expect(cats.keys, hasLength(10));
      await second.close();
    });
  });
}

// ignore: unused_element
class _NoopUser extends QueryExecutorUser {
  @override
  int get schemaVersion => 8;

  @override
  Future<void> beforeOpen(_, __) async {}
}
