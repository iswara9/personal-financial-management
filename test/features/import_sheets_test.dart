// Covers the one import workbook: that it is built with the sheets and rows it
// claims, that its own examples are valid, and that the type column documents
// itself consistently in the file and in the app.
//
// Run with: flutter test test/features/import_sheets_test.dart

import 'package:excel/excel.dart' hide Border;
import 'package:flutter_test/flutter_test.dart';

import 'package:finlife/features/settings/import_sheets.dart';
import 'package:finlife/features/settings/sheet_cells.dart';

// ── Helpers ──────────────────────────────────────────────────────────────────

Excel _book({
  List<(String, String)> categories = const [],
  List<(String, String)> instruments = const [],
  List<String> goals = const [],
}) =>
    Excel.decodeBytes(buildImportWorkbook(
      categories: categories,
      instruments: instruments,
      activeGoals: goals,
    ));

/// The data rows of a sheet as lists of plain strings.
List<List<String>> _rows(Sheet sheet) => [
      for (var i = 1; i < sheet.rows.length; i++)
        if (!sheetRowIsBlank(sheet.rows[i]))
          [
            for (final c in sheet.rows[i]) c?.value?.toString() ?? '',
          ],
    ];

String _flatten(Sheet sheet) => sheet.rows
    .expand((r) => r)
    .map((c) => c?.value?.toString() ?? '')
    .join('|');

void main() {
  group('workbook structure', () {
    test('holds exactly the three sheets, and no placeholder', () {
      final tables = _book().tables;
      expect(tables.keys,
          containsAll([kTransactionsSheet, kGoalsSheet, kReferenceSheet]));
      // createExcel() opens with Sheet1; it must not survive into the file.
      expect(tables.keys, isNot(contains('Sheet1')));
      expect(tables.keys, hasLength(3));
    });

    test('writes the documented headers in order', () {
      final book = _book();
      List<String> header(Sheet s) =>
          [for (final c in s.rows.first) c?.value?.toString() ?? ''];

      expect(header(book.tables[kTransactionsSheet]!), kTransactionHeaders);
      expect(header(book.tables[kGoalsSheet]!), kGoalHeaders);
    });
  });

  group('example rows', () {
    test('every example carries a type the importer accepts', () {
      // A template whose own examples would be rejected teaches the wrong
      // format.
      final rows = _rows(_book().tables[kTransactionsSheet]!);
      expect(rows, isNotEmpty);
      for (final r in rows) {
        expect(kValidImportTypes, contains(r[1]),
            reason: 'example row has an invalid type: ${r[1]}');
      }
    });

    test('demonstrates all six types', () {
      final used =
          _rows(_book().tables[kTransactionsSheet]!).map((r) => r[1]).toSet();
      // Withdrawal and contribution both appear; so do both opening types.
      expect(used, containsAll(kValidImportTypes));
    });

    test('the OPENING_CASH example leaves the investment columns blank', () {
      final row = _rows(_book().tables[kTransactionsSheet]!)
          .firstWhere((r) => r[1] == kOpeningCash);
      expect(row[3], isEmpty, reason: 'category should be blank');
      expect(row[7], isEmpty, reason: 'investment_instrument should be blank');
      expect(row[9], isEmpty, reason: 'goal should be blank');
      expect(sheetNonEmpty(row[2]), isNotNull, reason: 'amount is required');
    });

    test('the OPENING_BALANCE example names an instrument and no category', () {
      final row = _rows(_book().tables[kTransactionsSheet]!)
          .firstWhere((r) => r[1] == kOpeningBalance);
      expect(row[3], isEmpty, reason: 'category should be blank');
      expect(row[7], isNotEmpty, reason: 'instrument is required');
      expect(row[8], isNotEmpty, reason: 'type is needed for a new instrument');
    });

    test('shows a split: two rows sharing date, type, instrument, description',
        () {
      final rows = _rows(_book().tables[kTransactionsSheet]!)
          .where((r) => r[1] == 'INVESTMENT_CONTRIBUTION')
          .toList();
      expect(rows, hasLength(2));
      expect(rows[0][0], rows[1][0], reason: 'same date');
      expect(rows[0][7], rows[1][7], reason: 'same instrument');
      expect(rows[0][5], rows[1][5], reason: 'same description');
      expect(rows[0][9], isNot(rows[1][9]), reason: 'different goals');
    });

    test('the Goals sheet has examples with the documented shape', () {
      final rows = _rows(_book().tables[kGoalsSheet]!);
      expect(rows, isNotEmpty);
      for (final r in rows) {
        expect(sheetNonEmpty(r[0]), isNotNull, reason: 'goal_name required');
        expect(sheetNonEmpty(r[1]), isNotNull, reason: 'target_amount required');
      }
    });
  });

  group('reference sheet', () {
    test('documents every type the importer accepts', () {
      final text = _flatten(_book().tables[kReferenceSheet]!);
      for (final t in kImportTypes) {
        expect(text, contains(t.value));
        expect(text, contains(t.description));
      }
    });

    test('lists the instrument types the field guide names', () {
      final text = _flatten(_book().tables[kReferenceSheet]!);
      for (final t in kInstrumentTypes) {
        expect(text, contains(t));
      }
    });

    test("echoes the user's own categories, instruments and goals", () {
      final text = _flatten(_book(
        categories: const [('Groceries', 'EXPENSE')],
        instruments: const [('Deposito BCA', 'Deposit')],
        goals: const ['House Down Payment'],
      ).tables[kReferenceSheet]!);

      expect(text, contains('Groceries'));
      expect(text, contains('EXPENSE'));
      expect(text, contains('Deposito BCA'));
      expect(text, contains('House Down Payment'));
    });

    test('warns about the double-count and the repeat import', () {
      final text = _flatten(_book().tables[kReferenceSheet]!);
      expect(text, contains('count twice'));
      expect(text, contains('already has an opening balance'));
      expect(text, contains('replaces your opening balance setting'));
    });

    test('survives a database with nothing in it', () {
      // A first-run user downloads this before they have any data.
      expect(() => _book(), returnsNormally);
      final text = _flatten(_book().tables[kReferenceSheet]!);
      expect(text, contains('Your categories'));
    });
  });

  group('the type table', () {
    test('kValidImportTypes matches the documented list', () {
      expect(kValidImportTypes, {for (final t in kImportTypes) t.value});
    });

    test('investment types are a subset of the valid types', () {
      expect(kValidImportTypes.containsAll(kInvestmentTypes), isTrue);
    });

    test('opening balance writes an investment record, opening cash does not',
        () {
      expect(kInvestmentTypes, contains(kOpeningBalance));
      expect(kInvestmentTypes, isNot(contains(kOpeningCash)));
    });

    test('only income and expense need a category', () {
      expect(kCategoryTypes, {'INCOME', 'EXPENSE'});
      expect(kCategoryTypes.intersection(kInvestmentTypes), isEmpty);
    });

    test('every type is described', () {
      for (final t in kImportTypes) {
        expect(t.description.trim(), isNotEmpty);
      }
    });
  });
}
