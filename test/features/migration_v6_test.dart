// Exercises the v5 -> v6 upgrade (bucket lists) against a REALISTIC database:
// the full current schema including views, triggers and indexes.
//
// v6 is the first migration to add a *column* to an existing table rather than
// only new tables, and createTable/IF NOT EXISTS cannot repair a missing
// column — so the half-migrated cases below are the ones that matter.
//
// Run with: flutter test test/features/migration_v6_test.dart

import 'dart:io';

import 'package:drift/backends.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finlife/core/database/app_database.dart';

class _NoopUser extends QueryExecutorUser {
  @override
  int get schemaVersion => 6;

  @override
  Future<void> beforeOpen(_, __) async {}
}

/// Strips v6 back out of a database that already has it: both tables, the
/// column (which needs a table rebuild, since SQLite before 3.35 cannot DROP
/// COLUMN and the whole point is to test re-adding it), the view and the
/// indexes.
Future<void> _rewindToV5(File file, {int stampVersion = 5}) async {
  final raw = NativeDatabase(file);
  await raw.ensureOpen(_NoopUser());

  await raw.runCustom('DROP VIEW IF EXISTS v_bucket_list_progress', const []);
  await raw.runCustom('DROP INDEX IF EXISTS ix_tx_bucket_list', const []);
  await raw.runCustom('DROP INDEX IF EXISTS ix_bli_list', const []);
  await raw.runCustom('DROP TABLE IF EXISTS bucket_list_items', const []);
  await raw.runCustom('DROP TABLE IF EXISTS bucket_lists', const []);

  // Rebuild transactions without bucket_list_id, the way a real v5 database
  // has it. Its indexes go with it and are recreated by the upgrade.
  await raw.runCustom('DROP INDEX IF EXISTS ux_tx_recurring', const []);
  await raw.runCustom('DROP INDEX IF EXISTS ix_tx_date', const []);
  await raw.runCustom('DROP INDEX IF EXISTS ix_tx_period_type', const []);
  await raw.runCustom('''
    CREATE TABLE transactions_v5 (
      transaction_id TEXT NOT NULL PRIMARY KEY,
      transaction_date TEXT NOT NULL,
      type TEXT NOT NULL,
      category_id TEXT REFERENCES categories(category_id),
      subcategory_id TEXT REFERENCES subcategories(subcategory_id),
      description TEXT,
      amount INTEGER NOT NULL,
      period_code TEXT NOT NULL REFERENCES financial_periods(period_code),
      recurring_id TEXT REFERENCES recurring_transactions(recurring_id),
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )
  ''', const []);
  await raw.runCustom('''
    INSERT INTO transactions_v5
      SELECT transaction_id, transaction_date, type, category_id,
             subcategory_id, description, amount, period_code, recurring_id,
             notes, created_at, updated_at
      FROM transactions
  ''', const []);
  await raw.runCustom('DROP TABLE transactions', const []);
  await raw.runCustom(
      'ALTER TABLE transactions_v5 RENAME TO transactions', const []);

  await raw.runCustom('PRAGMA user_version = $stampVersion', const []);
  await raw.close();
}

Future<bool> _hasBucketColumn(AppDatabase db) async {
  final cols = await db.customSelect('PRAGMA table_info(transactions)').get();
  return cols.any((r) => r.read<String>('name') == 'bucket_list_id');
}

void main() {
  test('a full v5 database gains the bucket-list schema on upgrade', () async {
    final dir = await Directory.systemTemp.createTemp('finlife_v6');
    final file = File('${dir.path}/finlife.sqlite');

    // 1. Build the complete current schema through onCreate, with data in it.
    final seed = AppDatabase.forTesting(NativeDatabase(file));
    await seed.customSelect('SELECT 1').get();
    await seed.customStatement(
      'INSERT INTO financial_periods'
      '(period_code, start_date, end_date, financial_year, cutoff_day) '
      "VALUES('Jun-27','2027-05-25','2027-06-24',2027,25)",
    );
    await seed.customStatement(
      "INSERT INTO transactions(transaction_id, transaction_date, type, "
      "category_id, amount, period_code, created_at, updated_at) "
      "VALUES('t1','2027-06-01','EXPENSE','cat_transport',3800000,'Jun-27','n','n')",
    );
    await seed.customStatement(
      "INSERT INTO investments(investment_id, investment_name, investment_type, "
      "created_at, updated_at) VALUES('inv-1','Mutual Funds','Mutual Fund','n','n')",
    );
    await seed.close();

    // 2. Rewind to v5.
    await _rewindToV5(file);

    // 3. Reopen at the current version — onUpgrade(5, 6) must run.
    final db = AppDatabase.forTesting(NativeDatabase(file));

    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.data.values.first, db.schemaVersion);

    // Tables, column and view all arrived.
    expect(await _hasBucketColumn(db), isTrue);
    expect(await db.bucketListDao.getAllProgress(), isEmpty);
    await db.customSelect('SELECT 1 FROM v_bucket_list_progress WHERE 1=0').get();

    // Pre-existing rows survived the table rebuild, untagged.
    final tx = await db.transactionDao.getById('t1');
    expect(tx, isNotNull);
    expect(tx!.amount, 3800000);
    expect(tx.bucketListId, isNull);

    // The views and triggers the earlier migrations installed still work.
    expect(await db.investmentDao.getInstrumentBalance('inv-1'), 0);

    // And the whole thing is usable end to end.
    await db.bucketListDao.insertList(
      BucketListsTableCompanion.insert(
        bucketListId: 'bl-1',
        name: 'Bali Trip',
        createdAt: 'n',
        updatedAt: 'n',
      ),
    );
    await db.bucketListDao.tagTransaction('t1', 'bl-1');
    expect((await db.bucketListDao.getProgress('bl-1'))!.spentAmount, 3800000);

    await db.close();
  });

  test('a half-migrated database repairs itself on open', () async {
    // Reproduces the browser symptom that broke grocery: user_version already
    // says 6, but the schema never landed. No onUpgrade step will ever run to
    // fix this — beforeOpen has to.
    final dir = await Directory.systemTemp.createTemp('finlife_v6b');
    final file = File('${dir.path}/finlife.sqlite');

    final seed = AppDatabase.forTesting(NativeDatabase(file));
    await seed.customSelect('SELECT 1').get();
    await seed.close();

    await _rewindToV5(file, stampVersion: 6);

    final db = AppDatabase.forTesting(NativeDatabase(file));
    expect(await _hasBucketColumn(db), isTrue);
    expect(await db.bucketListDao.getAllProgress(), isEmpty);
    await db.close();
  });

  test('the DAO rebuilds the schema on a live connection', () async {
    // beforeOpen cannot help here: the connection is already open, so the
    // repair pass has been and gone. This is the state a browser session is in
    // when the schema changed under a connection it is still holding.
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.customSelect('SELECT 1').get();
    await db.customStatement('DROP VIEW v_bucket_list_progress');
    await db.customStatement('DROP TABLE bucket_list_items');
    await db.customStatement('DROP TABLE bucket_lists');

    // Same live connection — no reopen, no migration.
    expect(await db.bucketListDao.getAllProgress(), isEmpty);

    await db.bucketListDao.insertList(
      BucketListsTableCompanion.insert(
        bucketListId: 'bl-1',
        name: 'Bali Trip',
        bucketType: const Value('Holiday'),
        createdAt: 'n',
        updatedAt: 'n',
      ),
    );
    final lists = await db.bucketListDao.getAllProgress();
    expect(lists, hasLength(1));
    expect(lists.single.name, 'Bali Trip');

    await db.close();
  });

  test('opening an already-current database changes nothing', () async {
    final dir = await Directory.systemTemp.createTemp('finlife_v6c');
    final file = File('${dir.path}/finlife.sqlite');

    final first = AppDatabase.forTesting(NativeDatabase(file));
    await first.bucketListDao.insertList(
      BucketListsTableCompanion.insert(
        bucketListId: 'bl-1',
        name: 'Home Office',
        createdAt: 'n',
        updatedAt: 'n',
      ),
    );
    await first.close();

    final second = AppDatabase.forTesting(NativeDatabase(file));
    final lists = await second.bucketListDao.getAllProgress();
    expect(lists, hasLength(1));
    expect(lists.single.name, 'Home Office');
    await second.close();
  });
}
