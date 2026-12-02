// Exercises the v4 -> v5 upgrade against a REALISTIC database: the full
// current schema including views, triggers and indexes, rather than the
// handful of bare tables the earlier migration test builds.
// Run with: flutter test test/features/migration_v5_test.dart

import 'dart:io';

import 'package:drift/backends.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finlife/core/database/app_database.dart';

class _NoopUser extends QueryExecutorUser {
  @override
  int get schemaVersion => 5;

  @override
  Future<void> beforeOpen(_, __) async {}
}

void main() {
  test('a full v4 database gains grocery_items on upgrade', () async {
    final dir = await Directory.systemTemp.createTemp('finlife_v5');
    final file = File('${dir.path}/finlife.sqlite');

    // 1. Build the complete current schema through onCreate.
    final seed = AppDatabase.forTesting(NativeDatabase(file));
    await seed.customSelect('SELECT 1').get();
    // Sanity: onCreate really did make everything.
    await seed.customSelect('SELECT 1 FROM grocery_items WHERE 1=0').get();
    await seed.customSelect('SELECT 1 FROM v_instrument_balance WHERE 1=0').get();
    await seed.customStatement(
      "INSERT INTO investments(investment_id, investment_name, investment_type, created_at, updated_at) "
      "VALUES('inv-1','Mutual Funds','Mutual Fund','now','now')",
    );
    await seed.close();

    // 2. Rewind to v4: drop the new table and stamp the old version, leaving
    //    every view and trigger in place exactly as a real v4 database has.
    final raw = NativeDatabase(file);
    await raw.ensureOpen(_NoopUser());
    await raw.runCustom('DROP TABLE grocery_items', const []);
    await raw.runCustom('PRAGMA user_version = 4', const []);
    await raw.close();

    // 3. Reopen at the current version — onUpgrade(4, 5) must run.
    final db = AppDatabase.forTesting(NativeDatabase(file));

    // Compared against db.schemaVersion, not a literal: every later migration
    // raises this, and the point of the test is the 4 -> current chain, not
    // the number it lands on.
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.data.values.first, db.schemaVersion);

    // The table is back and usable.
    expect(await db.groceryDao.getAllItems(), isEmpty);

    // Pre-existing data and the views that back the triggers are intact.
    final inv = await db
        .customSelect("SELECT investment_name FROM investments WHERE investment_id='inv-1'")
        .getSingle();
    expect(inv.read<String>('investment_name'), 'Mutual Funds');
    expect(await db.investmentDao.getInstrumentBalance('inv-1'), 0);

    await db.close();
  });

  test('a half-migrated database repairs itself on open', () async {
    // Reproduces the browser symptom: user_version already says 5, but the
    // table never got created, so every query against it fails. No onUpgrade
    // step will ever run to fix this — beforeOpen has to.
    final dir = await Directory.systemTemp.createTemp('finlife_v5c');
    final file = File('${dir.path}/finlife.sqlite');

    final seed = AppDatabase.forTesting(NativeDatabase(file));
    await seed.customSelect('SELECT 1').get();
    await seed.close();

    final raw = NativeDatabase(file);
    await raw.ensureOpen(_NoopUser());
    await raw.runCustom('DROP TABLE grocery_items', const []);
    // Version stays at 5 — this is the state onUpgrade cannot reach.
    await raw.runCustom('PRAGMA user_version = 5', const []);
    await raw.close();

    final db = AppDatabase.forTesting(NativeDatabase(file));
    expect(await db.groceryDao.getAllItems(), isEmpty);
    await db.close();
  });

  test('the DAO recreates its table on a live connection', () async {
    // beforeOpen cannot help here: the connection is already open, so the
    // repair pass has been and gone. This is the state a browser session is
    // in when the schema changed under a connection it is still holding.
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.customSelect('SELECT 1').get();
    await db.customStatement('DROP TABLE grocery_items');

    // Same live connection — no reopen, no migration.
    expect(await db.groceryDao.getAllItems(), isEmpty);

    await db.groceryDao.insertItem(
      GroceryItemsTableCompanion.insert(
        groceryItemId: 'g1',
        name: 'Telur',
        quantity: 1,
        unit: 'pack',
        createdAt: 'now',
        updatedAt: 'now',
      ),
    );
    expect(await db.groceryDao.getAllItems(), hasLength(1));
    await db.close();
  });

  test('opening an already-current database changes nothing', () async {
    final dir = await Directory.systemTemp.createTemp('finlife_v5b');
    final file = File('${dir.path}/finlife.sqlite');

    final first = AppDatabase.forTesting(NativeDatabase(file));
    await first.groceryDao.insertItem(
      GroceryItemsTableCompanion.insert(
        groceryItemId: 'g1',
        name: 'Beras',
        quantity: 2,
        unit: 'kg',
        createdAt: 'now',
        updatedAt: 'now',
      ),
    );
    await first.close();

    final second = AppDatabase.forTesting(NativeDatabase(file));
    expect(await second.groceryDao.getAllItems(), hasLength(1));
    await second.close();
  });
}
