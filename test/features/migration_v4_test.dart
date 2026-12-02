// Verifies the v3 -> v4 upgrade: investment_records.transaction_id becomes
// nullable while existing rows, triggers, views and indexes survive.
// Run with: flutter test test/features/migration_v4_test.dart

import 'dart:io';

import 'package:drift/backends.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finlife/core/database/app_database.dart';

/// Builds a v3-shaped database file by hand and stamps user_version = 3 so
/// that opening AppDatabase on it runs onUpgrade rather than onCreate.
Future<File> _writeV3Database() async {
  final dir = await Directory.systemTemp.createTemp('finlife_mig');
  final file = File('${dir.path}/finlife.sqlite');

  final db = NativeDatabase(file);
  // v3 shape: transaction_id is NOT NULL.
  await db.ensureOpen(_NoopUser());
  for (final stmt in [
    '''CREATE TABLE investments(
         investment_id TEXT NOT NULL PRIMARY KEY,
         investment_name TEXT NOT NULL,
         investment_type TEXT NOT NULL,
         notes TEXT NULL,
         created_at TEXT NOT NULL,
         updated_at TEXT NOT NULL)''',
    '''CREATE TABLE transactions(
         transaction_id TEXT NOT NULL PRIMARY KEY,
         transaction_date TEXT NOT NULL,
         type TEXT NOT NULL,
         category_id TEXT NULL,
         subcategory_id TEXT NULL,
         description TEXT NULL,
         amount INTEGER NOT NULL,
         period_code TEXT NOT NULL,
         recurring_id TEXT NULL,
         notes TEXT NULL,
         created_at TEXT NOT NULL,
         updated_at TEXT NOT NULL)''',
    '''CREATE TABLE goals(
         goal_id TEXT NOT NULL PRIMARY KEY,
         goal_name TEXT NOT NULL,
         target_amount INTEGER NOT NULL,
         start_date TEXT NOT NULL,
         target_date TEXT NULL,
         status TEXT NOT NULL,
         auto_complete_suspended INTEGER NOT NULL DEFAULT 0,
         completed_at TEXT NULL,
         notes TEXT NULL,
         created_at TEXT NOT NULL,
         updated_at TEXT NOT NULL)''',
    '''CREATE TABLE investment_records(
         investment_record_id TEXT NOT NULL PRIMARY KEY,
         investment_id TEXT NOT NULL REFERENCES investments(investment_id),
         transaction_id TEXT NOT NULL REFERENCES transactions(transaction_id),
         record_type TEXT NOT NULL,
         investment_date TEXT NOT NULL,
         amount INTEGER NOT NULL,
         goal_id TEXT NULL REFERENCES goals(goal_id),
         notes TEXT NULL,
         created_at TEXT NOT NULL,
         updated_at TEXT NOT NULL)''',
    'CREATE UNIQUE INDEX ix_ir_unique_tx ON investment_records(transaction_id)',
    'CREATE INDEX ix_ir_goal ON investment_records(goal_id)',
    "INSERT INTO investments VALUES('inv-1','Mutual Funds','Mutual Fund',NULL,'now','now')",
    "INSERT INTO transactions VALUES('tx-1','2026-01-10','INVESTMENT_CONTRIBUTION',NULL,NULL,NULL,3000000,'Jan-26',NULL,NULL,'now','now')",
    "INSERT INTO investment_records VALUES('rec-1','inv-1','tx-1','CONTRIBUTION','2026-01-10',3000000,NULL,NULL,'now','now')",
    'PRAGMA user_version = 3',
  ]) {
    await db.runCustom(stmt, const []);
  }
  await db.close();
  return file;
}

void main() {
  test('v3 -> v4 upgrade keeps data and allows null transaction_id', () async {
    final file = await _writeV3Database();

    final db = AppDatabase.forTesting(NativeDatabase(file));
    // Opening forces the migration to run. A v3 database upgrades straight
    // through to the current schema, so every step in between must apply.
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.data.values.first, db.schemaVersion);

    // The v5 step ran too, not just the v4 one this test is named for.
    await db
        .customSelect("SELECT 1 FROM grocery_items WHERE 1 = 0")
        .get();

    // The pre-existing record survived the table rebuild.
    final kept = await db
        .customSelect("SELECT * FROM investment_records WHERE investment_record_id = 'rec-1'")
        .getSingle();
    expect(kept.read<String>('transaction_id'), 'tx-1');
    expect(kept.read<int>('amount'), 3000000);

    // transaction_id now accepts null (the whole point of v4).
    await db.customStatement(
      "INSERT INTO investment_records VALUES('rec-ob','inv-1',NULL,'OPENING_BALANCE','2026-01-01',50000000,NULL,NULL,'now','now')",
    );

    // Views came back and now count OPENING_BALANCE.
    expect(await db.investmentDao.getInstrumentBalance('inv-1'), 53000000);
    expect(
      await db.investmentDao.getTotalInvestedAmountAsOf('2026-12-31'),
      53000000,
    );

    // Triggers came back: an over-sized withdrawal is still rejected.
    await expectLater(
      db.customStatement(
        "INSERT INTO investment_records VALUES('rec-bad','inv-1',NULL,'WITHDRAWAL','2026-02-01',99000000,NULL,NULL,'now','now')",
      ),
      throwsA(isA<Exception>()),
    );

    await db.close();
  });
}

/// Minimal QueryExecutorUser for opening a raw NativeDatabase without drift's
/// migration machinery.
class _NoopUser extends QueryExecutorUser {
  @override
  int get schemaVersion => 3;

  @override
  Future<void> beforeOpen(_, __) async {}
}
