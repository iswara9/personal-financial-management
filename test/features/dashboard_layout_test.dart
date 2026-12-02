// Dashboard wide-layout tests.
// Run with: flutter test test/features/dashboard_layout_test.dart
//
// These guard the fix for "the dashboard is too tight and not scrollable":
// the wide layout used to be a viewport-filling Column whose content rows were
// Expanded, so every card received a slice of whatever height the window had
// and the page itself could not scroll. On a laptop "Expenses by category"
// showed two of its six rows.

import 'package:drift/drift.dart' show Value, Variable;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finlife/core/database/app_database.dart';
import 'package:finlife/features/dashboard/dashboard_customize_screen.dart';
import 'package:finlife/features/dashboard/dashboard_layout.dart';
import 'package:finlife/features/dashboard/dashboard_layout_providers.dart';
import 'package:finlife/features/dashboard/dashboard_screen.dart';
import 'package:finlife/providers/database_provider.dart';

AppDatabase _openTestDb() => AppDatabase.forTesting(NativeDatabase.memory());

/// Every expense category the dashboard can show, so the category card has to
/// render its full top-5 + "Other" list — the case that used to be clipped.
const _expenseCategories = <(String, String, int)>[
  ('cat_living', 'Living Expenses', 4000000),
  ('cat_transport', 'Transportation', 3500000),
  ('cat_home_util', 'Home & Utilities', 3000000),
  ('cat_fam_ent', 'Entertainment', 2500000),
  ('cat_health', 'Health & Development', 2000000),
  ('cat_charity', 'Tax & Charity', 1500000),
  ('cat_kids', 'Kids & Education', 1000000),
];

Future<String> _seed(AppDatabase db) async {
  final period = await db.financialPeriodDao.getCurrentPeriodCode();
  final row = await db
      .customSelect(
        'SELECT start_date FROM financial_periods WHERE period_code = ?',
        variables: [Variable<String>(period)],
      )
      .getSingle();
  final date = row.read<String>('start_date');
  final now = DateTime.now().toIso8601String();

  var i = 0;
  await db.transactionDao.insertTransaction(
    TransactionsTableCompanion.insert(
      transactionId: 'tx-income',
      transactionDate: date,
      type: 'INCOME',
      amount: 30000000,
      periodCode: period,
      categoryId: const Value('cat_salary'),
      createdAt: now,
      updatedAt: now,
    ),
  );
  for (final (id, _, amount) in _expenseCategories) {
    await db.transactionDao.insertTransaction(
      TransactionsTableCompanion.insert(
        transactionId: 'tx-${i++}',
        transactionDate: date,
        type: 'EXPENSE',
        amount: amount,
        periodCode: period,
        categoryId: Value(id),
        createdAt: now,
        updatedAt: now,
      ),
    );
  }
  return period;
}

Widget _app(AppDatabase db) => ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: MaterialApp(home: const DashboardScreen()),
    );

Future<void> _pumpAt(WidgetTester tester, AppDatabase db, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_app(db));
  await tester.pumpAndSettle();
}

/// The outermost [Scrollable] of the widget carrying [key]. `.first` matters:
/// the page list contains the cards' own lists as descendants.
ScrollableState _scrollableIn(WidgetTester tester, Key key) =>
    tester.state<ScrollableState>(
      find
          .descendant(of: find.byKey(key), matching: find.byType(Scrollable))
          .first,
    );

const _wideScroll = Key('dashboard-wide-scroll');
const _categoryList = Key('dashboard-expense-category-list');

void main() {
  // ── TC-DL-001: the page scrolls ───────────────────────────────────────────

  group('TC-DL-001 — the wide dashboard is a scrolling page', () {
    testWidgets('a laptop-height window can be scrolled', (tester) async {
      final db = _openTestDb();
      await _seed(db);
      // 1440x810 is a common laptop viewport once browser chrome is taken off.
      await _pumpAt(tester, db, const Size(1440, 810));

      expect(find.byKey(_wideScroll), findsOneWidget);
      final position = _scrollableIn(tester, _wideScroll).position;
      expect(
        position.maxScrollExtent,
        greaterThan(0),
        reason: 'the page must scroll rather than cram every card into '
            'one viewport',
      );
    });

    testWidgets('scrolling reveals the bottom band', (tester) async {
      final db = _openTestDb();
      await _seed(db);
      await _pumpAt(tester, db, const Size(1440, 810));

      final position = _scrollableIn(tester, _wideScroll).position;
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();

      expect(find.text('Investment portfolio'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  // ── TC-DL-002: the category card is no longer cramped ─────────────────────

  group('TC-DL-002 — "Expenses by category" shows its whole list', () {
    testWidgets('the card needs no inner scrolling at laptop height',
        (tester) async {
      final db = _openTestDb();
      await _seed(db);
      await _pumpAt(tester, db, const Size(1440, 810));

      final inner = _scrollableIn(tester, _categoryList).position;
      expect(
        inner.maxScrollExtent,
        0,
        reason: 'top 5 + Other must fit in the band; this is exactly what was '
            'clipped to two rows before',
      );
    });

    testWidgets('every row is painted inside the card', (tester) async {
      final db = _openTestDb();
      await _seed(db);
      await _pumpAt(tester, db, const Size(1440, 810));

      final cardBottom = tester.getRect(find.byKey(_categoryList)).bottom;
      // Top 5 by amount, plus the rolled-up "Other" row.
      for (final name in [
        'Living Expenses',
        'Transportation',
        'Home & Utilities',
        'Entertainment',
        'Health & Development',
        'Other',
      ]) {
        final finder = find.descendant(
          of: find.byKey(_categoryList),
          matching: find.text(name),
        );
        expect(finder, findsOneWidget, reason: '$name row missing');
        expect(
          tester.getRect(finder).bottom,
          lessThanOrEqualTo(cardBottom),
          reason: '$name is laid out past the bottom of the card',
        );
      }
    });

    testWidgets('percentages render next to each row', (tester) async {
      final db = _openTestDb();
      await _seed(db);
      await _pumpAt(tester, db, const Size(1440, 810));

      // 4.0jt of 17.5jt total.
      expect(
        find.descendant(
          of: find.byKey(_categoryList),
          matching: find.text('23%'),
        ),
        findsOneWidget,
      );
    });
  });

  // ── TC-DL-003: no overflow across window sizes ────────────────────────────

  group('TC-DL-003 — no overflow at any supported width', () {
    for (final size in const [
      Size(2560, 1300), // large desktop
      Size(1680, 950),
      Size(1440, 810),
      Size(1280, 720), // three-column cutoff
      Size(1180, 800), // two-column band
      Size(960, 700), // narrowest wide layout
      Size(820, 1180), // tablet → narrow layout
      Size(390, 844), // phone
    ]) {
      testWidgets('${size.width.toInt()}x${size.height.toInt()} lays out clean',
          (tester) async {
        final db = _openTestDb();
        await _seed(db);
        await _pumpAt(tester, db, size);

        expect(tester.takeException(), isNull);
      });
    }
  });

  // ── TC-DL-004: column count follows width ─────────────────────────────────

  group('TC-DL-004 — bands drop to two columns on a narrow desktop', () {
    testWidgets('at 1180px the bands are two cards wide', (tester) async {
      final db = _openTestDb();
      await _seed(db);
      await _pumpAt(tester, db, const Size(1180, 800));
      // The page list builds lazily, so bring the lower bands into view first.
      final position = _scrollableIn(tester, _wideScroll).position;
      position.jumpTo(position.maxScrollExtent * 0.45);
      await tester.pumpAndSettle();

      // In the default arrangement the third pair is goals + recent expenses:
      // two columns pack the same ordered sections two at a time.
      final goals = tester.getRect(find.text('Goal progress'));
      final recent = tester.getRect(find.text('Recent Expenses'));
      expect(
        (goals.top - recent.top).abs(),
        lessThan(1),
        reason: 'below 1280 sections pair up instead of going three across',
      );
      expect(goals.left, lessThan(recent.left));
    });

    testWidgets('at 1440px the goals card sits in the first band',
        (tester) async {
      final db = _openTestDb();
      await _seed(db);
      await _pumpAt(tester, db, const Size(1440, 810));

      final trend = tester.getRect(find.text('Expenses by category'));
      final goals = tester.getRect(find.text('Goal progress'));
      expect(
        (goals.top - trend.top).abs(),
        lessThan(1),
        reason: 'at 1280+ the first band is three cards wide',
      );
    });
  });

  // ── TC-DL-005: the dashboard follows the saved arrangement ────────────────

  group('TC-DL-005 — the saved arrangement drives the page', () {
    testWidgets('a hidden section does not render', (tester) async {
      final db = _openTestDb();
      await _seed(db);
      await db.settingsDao.setValue(
        kDashboardLayoutSettingKey,
        DashboardLayout([
          for (final slot in DashboardLayout.defaults().slots)
            slot.id == DashboardWidgetId.goals
                ? slot.copyWith(visible: false)
                : slot,
        ]).encode(),
      );
      await _pumpAt(tester, db, const Size(1440, 810));

      expect(find.text('Goal progress'), findsNothing);
      expect(find.text('Expenses by category'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('reordering moves a section up the page', (tester) async {
      final db = _openTestDb();
      await _seed(db);
      final defaults = DashboardLayout.defaults();
      final investments = defaults.slots
          .indexWhere((s) => s.id == DashboardWidgetId.investments);
      // Drag the portfolio up to just after the allocation bar.
      await db.settingsDao.setValue(
        kDashboardLayoutSettingKey,
        defaults.reorder(investments, 2).encode(),
      );
      await _pumpAt(tester, db, const Size(1440, 810));

      // It is now in the first band, so it renders without scrolling.
      expect(find.text('Investment portfolio'), findsOneWidget);
      expect(
        tester.getRect(find.text('Investment portfolio')).top,
        lessThan(tester.getRect(find.text('Expenses by category')).top + 1),
      );
    });

    testWidgets('hiding everything explains itself instead of going blank',
        (tester) async {
      final db = _openTestDb();
      await _seed(db);
      await db.settingsDao.setValue(
        kDashboardLayoutSettingKey,
        DashboardLayout([
          for (final slot in DashboardLayout.defaults().slots)
            slot.copyWith(visible: false),
        ]).encode(),
      );
      await _pumpAt(tester, db, const Size(1440, 810));

      expect(find.text('Every section is hidden'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the Customize button opens the editor', (tester) async {
      final db = _openTestDb();
      await _seed(db);
      await _pumpAt(tester, db, const Size(1440, 810));

      await tester.tap(find.byKey(const Key('dashboard-customize-button')));
      await tester.pumpAndSettle();

      expect(find.byType(DashboardCustomizeScreen), findsOneWidget);
      expect(find.text('Customize dashboard'), findsOneWidget);
    });

    testWidgets('the narrow layout honours the order too', (tester) async {
      final db = _openTestDb();
      await _seed(db);
      final defaults = DashboardLayout.defaults();
      final budget =
          defaults.slots.indexWhere((s) => s.id == DashboardWidgetId.budget);
      await db.settingsDao.setValue(
        kDashboardLayoutSettingKey,
        defaults.reorder(budget, 0).encode(),
      );
      await _pumpAt(tester, db, const Size(390, 844));

      expect(find.text('Budget Overview'), findsOneWidget);
      expect(
        tester.getRect(find.text('Budget Overview')).top,
        lessThan(tester.getRect(find.text('Trend')).top),
      );
      expect(tester.takeException(), isNull);
    });
  });

}
