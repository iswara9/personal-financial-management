// "Top 10 expenses", narrowed to one category.
// Run with: flutter test test/features/top_expenses_category_test.dart

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finlife/core/database/app_database.dart';
import 'package:finlife/core/database/daos/transaction_dao.dart';
import 'package:finlife/features/dashboard/dashboard_screen.dart';
import 'package:finlife/providers/database_provider.dart';

AppDatabase _openTestDb() => AppDatabase.forTesting(NativeDatabase.memory());

Future<void> _tx(
  AppDatabase db,
  String id,
  String type,
  int amount,
  String periodCode, {
  String? categoryId,
  String? description,
}) =>
    db.transactionDao.insertTransaction(
      TransactionsTableCompanion.insert(
        transactionId: id,
        transactionDate: DateTime.now().toIso8601String().substring(0, 10),
        type: type,
        amount: amount,
        periodCode: periodCode,
        categoryId: Value(categoryId),
        description: Value(description),
        createdAt: 'now',
        updatedAt: 'now',
      ),
    );

/// Two transport rides, two living-expense entries, one uncategorised expense
/// and one investment contribution. Amounts are synthetic.
Future<void> _seed(AppDatabase db, String period) async {
  await _tx(db, 'ride-1', 'EXPENSE', 300000, period,
      categoryId: 'cat_transport', description: 'Taxi');
  await _tx(db, 'ride-2', 'EXPENSE', 150000, period,
      categoryId: 'cat_transport', description: 'Train');
  await _tx(db, 'shop-1', 'EXPENSE', 900000, period,
      categoryId: 'cat_living', description: 'Groceries');
  await _tx(db, 'shop-2', 'EXPENSE', 200000, period,
      categoryId: 'cat_living', description: 'Bakery');
  await _tx(db, 'misc-1', 'EXPENSE', 50000, period, description: 'Parking');
  await _tx(db, 'inv-1', 'INVESTMENT_CONTRIBUTION', 1000000, period,
      description: 'Fund top-up');
}

void main() {
  late AppDatabase db;
  late String period;

  setUp(() async {
    db = _openTestDb();
    period = await db.financialPeriodDao.getCurrentPeriodCode();
    await _seed(db, period);
  });

  tearDown(() async => db.close());

  group('getTopExpenseItems by category', () {
    Future<List<String>> ids(String? key) async =>
        (await db.transactionDao.getTopExpenseItems(period, categoryKey: key))
            .map((t) => t.transactionId)
            .toList();

    test('no category: everything, largest first', () async {
      // "All categories" is spending only, matching the PDF report.
      expect(
          await ids(null), ['shop-1', 'ride-1', 'shop-2', 'ride-2', 'misc-1']);
    });

    test('one category: only its expenses, largest first', () async {
      expect(await ids('cat_transport'), ['ride-1', 'ride-2']);
    });

    test('the investment key: contributions only', () async {
      expect(await ids(TransactionDao.investmentCategoryKey), ['inv-1']);
    });

    test('the uncategorised key: expenses with no category', () async {
      expect(await ids(TransactionDao.uncategorisedKey), ['misc-1']);
    });

    test('the yearly query filters the same way', () async {
      final year = 2000 + int.parse(period.split('-')[1]);
      Future<List<String>> yearIds(String? key) async =>
          (await db.transactionDao
                  .getTopExpenseItemsForYear(year, categoryKey: key))
              .map((t) => t.transactionId)
              .toList();

      expect(await yearIds('cat_living'), ['shop-1', 'shop-2']);
      expect(await yearIds(TransactionDao.investmentCategoryKey), ['inv-1']);
      expect(await yearIds(TransactionDao.uncategorisedKey), ['misc-1']);
      expect(await yearIds(null), isNot(contains('inv-1')));
      expect((await yearIds(null)).length, 5);
    });
  });

  group('the dashboard picker', () {
    testWidgets('narrows the list to the chosen category', (tester) async {
      tester.view.physicalSize = const Size(1400, 6000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: DashboardScreen()),
      ));
      await tester.pumpAndSettle();

      // The dashboard builds only what is on screen; bring the section in.
      await tester.scrollUntilVisible(
        find.text('Top 10 expenses'),
        400,
        scrollable: find
            .byWidgetPredicate(
                (w) => w is Scrollable && w.axisDirection == AxisDirection.down)
            .first,
      );
      await tester.pumpAndSettle();

      final picker = find.byKey(const Key('top-expenses-category'));
      expect(picker, findsOneWidget);

      // Scoped to this section: Recent expenses lists the same rows.
      final section =
          find.ancestor(of: picker, matching: find.byType(Column)).first;
      Finder inTop(String text) =>
          find.descendant(of: section, matching: find.text(text));

      expect(inTop('Groceries'), findsOneWidget);
      expect(inTop('Taxi'), findsOneWidget);
      // Spending only by default, like the PDF report's largest expenses.
      expect(inTop('Fund top-up'), findsNothing);

      await tester.tap(picker);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Transportation').last);
      await tester.pumpAndSettle();

      expect(inTop('Taxi'), findsOneWidget);
      expect(inTop('Train'), findsOneWidget);
      expect(inTop('Groceries'), findsNothing);
      expect(inTop('Fund top-up'), findsNothing);

      // And back to everything.
      await tester.tap(picker);
      await tester.pumpAndSettle();
      await tester.tap(find.text('All categories').last);
      await tester.pumpAndSettle();
      expect(inTop('Groceries'), findsOneWidget);
      expect(inTop('Fund top-up'), findsNothing);

      // Investment top-ups are still one pick away.
      await tester.tap(picker);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Investment').last);
      await tester.pumpAndSettle();
      expect(inTop('Fund top-up'), findsOneWidget);
      expect(inTop('Groceries'), findsNothing);
    });
  });
}
