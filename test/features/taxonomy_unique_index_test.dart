// Taxonomy uniqueness tests.
// Run with: flutter test test/features/taxonomy_unique_index_test.dart
//
// CategoriesTable and SubcategoriesTable declared `uniqueColumns`, which looks
// like drift's table-level hook but is not — the real name is `uniqueKeys`.
// Drift never read the getter, so the UNIQUE constraints it described were
// silently absent from every database the app ever created. The only outward
// sign was an `override_on_non_overriding_member` warning.
//
// The constraints now live as unique indexes created alongside the schema.
// These tests pin both halves: that the indexes exist, and that they actually
// reject the duplicates the importer's LOWER(name) guard assumes cannot occur.

import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finlife/core/database/app_database.dart';

AppDatabase _openTestDb() => AppDatabase.forTesting(NativeDatabase.memory());

Future<Set<String>> _indexNames(AppDatabase db) async {
  final rows = await db
      .customSelect("SELECT name FROM sqlite_master WHERE type = 'index'")
      .get();
  return rows.map((r) => r.read<String>('name')).toSet();
}

Future<void> _insertCategory(
  AppDatabase db, {
  required String id,
  required String name,
  String type = 'EXPENSE',
}) =>
    db.customStatement(
      'INSERT INTO categories(category_id, name, type, is_active) '
      'VALUES(?,?,?,1)',
      [id, name, type],
    );

void main() {
  group('TC-TAX-001 — the taxonomy unique indexes are created', () {
    test('a fresh database has both indexes', () async {
      final db = _openTestDb();
      addTearDown(db.close);

      final indexes = await _indexNames(db);
      expect(indexes, contains('ux_categories_name_type'));
      expect(indexes, contains('ux_subcategories_category_name'));
    });
  });

  group('TC-TAX-002 — duplicate categories are rejected', () {
    test('the same name and type cannot be inserted twice', () async {
      final db = _openTestDb();
      addTearDown(db.close);

      await _insertCategory(db, id: 'cat_a', name: 'Holiday Fund');
      await expectLater(
        _insertCategory(db, id: 'cat_b', name: 'Holiday Fund'),
        throwsA(anything),
      );
    });

    test('the comparison is case-insensitive, matching the importer',
        () async {
      final db = _openTestDb();
      addTearDown(db.close);

      await _insertCategory(db, id: 'cat_a', name: 'Holiday Fund');
      // The importer looks rows up with LOWER(name), so a database that
      // accepted this spelling would disagree with the app about whether the
      // category already exists.
      await expectLater(
        _insertCategory(db, id: 'cat_b', name: 'holiday fund'),
        throwsA(anything),
      );
    });

    test('the same name under a different type is allowed', () async {
      final db = _openTestDb();
      addTearDown(db.close);

      await _insertCategory(db, id: 'cat_a', name: 'Bonus', type: 'EXPENSE');
      await _insertCategory(db, id: 'cat_b', name: 'Bonus', type: 'INCOME');

      final rows = await db
          .customSelect(
            'SELECT COUNT(*) AS n FROM categories WHERE LOWER(name) = ?',
            variables: [Variable<String>('bonus')],
          )
          .getSingle();
      expect(rows.read<int>('n'), 2);
    });
  });

  group('TC-TAX-003 — duplicate subcategories are rejected', () {
    test('the same name under one category cannot repeat', () async {
      final db = _openTestDb();
      addTearDown(db.close);

      await _insertCategory(db, id: 'cat_a', name: 'Travel');
      await db.customStatement(
        'INSERT INTO subcategories(subcategory_id, category_id, name, '
        'is_active) VALUES(?,?,?,1)',
        ['sub_a', 'cat_a', 'Flights'],
      );
      await expectLater(
        db.customStatement(
          'INSERT INTO subcategories(subcategory_id, category_id, name, '
          'is_active) VALUES(?,?,?,1)',
          ['sub_b', 'cat_a', 'FLIGHTS'],
        ),
        throwsA(anything),
      );
    });

    test('the same name under a different category is allowed', () async {
      final db = _openTestDb();
      addTearDown(db.close);

      await _insertCategory(db, id: 'cat_a', name: 'Travel');
      await _insertCategory(db, id: 'cat_b', name: 'Business');
      await db.customStatement(
        'INSERT INTO subcategories(subcategory_id, category_id, name, '
        'is_active) VALUES(?,?,?,1)',
        ['sub_a', 'cat_a', 'Flights'],
      );
      await db.customStatement(
        'INSERT INTO subcategories(subcategory_id, category_id, name, '
        'is_active) VALUES(?,?,?,1)',
        ['sub_b', 'cat_b', 'Flights'],
      );

      final row = await db
          .customSelect(
            "SELECT COUNT(*) AS n FROM subcategories WHERE name = 'Flights'",
          )
          .getSingle();
      expect(row.read<int>('n'), 2);
    });
  });

  group('TC-TAX-004 — the duplicate guard is necessary and correct', () {
    // The indexes shipped after the app did, so a database in the field may
    // already violate them. These two tests pin why the creation is guarded:
    // the unguarded statement really does throw, and the guard's detection
    // query really does catch the case that would make it throw.

    test('creating the index over dirty data throws — hence the guard',
        () async {
      final db = _openTestDb();
      addTearDown(db.close);

      await db.customStatement('DROP INDEX IF EXISTS ux_categories_name_type');
      await _insertCategory(db, id: 'cat_a', name: 'Duplicated');
      await _insertCategory(db, id: 'cat_b', name: 'duplicated');

      // This is the statement _createUniqueIndexIfClean would run unguarded.
      // On the upgrade path an uncaught throw here would leave the app unable
      // to open at all, which is what the guard exists to prevent.
      await expectLater(
        db.customStatement(
          'CREATE UNIQUE INDEX IF NOT EXISTS ux_categories_name_type '
          'ON categories(LOWER(name), type)',
        ),
        throwsA(anything),
      );
    });

    test("the guard's detection query finds the offending rows", () async {
      final db = _openTestDb();
      addTearDown(db.close);

      await db.customStatement('DROP INDEX IF EXISTS ux_categories_name_type');

      Future<bool> hasDuplicates() async => (await db
              .customSelect(
                'SELECT 1 FROM categories GROUP BY LOWER(name), type '
                'HAVING COUNT(*) > 1 LIMIT 1',
              )
              .get())
          .isNotEmpty;

      // The seeded taxonomy is clean, so the index would be created.
      expect(await hasDuplicates(), isFalse);

      await _insertCategory(db, id: 'cat_a', name: 'Duplicated');
      await _insertCategory(db, id: 'cat_b', name: 'duplicated');

      // Now it is dirty, so creation is skipped instead of throwing.
      expect(await hasDuplicates(), isTrue);
    });
  });
}
