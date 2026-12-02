// Grocery stock: DAO behaviour, the v4 -> v5 migration, and receipt parsing.
// Run with: flutter test test/features/grocery_test.dart

import 'dart:io';

import 'package:drift/backends.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finlife/core/database/app_database.dart';
import 'package:finlife/features/grocery/receipt_scanner_mobile.dart';

AppDatabase _openTestDb() => AppDatabase.forTesting(NativeDatabase.memory());

GroceryItemsTableCompanion _item(
  String id,
  String name, {
  double qty = 1,
  String unit = 'pcs',
  String? category,
  String? expiry,
}) =>
    GroceryItemsTableCompanion.insert(
      groceryItemId: id,
      name: name,
      quantity: qty,
      unit: unit,
      category: Value(category),
      expiryDate: Value(expiry),
      createdAt: 'now',
      updatedAt: 'now',
    );

void main() {
  group('GroceryDao', () {
    late AppDatabase db;

    setUp(() async {
      db = _openTestDb();
      await db.customSelect('SELECT 1').get();
    });
    tearDown(() async => db.close());

    test('insert, read back and delete', () async {
      await db.groceryDao.insertItem(
        _item('g1', 'Beras', qty: 5, unit: 'kg', category: 'Staples'),
      );

      final all = await db.groceryDao.getAllItems();
      expect(all, hasLength(1));
      expect(all.first.name, 'Beras');
      expect(all.first.quantity, 5);
      expect(all.first.unit, 'kg');

      await db.groceryDao.deleteItem('g1');
      expect(await db.groceryDao.getAllItems(), isEmpty);
    });

    test('fractional quantities survive the round trip', () async {
      await db.groceryDao.insertItem(_item('g1', 'Daging', qty: 0.5, unit: 'kg'));
      final all = await db.groceryDao.getAllItems();
      expect(all.first.quantity, 0.5);
    });

    test('search matches on name', () async {
      await db.groceryDao.insertItem(_item('g1', 'Indomie Goreng'));
      await db.groceryDao.insertItem(_item('g2', 'Aqua 600ml'));

      final hits = await db.groceryDao.getAllItems(searchText: 'indomie');
      expect(hits, hasLength(1));
      expect(hits.first.name, 'Indomie Goreng');
    });

    test('insertItems writes a whole receipt atomically', () async {
      await db.groceryDao.insertItems([
        _item('g1', 'Telur', qty: 1, unit: 'pack'),
        _item('g2', 'Susu', qty: 2),
      ]);
      expect(await db.groceryDao.getAllItems(), hasLength(2));
    });

    test('categories are distinct and exclude nulls', () async {
      await db.groceryDao.insertItem(_item('g1', 'Beras', category: 'Staples'));
      await db.groceryDao.insertItem(_item('g2', 'Gula', category: 'Staples'));
      await db.groceryDao.insertItem(_item('g3', 'Sabun'));

      expect(await db.groceryDao.getCategories(), ['Staples']);
    });
  });

  group('parseReceiptText', () {
    test('pulls line items and skips summary rows', () {
      const raw = '''
INDOMARET
JL SUDIRMAN NO 5
AQUA 600ML      2  7.000
INDOMIE GORENG  5  17.500
TOTAL              24.500
TUNAI              50.000
KEMBALI            25.500
''';
      final lines = parseReceiptText(raw);

      expect(lines.map((l) => l.name), ['AQUA 600ML', 'INDOMIE GORENG']);
      expect(lines[0].quantity, 2);
      expect(lines[0].unitPrice, 7000);
      expect(lines[1].quantity, 5);
      expect(lines[1].unitPrice, 17500);
    });

    test('handles the x separator and comma thousands', () {
      final lines = parseReceiptText('MINYAK GORENG 2 x 35,000');
      expect(lines, hasLength(1));
      expect(lines.first.quantity, 2);
      expect(lines.first.unitPrice, 35000);
    });

    test('returns nothing for text with no line items', () {
      expect(parseReceiptText('TERIMA KASIH\nSELAMAT BELANJA'), isEmpty);
    });
  });

  test('v4 -> v5 upgrade adds grocery_items and keeps existing data', () async {
    final dir = await Directory.systemTemp.createTemp('finlife_g5');
    final file = File('${dir.path}/finlife.sqlite');

    final raw = NativeDatabase(file);
    await raw.ensureOpen(_NoopUser());
    for (final stmt in [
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
      "INSERT INTO transactions VALUES('tx-1','2026-01-10','INCOME',NULL,NULL,NULL,5000000,'Jan-26',NULL,NULL,'now','now')",
      'PRAGMA user_version = 4',
    ]) {
      await raw.runCustom(stmt, const []);
    }
    await raw.close();

    final db = AppDatabase.forTesting(NativeDatabase(file));
    // Compared against db.schemaVersion, not a literal: every later migration
    // raises this, and the point of the test is the 4 -> current chain, not
    // the number it lands on.
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.data.values.first, db.schemaVersion);

    // New table is usable...
    await db.groceryDao.insertItem(_item('g1', 'Beras', qty: 2, unit: 'kg'));
    expect(await db.groceryDao.getAllItems(), hasLength(1));

    // ...and the pre-existing row is untouched.
    final kept = await db
        .customSelect("SELECT amount FROM transactions WHERE transaction_id='tx-1'")
        .getSingle();
    expect(kept.read<int>('amount'), 5000000);

    await db.close();
  });
}

class _NoopUser extends QueryExecutorUser {
  @override
  int get schemaVersion => 4;

  @override
  Future<void> beforeOpen(_, __) async {}
}
