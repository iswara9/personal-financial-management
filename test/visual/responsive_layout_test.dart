// Renders every main screen with seeded data at three window widths.
//
// Two jobs, one pass:
//
//  1. It fails the suite on a layout overflow. flutter_test turns an
//     overflowing RenderFlex into a test failure, and a fixed-width table
//     column that no longer fits on a phone is exactly the kind of break
//     that no assertion-based test notices. Three widths are covered: a
//     desktop window, a small laptop, and a phone.
//
//  2. It writes a PNG of each screen to build/preview, so the design can
//     actually be looked at with rows in it. A widget test proves a screen
//     builds; it says nothing about whether the result reads well.
//
// Run just this file with:  flutter test test/visual/responsive_layout_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finlife/core/database/app_database.dart';
import 'package:finlife/core/theme/app_theme.dart';
import 'package:finlife/features/budget/budget_screen.dart';
import 'package:finlife/features/dashboard/dashboard_screen.dart';
import 'package:finlife/features/goals/goals_screen.dart';
import 'package:finlife/features/grocery/grocery_screen.dart';
import 'package:finlife/features/investments/investments_screen.dart';
import 'package:finlife/features/transactions/transactions_screen.dart';
import 'package:finlife/providers/database_provider.dart';

const _outDir = 'build/preview';
const _size = Size(1380, 1000);

/// The Material icon glyphs, which `flutter test` does not load by default —
/// without them every icon renders as a hollow box and the preview is useless
/// for judging layout.
Future<void> _loadIconFont() async {
  final flutterRoot = File(Platform.resolvedExecutable).parent.parent.parent;
  final candidates = [
    Platform.environment['FLUTTER_ROOT'],
    flutterRoot.path,
    '/opt/homebrew/share/flutter',
  ].whereType<String>().map(
        (root) => File('$root/bin/cache/artifacts/material_fonts/'
            'MaterialIcons-Regular.otf'),
      );
  for (final file in candidates) {
    if (!file.existsSync()) continue;
    final loader = FontLoader('MaterialIcons')
      ..addFont(file.readAsBytes().then((b) => ByteData.view(b.buffer)));
    await loader.load();
    return;
  }
  // ignore: avoid_print
  print('WARNING: MaterialIcons font not found; icons will render as boxes.');
}

Future<void> _loadFonts() async {
  await _loadIconFont();
  for (final family in const {
    'Playfair Display': [
      'assets/fonts/PlayfairDisplay-Regular.ttf',
      'assets/fonts/PlayfairDisplay-SemiBold.ttf',
      'assets/fonts/PlayfairDisplay-Bold.ttf',
      'assets/fonts/PlayfairDisplay-Italic.ttf',
    ],
    'Inter': [
      'assets/fonts/Inter-Regular.ttf',
      'assets/fonts/Inter-Medium.ttf',
      'assets/fonts/Inter-SemiBold.ttf',
    ],
  }.entries) {
    final loader = FontLoader(family.key);
    for (final path in family.value) {
      loader.addFont(
        File(path).readAsBytes().then((b) => ByteData.view(b.buffer)),
      );
    }
    await loader.load();
  }
}

AppDatabase _openDb() => AppDatabase.forTesting(NativeDatabase.memory());

Future<void> _shoot(WidgetTester tester, String name) async {
  await tester.pumpAndSettle();
  final image = await tester.runAsync(() async {
    final handle = captureImage(find.byType(MaterialApp).evaluate().first);
    final bytes =
        await (await handle).toByteData(format: ui.ImageByteFormat.png);
    return bytes!.buffer.asUint8List();
  });
  final file = File('$_outDir/$name.png')..createSync(recursive: true);
  file.writeAsBytesSync(image!);
  // ignore: avoid_print
  print('wrote ${file.path}');
}

Widget _app(Widget child, AppDatabase db) => ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: MaterialApp(
        theme: AppTheme.light,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
    );

// ── Seeding ──────────────────────────────────────────────────────────────────

String _iso(DateTime d) => d.toIso8601String().substring(0, 10);

Future<void> _tx(
  AppDatabase db, {
  required String id,
  required String type,
  required int amount,
  required String period,
  String? categoryId,
  String? subcategoryId,
  String? description,
  DateTime? on,
}) async {
  final now = DateTime.now().toIso8601String();
  await db.transactionDao.insertTransaction(
    TransactionsTableCompanion.insert(
      transactionId: id,
      transactionDate: _iso(on ?? DateTime.now()),
      type: type,
      amount: amount,
      periodCode: period,
      categoryId: drift.Value(categoryId),
      subcategoryId: drift.Value(subcategoryId),
      description: drift.Value(description),
      createdAt: now,
      updatedAt: now,
    ),
  );
}

Future<void> _budget(
  AppDatabase db, {
  required String id,
  required String name,
  required String categoryId,
  required int target,
}) async {
  final now = DateTime.now().toIso8601String();
  await db.budgetDao.insertBudget(
    BudgetsTableCompanion.insert(
      budgetId: id,
      name: name,
      categoryId: drift.Value(categoryId),
      targetAmount: target,
      periodType: 'MONTHLY',
      startDate: _iso(DateTime(DateTime.now().year, DateTime.now().month, 1)),
      createdAt: now,
      updatedAt: now,
    ),
  );
}

Future<String> _seedMoney(AppDatabase db) async {
  final period = await db.financialPeriodDao.getCurrentPeriodCode();
  final today = DateTime.now();
  await _tx(db,
      id: 't1',
      type: 'INCOME',
      amount: 24500000,
      period: period,
      categoryId: 'cat_salary',
      description: 'Monthly salary',
      on: today.subtract(const Duration(days: 1)));
  await _tx(db,
      id: 't2',
      type: 'INCOME',
      amount: 3200000,
      period: period,
      categoryId: 'cat_freelance',
      description: 'Design retainer',
      on: today.subtract(const Duration(days: 2)));
  await _tx(db,
      id: 't3',
      type: 'EXPENSE',
      amount: 1850000,
      period: period,
      categoryId: 'cat_living',
      description: 'Weekly groceries',
      on: today.subtract(const Duration(days: 2)));
  await _tx(db,
      id: 't4',
      type: 'EXPENSE',
      amount: 640000,
      period: period,
      categoryId: 'cat_transport',
      description: 'Fuel',
      on: today.subtract(const Duration(days: 3)));
  await _tx(db,
      id: 't5',
      type: 'EXPENSE',
      amount: 2250000,
      period: period,
      categoryId: 'cat_home_util',
      description: 'Electricity and water',
      on: today.subtract(const Duration(days: 4)));
  await _tx(db,
      id: 't6',
      type: 'EXPENSE',
      amount: 480000,
      period: period,
      categoryId: 'cat_fam_ent',
      description: 'Cinema and dinner',
      on: today.subtract(const Duration(days: 5)));
  await _tx(db,
      id: 't7',
      type: 'EXPENSE',
      amount: 1200000,
      period: period,
      categoryId: 'cat_kids',
      description: 'School fees',
      on: today.subtract(const Duration(days: 6)));
  await _tx(db,
      id: 't8',
      type: 'EXPENSE',
      amount: 350000,
      period: period,
      categoryId: 'cat_health',
      description: 'Pharmacy',
      on: today.subtract(const Duration(days: 7)));
  return period;
}

Future<void> _seedBudgets(AppDatabase db) async {
  await _budget(db,
      id: 'b1', name: 'Living Expenses', categoryId: 'cat_living', target: 4000000);
  await _budget(db,
      id: 'b2', name: 'Transportation', categoryId: 'cat_transport', target: 700000);
  await _budget(db,
      id: 'b3',
      name: 'Home & Utilities',
      categoryId: 'cat_home_util',
      target: 2000000);
  await _budget(db,
      id: 'b4', name: 'Entertainment', categoryId: 'cat_fam_ent', target: 1500000);
  await _budget(db,
      id: 'b5', name: 'Kids & Education', categoryId: 'cat_kids', target: 3000000);
}

Future<void> _seedInvestments(AppDatabase db, String period) async {
  final now = DateTime.now().toIso8601String();
  final today = _iso(DateTime.now());
  var n = 0;
  for (final (id, name, type, amount) in const [
    ('inv1', 'BBCA', 'Stock', 12500000),
    ('inv2', 'Reksa Dana Pasar Uang', 'Mutual Fund', 8400000),
    ('inv3', 'Emas Antam', 'Gold', 6200000),
    ('inv4', 'SBN Retail ORI025', 'Bond', 5000000),
  ]) {
    await db.investmentDao.insertInvestment(
      InvestmentsTableCompanion.insert(
        investmentId: id,
        investmentName: name,
        investmentType: type,
        createdAt: now,
        updatedAt: now,
      ),
    );
    n++;
    final txId = 'itx$n';
    await db.transactionDao.insertTransaction(
      TransactionsTableCompanion.insert(
        transactionId: txId,
        transactionDate: today,
        type: 'INVESTMENT_CONTRIBUTION',
        amount: amount,
        periodCode: period,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await db.investmentDao.insertRecord(
      InvestmentRecordsTableCompanion.insert(
        investmentRecordId: 'rec$n',
        investmentId: id,
        transactionId: drift.Value(txId),
        recordType: 'CONTRIBUTION',
        investmentDate: today,
        amount: amount,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }
}

Future<void> _seedRecurring(AppDatabase db) async {
  final now = DateTime.now().toIso8601String();
  var n = 0;
  for (final (desc, type, amount, freq, inDays) in const [
    ('Monthly salary', 'INCOME', 24500000, 'MONTHLY', 24),
    ('Internet and TV', 'EXPENSE', 450000, 'MONTHLY', 9),
    ('Gym membership', 'EXPENSE', 350000, 'MONTHLY', 17),
    ('Car insurance', 'EXPENSE', 4200000, 'YEARLY', 120),
  ]) {
    n++;
    await db.into(db.recurringTransactionsTable).insert(
          RecurringTransactionsTableCompanion.insert(
            recurringId: 'r$n',
            description: desc,
            type: type,
            amount: amount,
            frequency: freq,
            startDate: _iso(DateTime.now()),
            nextRunDate: _iso(DateTime.now().add(Duration(days: inDays))),
            createdAt: now,
            updatedAt: now,
          ),
        );
  }
}

Future<void> _seedGoals(AppDatabase db) async {
  final now = DateTime.now().toIso8601String();
  var n = 0;
  for (final (name, target) in const [
    ('Emergency Fund', 60000000),
    ('Umrah 2028', 90000000),
    ('New Laptop', 25000000),
  ]) {
    n++;
    await db.goalDao.insertGoal(
      GoalsTableCompanion.insert(
        goalId: 'g$n',
        goalName: name,
        targetAmount: target,
        startDate: _iso(DateTime.now()),
        createdAt: now,
        updatedAt: now,
      ),
    );
  }
}

Future<void> _seedGrocery(AppDatabase db) async {
  final now = DateTime.now().toIso8601String();
  var n = 0;
  for (final (name, category, qty, unit, price) in const [
    ('Beras Pandan Wangi', 'Staples', 10.0, 'kg', 16000),
    ('Minyak Goreng', 'Staples', 2.0, 'liter', 35000),
    ('Telur Ayam', 'Protein', 1.5, 'kg', 29000),
    ('Susu UHT', 'Dairy', 6.0, 'pcs', 18500),
    ('Gula Pasir', 'Staples', 2.0, 'kg', 17000),
  ]) {
    n++;
    await db.groceryDao.insertItem(
      GroceryItemsTableCompanion.insert(
        groceryItemId: 'gi$n',
        name: name,
        category: drift.Value(category),
        quantity: qty,
        unit: unit,
        unitPrice: drift.Value(price),
        createdAt: now,
        updatedAt: now,
      ),
    );
  }
}

// ── Runs ─────────────────────────────────────────────────────────────────────

void main() {
  setUpAll(_loadFonts);

  Future<void> run(
    WidgetTester tester,
    String name,
    Widget screen,
    Future<void> Function(AppDatabase db) seed, {
    String? tab,
    Size size = _size,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = _openDb();
    await seed(db);
    await tester.pumpWidget(_app(screen, db));
    if (tab != null) {
      await tester.pumpAndSettle();
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
    }
    await _shoot(tester, name);
  }

  // Tall enough to catch the whole page in one shot, for comparing the
  // arrangement against the design reference.
  testWidgets(
      'dashboard-full',
      (t) => run(t, 'dashboard-full', const DashboardScreen(), (db) async {
            final p = await _seedMoney(db);
            await _seedBudgets(db);
            await _seedInvestments(db, p);
            await _seedGoals(db);
          }, size: const Size(1536, 2100)));

  testWidgets('dashboard', (t) => run(t, 'dashboard', const DashboardScreen(),
      (db) async {
    final p = await _seedMoney(db);
    await _seedBudgets(db);
    await _seedInvestments(db, p);
    await _seedGoals(db);
  }));

  testWidgets('transactions',
      (t) => run(t, 'transactions', const TransactionsScreen(), (db) async {
            await _seedMoney(db);
          }));

  testWidgets('budget', (t) => run(t, 'budget', const BudgetScreen(), (db) async {
        await _seedMoney(db);
        await _seedBudgets(db);
      }));

  testWidgets('investments',
      (t) => run(t, 'investments', const InvestmentsScreen(), (db) async {
            final p = await _seedMoney(db);
            await _seedInvestments(db, p);
          }));

  testWidgets('goals', (t) => run(t, 'goals', const GoalsScreen(), (db) async {
        await _seedMoney(db);
        await _seedGoals(db);
      }));

  testWidgets(
      'investments-records',
      (t) => run(t, 'investments-records', const InvestmentsScreen(),
              (db) async {
            final p = await _seedMoney(db);
            await _seedInvestments(db, p);
          }, tab: 'Records'));

  testWidgets(
      'transactions-recurring',
      (t) => run(t, 'transactions-recurring', const TransactionsScreen(),
              (db) async {
            await _seedMoney(db);
            await _seedRecurring(db);
          }, tab: 'Recurring'));

  // A second pass at awkward widths. These shots exist to be looked at, but
  // they earn their keep even unlooked-at: an overflowing Row fails the run.
  for (final (label, size) in const [
    ('narrow', Size(1080, 1400)),
    ('phone', Size(430, 1600)),
  ]) {
    testWidgets('$label-dashboard',
        (t) => run(t, '$label-dashboard', const DashboardScreen(), (db) async {
              final p = await _seedMoney(db);
              await _seedBudgets(db);
              await _seedInvestments(db, p);
              await _seedGoals(db);
            }, size: size));

    testWidgets('$label-transactions',
        (t) => run(t, '$label-transactions', const TransactionsScreen(),
                (db) async {
              await _seedMoney(db);
            }, size: size));

    testWidgets('$label-budget',
        (t) => run(t, '$label-budget', const BudgetScreen(), (db) async {
              await _seedMoney(db);
              await _seedBudgets(db);
            }, size: size));

    testWidgets('$label-goals',
        (t) => run(t, '$label-goals', const GoalsScreen(), (db) async {
              await _seedMoney(db);
              await _seedGoals(db);
            }, size: size));

    testWidgets('$label-investments',
        (t) => run(t, '$label-investments', const InvestmentsScreen(),
                (db) async {
              final p = await _seedMoney(db);
              await _seedInvestments(db, p);
            }, size: size));

    testWidgets('$label-grocery',
        (t) => run(t, '$label-grocery', const GroceryScreen(), (db) async {
              await _seedGrocery(db);
            }, size: size));
  }

  testWidgets(
      'phone-investments-records',
      (t) => run(t, 'phone-investments-records', const InvestmentsScreen(),
              (db) async {
            final p = await _seedMoney(db);
            await _seedInvestments(db, p);
          }, tab: 'Records', size: const Size(430, 1600)));

  testWidgets(
      'phone-transactions-recurring',
      (t) => run(t, 'phone-transactions-recurring', const TransactionsScreen(),
              (db) async {
            await _seedMoney(db);
            await _seedRecurring(db);
          }, tab: 'Recurring', size: const Size(430, 1600)));

  testWidgets('grocery',
      (t) => run(t, 'grocery', const GroceryScreen(), (db) async {
            await _seedGrocery(db);
          }));
}
