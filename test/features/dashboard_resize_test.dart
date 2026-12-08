// Per-section resizing on the dashboard.
// Run with: flutter test test/features/dashboard_resize_test.dart
//
// The arrangement used to carry order, visibility and a width in thirds.
// Width is now counted in sixths and each resizable section also carries its
// own height, so a card can be stretched rather than only reordered.
//
// Two invariants matter more than the feature itself and are pinned here:
//
//   * One stored layout still has to serve every window width. The grid does
//     not change with the window — the *floor* on how narrow a card may get
//     does — so a section set to a sixth renders at a sixth on a wide monitor
//     and at the floor on a small one, instead of a breakpoint reshuffling
//     the widths the user chose.
//   * A height the user set is used literally, while a default height still
//     grows with a tall window. Stretching a number someone typed is worse
//     than leaving a little empty space.

import 'dart:convert';

import 'package:drift/drift.dart' show Value, Variable;
import 'package:drift/native.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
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

DashboardSlot _slotOf(DashboardLayout layout, DashboardWidgetId id) =>
    layout.slots.firstWhere((s) => s.id == id);

/// A layout holding only [ids], so band packing is unambiguous.
DashboardLayout _only(
  List<DashboardWidgetId> ids, {
  int span = 2,
  double? height,
}) =>
    DashboardLayout([
      for (final id in DashboardWidgetId.values)
        DashboardSlot(
          id: id,
          visible: ids.contains(id),
          span: id == DashboardWidgetId.kpis ||
                  id == DashboardWidgetId.allocation
              ? DashboardLayout.maxSpan
              : span,
          height: ids.contains(id) ? height : null,
        ),
    ]);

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
  await db.transactionDao.insertTransaction(
    TransactionsTableCompanion.insert(
      transactionId: 'tx-exp',
      transactionDate: date,
      type: 'EXPENSE',
      amount: 4000000,
      periodCode: period,
      categoryId: const Value('cat_living'),
      createdAt: now,
      updatedAt: now,
    ),
  );
  return period;
}

/// Four instruments, one of them with money taken back out and one earmarked
/// to a goal, so every optional line of the portfolio card is exercised.
Future<void> _seedInvestments(AppDatabase db) async {
  final now = DateTime.now().toIso8601String();
  final date = now.substring(0, 10);
  var n = 0;
  Future<void> instrument(
    String name,
    String type,
    int contribution, {
    int withdrawal = 0,
    bool toGoal = false,
  }) async {
    final id = 'inv-${n++}';
    await db.investmentDao.insertInvestment(
      InvestmentsTableCompanion.insert(
        investmentId: id,
        investmentName: name,
        investmentType: type,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await db.investmentDao.insertRecord(
      InvestmentRecordsTableCompanion.insert(
        investmentRecordId: '$id-in',
        investmentId: id,
        recordType: 'OPENING_BALANCE',
        investmentDate: date,
        amount: contribution,
        goalId: toGoal ? const Value('goal-1') : const Value.absent(),
        createdAt: now,
        updatedAt: now,
      ),
    );
    if (withdrawal > 0) {
      await db.investmentDao.insertRecord(
        InvestmentRecordsTableCompanion.insert(
          investmentRecordId: '$id-out',
          investmentId: id,
          recordType: 'WITHDRAWAL',
          investmentDate: date,
          amount: withdrawal,
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
  }

  await db.goalDao.insertGoal(
    GoalsTableCompanion.insert(
      goalId: 'goal-1',
      goalName: 'Rumah',
      targetAmount: 900000000,
      startDate: date,
      status: const Value('IN_PROGRESS'),
      createdAt: now,
      updatedAt: now,
    ),
  );
  // Amounts long enough to be the real test: nine figures in a card that may
  // be a sixth of the window.
  await instrument('Reksadana Pasar Uang', 'Mutual Fund', 310000000,
      toGoal: true);
  await instrument('Saham Blue Chip', 'Stock', 180000000, withdrawal: 24000000);
  await instrument('Logam Mulia Antam', 'Gold', 95000000);
  await instrument('Deposito Berjangka', 'Deposit', 40000000);
}

Future<void> _pumpDashboard(
  WidgetTester tester,
  AppDatabase db,
  Size size,
) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: const MaterialApp(home: DashboardScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  // ── TC-RS-001: the width grid ─────────────────────────────────────────────

  group('TC-RS-001 — width is counted in sixths', () {
    test('six is the maximum span and every step has a label', () {
      expect(DashboardLayout.maxSpan, 6);
      for (var span = 1; span <= DashboardLayout.maxSpan; span++) {
        expect(DashboardLayout.labelForSpan(span), isNotEmpty);
      }
      // The two steps people actually reach for read as words, not fractions.
      expect(DashboardLayout.labelForSpan(3), 'Half');
      expect(DashboardLayout.labelForSpan(6), 'Full width');
    });

    test('an out-of-range span still produces a label', () {
      expect(DashboardLayout.labelForSpan(0), isNotEmpty);
      expect(DashboardLayout.labelForSpan(99), isNotEmpty);
    });

    test('a sixth-width section packs six to a band', () {
      final layout = _only(
        [
          DashboardWidgetId.trend,
          DashboardWidgetId.expensesByCategory,
          DashboardWidgetId.goals,
          DashboardWidgetId.recentExpenses,
          DashboardWidgetId.topExpenses,
          DashboardWidgetId.investments,
        ],
        span: 1,
      );
      final bands = layout.bands(columns: DashboardLayout.maxSpan);
      expect(bands.length, 1);
      expect(bands.single.slots.length, 6);
    });

    test('half-width sections pack two to a band', () {
      final layout = _only(
        [
          DashboardWidgetId.trend,
          DashboardWidgetId.goals,
          DashboardWidgetId.investments,
        ],
        span: 3,
      );
      final bands = layout.bands(columns: DashboardLayout.maxSpan);
      expect(bands.length, 2);
      expect(bands.first.slots.length, 2);
      expect(bands.last.slots.length, 1);
    });
  });

  // ── TC-RS-002: the width floor replaces the old breakpoint ────────────────

  group('TC-RS-002 — a narrow window raises the floor, not the grid', () {
    test('minSpan lifts a span that is too narrow for the window', () {
      final slot = DashboardSlot(
        id: DashboardWidgetId.trend,
        visible: true,
        span: 1,
      );
      expect(DashboardLayout.costOf(slot, 6), 1);
      expect(DashboardLayout.costOf(slot, 6, minSpan: 3), 3);
    });

    test('a span already above the floor is left alone', () {
      final slot = DashboardSlot(
        id: DashboardWidgetId.trend,
        visible: true,
        span: 6,
      );
      expect(DashboardLayout.costOf(slot, 6, minSpan: 3), 6);
    });

    test('a floor wider than the row cannot exceed it', () {
      final slot = DashboardSlot(
        id: DashboardWidgetId.trend,
        visible: true,
        span: 1,
      );
      // A pathological floor must still produce a span that fits, or the
      // packing loop would flush forever on a section that never fits.
      expect(DashboardLayout.costOf(slot, 2, minSpan: 99), 2);
    });

    test('the floor makes sixth-width sections share a band', () {
      final layout = _only(
        [
          DashboardWidgetId.trend,
          DashboardWidgetId.expensesByCategory,
          DashboardWidgetId.goals,
        ],
        span: 1,
      );
      // Wide enough for sixths: all three fit with room to spare.
      expect(layout.bands(columns: 6).length, 1);
      // On a smaller window the floor is a half, so only two fit per band.
      final floored = layout.bands(columns: 6, minSpan: 3);
      expect(floored.length, 2);
      expect(floored.first.slots.length, 2);
    });
  });

  // ── TC-RS-003: heights ────────────────────────────────────────────────────

  group('TC-RS-003 — a section carries its own height', () {
    test('an untouched section reports the shipped default', () {
      final slot = _slotOf(DashboardLayout.defaults(), DashboardWidgetId.trend);
      expect(slot.height, isNull);
      expect(slot.hasExplicitHeight, isFalse);
      expect(
        slot.effectiveHeight,
        kDashboardWidgetSpecs[DashboardWidgetId.trend]!.bandHeight,
      );
    });

    test('a set height overrides the default', () {
      final slot = _slotOf(DashboardLayout.defaults(), DashboardWidgetId.trend)
          .copyWith(height: 620);
      expect(slot.hasExplicitHeight, isTrue);
      expect(slot.effectiveHeight, 620);
    });

    test('clearHeight goes back to the default', () {
      final slot = _slotOf(DashboardLayout.defaults(), DashboardWidgetId.trend)
          .copyWith(height: 620)
          .copyWith(clearHeight: true);
      expect(slot.height, isNull);
      expect(
        slot.effectiveHeight,
        kDashboardWidgetSpecs[DashboardWidgetId.trend]!.bandHeight,
      );
    });

    test('copyWith without a height leaves an existing one alone', () {
      // Null means "unchanged", which is why clearing needs its own flag.
      final slot = _slotOf(DashboardLayout.defaults(), DashboardWidgetId.trend)
          .copyWith(height: 620)
          .copyWith(span: 4);
      expect(slot.span, 4);
      expect(slot.height, 620);
    });

    test('the band takes the tallest height in it', () {
      final layout = DashboardLayout([
        for (final id in DashboardWidgetId.values)
          DashboardSlot(
            id: id,
            visible: id == DashboardWidgetId.trend ||
                id == DashboardWidgetId.recentExpenses,
            span: 3,
            height: id == DashboardWidgetId.recentExpenses ? 700 : null,
          ),
      ]);
      final band = layout.bands(columns: 6).single;
      // recentExpenses ships at 440 and trend at 470, so without the override
      // the band would be 470 — the stretched card has to lift the row.
      expect(band.height, 700);
      expect(band.hasExplicitHeight, isTrue);
    });

    test('a band of untouched sections is not marked explicit', () {
      final band = _only([
        DashboardWidgetId.trend,
        DashboardWidgetId.goals,
      ], span: 3).bands(columns: 6).single;
      expect(band.hasExplicitHeight, isFalse);
      expect(
        band.height,
        kDashboardWidgetSpecs[DashboardWidgetId.trend]!.bandHeight,
      );
    });

    test('the self-sizing sections are neither resizable nor narrowable', () {
      for (final id in [DashboardWidgetId.kpis, DashboardWidgetId.netWorth]) {
        final spec = kDashboardWidgetSpecs[id]!;
        expect(spec.resizable, isFalse, reason: spec.title);
        expect(spec.spanLocked, isTrue, reason: spec.title);
      }
      // And every section that *can* be resized has usable bounds.
      for (final spec in kDashboardWidgetSpecs.values.where((s) => s.resizable)) {
        expect(spec.minHeight, lessThan(spec.maxHeight), reason: spec.title);
        expect(spec.bandHeight, greaterThanOrEqualTo(spec.minHeight),
            reason: spec.title);
        expect(spec.bandHeight, lessThanOrEqualTo(spec.maxHeight),
            reason: spec.title);
      }
    });
  });

  // ── TC-RS-004: persistence, including the v1 layouts already in the wild ──

  group('TC-RS-004 — stored layouts survive the change', () {
    test('a height round-trips', () {
      final layout =
          DashboardLayout.defaults().replace(DashboardSlot(
        id: DashboardWidgetId.trend,
        visible: true,
        span: 4,
        height: 640,
      ));
      final back = DashboardLayout.decode(layout.encode());
      expect(_slotOf(back, DashboardWidgetId.trend).height, 640);
      expect(_slotOf(back, DashboardWidgetId.trend).span, 4);
      expect(back, layout);
    });

    test('an untouched height is omitted rather than written as a number', () {
      // Storing the default as a value would quietly opt the user out of the
      // grow-with-the-window behaviour they never asked to leave.
      final encoded = DashboardLayout.defaults().encode();
      final slots = (jsonDecode(encoded) as Map)['slots'] as List;
      for (final entry in slots) {
        expect((entry as Map).containsKey('height'), isFalse);
      }
    });

    test('a v1 layout keeps the proportions it was saved with', () {
      // v1 counted width in thirds: 1 was a third, 3 was the whole row.
      final raw = jsonEncode({
        'v': 1,
        'slots': [
          {'id': 'trend', 'visible': true, 'span': 1},
          {'id': 'goals', 'visible': true, 'span': 2},
          {'id': 'budget', 'visible': true, 'span': 3},
        ],
      });
      final layout = DashboardLayout.decode(raw);
      // A third of six is two; two thirds is four; the whole row is six.
      expect(_slotOf(layout, DashboardWidgetId.trend).span, 2);
      expect(_slotOf(layout, DashboardWidgetId.goals).span, 4);
      expect(_slotOf(layout, DashboardWidgetId.budget).span, 6);
      // And nothing picked up a height it never had.
      expect(_slotOf(layout, DashboardWidgetId.trend).hasExplicitHeight,
          isFalse);
    });

    test('a v1 layout and its v2 equivalent render identically', () {
      // Only thirds, because that is all v1 could say: a card half a row wide
      // has no v1 spelling, so comparing against today's defaults would
      // compare the upgrade against a layout v1 could never have stored.
      const spans = <DashboardWidgetId, int>{
        DashboardWidgetId.trend: 2,
        DashboardWidgetId.expensesByCategory: 2,
        DashboardWidgetId.recentExpenses: 2,
        DashboardWidgetId.goals: 4,
        DashboardWidgetId.investments: 2,
        DashboardWidgetId.budget: 6,
      };
      // Decoded, not hand-built: decode appends the sections the stored
      // layout never heard of, and both sides have to pick up the same tail.
      final v2 = DashboardLayout.decode(jsonEncode({
        'v': DashboardLayout.formatVersion,
        'slots': [
          for (final e in spans.entries)
            {'id': e.key.key, 'visible': true, 'span': e.value},
        ],
      }));
      final v1 = DashboardLayout.decode(jsonEncode({
        'v': 1,
        'slots': [
          for (final e in spans.entries)
            {'id': e.key.key, 'visible': true, 'span': e.value ~/ 2},
        ],
      }));
      expect(
        v1.bands(columns: 6).map((b) => b.slots.map((s) => s.id).toList()),
        v2.bands(columns: 6).map((b) => b.slots.map((s) => s.id).toList()),
      );
    });

    test('a height outside the bounds is clamped, not rejected', () {
      final spec = kDashboardWidgetSpecs[DashboardWidgetId.trend]!;
      for (final (stored, want) in [
        (10, spec.minHeight),
        (99999, spec.maxHeight),
      ]) {
        final raw = jsonEncode({
          'v': DashboardLayout.formatVersion,
          'slots': [
            {'id': 'trend', 'visible': true, 'span': 2, 'height': stored},
          ],
        });
        expect(
          _slotOf(DashboardLayout.decode(raw), DashboardWidgetId.trend).height,
          want,
          reason: 'stored $stored',
        );
      }
    });

    test('a junk height falls back to the default', () {
      for (final junk in ['tall', null, true, <String>[]]) {
        final raw = jsonEncode({
          'v': DashboardLayout.formatVersion,
          'slots': [
            {'id': 'trend', 'visible': true, 'span': 2, 'height': junk},
          ],
        });
        final slot = _slotOf(DashboardLayout.decode(raw),
            DashboardWidgetId.trend);
        expect(slot.height, isNull, reason: '$junk');
        expect(slot.effectiveHeight, isNotNull, reason: '$junk');
      }
    });

    test('a self-sizing section cannot be given a height', () {
      final raw = jsonEncode({
        'v': DashboardLayout.formatVersion,
        'slots': [
          {'id': 'kpis', 'visible': true, 'span': 6, 'height': 500},
        ],
      });
      final slot = _slotOf(DashboardLayout.decode(raw), DashboardWidgetId.kpis);
      expect(slot.height, isNull);
      expect(slot.effectiveHeight, isNull);
    });
  });

  // ── TC-RS-005: the dashboard honours a set height ─────────────────────────

  group('TC-RS-005 — the page renders the height that was set', () {
    testWidgets('a stretched card gets the height it was given', (tester) async {
      final db = _openTestDb();
      await _seed(db);
      await db.settingsDao.setValue(
        kDashboardLayoutSettingKey,
        _only(
          [DashboardWidgetId.expensesByCategory],
          span: 6,
          height: 700,
        ).encode(),
      );
      await _pumpAndMeasure(tester, db);

      final card = tester.getRect(
        find.byKey(const Key('dashboard-expense-category-list')),
      );
      // The card sits inside the band, so it cannot be taller than it; the
      // band is 700 and the card fills it bar its own padding.
      expect(card.height, greaterThan(500));
      expect(card.height, lessThanOrEqualTo(700));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a shorter height really does shrink the card',
        (tester) async {
      final db = _openTestDb();
      await _seed(db);
      await db.settingsDao.setValue(
        kDashboardLayoutSettingKey,
        _only(
          [DashboardWidgetId.expensesByCategory],
          span: 6,
          height: 280,
        ).encode(),
      );
      await _pumpAndMeasure(tester, db);

      final card = tester.getRect(
        find.byKey(const Key('dashboard-expense-category-list')),
      );
      expect(card.height, lessThanOrEqualTo(280));
      // Shrinking must not overflow: the card scrolls its own rows instead,
      // which is the behaviour the minimum height exists to protect.
      expect(tester.takeException(), isNull);
    });

    testWidgets('a default height still grows with a tall window',
        (tester) async {
      final db = _openTestDb();
      await _seed(db);
      await db.settingsDao.setValue(
        kDashboardLayoutSettingKey,
        _only([DashboardWidgetId.expensesByCategory], span: 6).encode(),
      );
      // 1700 is twice the 850 the default heights were chosen against.
      await _pumpDashboard(tester, db, const Size(1440, 1700));

      final card = tester.getRect(
        find.byKey(const Key('dashboard-expense-category-list')),
      );
      final shipped =
          kDashboardWidgetSpecs[DashboardWidgetId.expensesByCategory]!
              .bandHeight!;
      expect(card.height, greaterThan(shipped));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a set height is used as given, not stretched',
        (tester) async {
      final db = _openTestDb();
      await _seed(db);
      await db.settingsDao.setValue(
        kDashboardLayoutSettingKey,
        _only(
          [DashboardWidgetId.expensesByCategory],
          span: 6,
          height: 500,
        ).encode(),
      );
      // The same tall window that stretches a default height.
      await _pumpDashboard(tester, db, const Size(1440, 1700));

      final card = tester.getRect(
        find.byKey(const Key('dashboard-expense-category-list')),
      );
      expect(card.height, lessThanOrEqualTo(500));
      expect(tester.takeException(), isNull);
    });

    testWidgets('no overflow at any width with a stretched card',
        (tester) async {
      for (final size in const [
        Size(2560, 1300),
        Size(1440, 810),
        Size(1180, 800),
        Size(960, 700),
      ]) {
        final db = _openTestDb();
        await _seed(db);
        await db.settingsDao.setValue(
          kDashboardLayoutSettingKey,
          DashboardLayout([
            for (final s in DashboardLayout.defaults().slots)
              s.spec.resizable ? s.copyWith(height: 820, span: 1) : s,
          ]).encode(),
        );
        await _pumpDashboard(tester, db, size);
        expect(
          tester.takeException(),
          isNull,
          reason: '${size.width.toInt()}x${size.height.toInt()}',
        );
      }
    });
  });

  // ── TC-RS-006: the editor ─────────────────────────────────────────────────

  group('TC-RS-006 — the editor sets width and height', () {
    Future<void> pumpEditor(WidgetTester tester, AppDatabase db) async {
      tester.view.physicalSize = const Size(900, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: const MaterialApp(home: DashboardCustomizeScreen()),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('a resizable section offers both sliders', (tester) async {
      final db = _openTestDb();
      await pumpEditor(tester, db);

      expect(
        find.byKey(Key('customize-width-${DashboardWidgetId.trend.key}')),
        findsOneWidget,
      );
      expect(
        find.byKey(Key('customize-height-${DashboardWidgetId.trend.key}')),
        findsOneWidget,
      );
    });

    testWidgets('a self-sizing section offers neither', (tester) async {
      final db = _openTestDb();
      await pumpEditor(tester, db);

      expect(
        find.byKey(Key('customize-width-${DashboardWidgetId.kpis.key}')),
        findsNothing,
      );
      expect(
        find.byKey(Key('customize-height-${DashboardWidgetId.kpis.key}')),
        findsNothing,
      );
    });

    testWidgets('dragging the height slider saves a height', (tester) async {
      final db = _openTestDb();
      await pumpEditor(tester, db);

      final slider = find.byKey(
        Key('customize-height-${DashboardWidgetId.trend.key}'),
      );
      await tester.drag(slider, const Offset(500, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      final saved = DashboardLayout.decode(
        await db.settingsDao.getValue(kDashboardLayoutSettingKey),
      );
      final slot = _slotOf(saved, DashboardWidgetId.trend);
      expect(slot.hasExplicitHeight, isTrue);
      expect(
        slot.height,
        kDashboardWidgetSpecs[DashboardWidgetId.trend]!.maxHeight,
      );
    });

    testWidgets('the reset button appears only once a height is set',
        (tester) async {
      final db = _openTestDb();
      await pumpEditor(tester, db);

      final reset = find.byKey(
        Key('customize-height-reset-${DashboardWidgetId.trend.key}'),
      );
      expect(reset, findsNothing);

      await tester.drag(
        find.byKey(Key('customize-height-${DashboardWidgetId.trend.key}')),
        const Offset(80, 0),
      );
      await tester.pumpAndSettle();
      expect(reset, findsOneWidget);

      await tester.tap(reset);
      await tester.pumpAndSettle();
      expect(reset, findsNothing);
    });

    testWidgets('a height set earlier shows up in the editor', (tester) async {
      final db = _openTestDb();
      await db.settingsDao.setValue(
        kDashboardLayoutSettingKey,
        DashboardLayout.defaults().replace(DashboardSlot(
          id: DashboardWidgetId.trend,
          visible: true,
          span: 2,
          height: 600,
        )).encode(),
      );
      await pumpEditor(tester, db);

      expect(find.text('600 px'), findsOneWidget);
      expect(
        find.byKey(
          Key('customize-height-reset-${DashboardWidgetId.trend.key}'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('Reset clears hand-set heights too', (tester) async {
      final db = _openTestDb();
      await db.settingsDao.setValue(
        kDashboardLayoutSettingKey,
        DashboardLayout.defaults().replace(DashboardSlot(
          id: DashboardWidgetId.trend,
          visible: true,
          span: 5,
          height: 600,
        )).encode(),
      );
      await pumpEditor(tester, db);

      await tester.tap(find.widgetWithText(TextButton, 'Reset'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      final saved = DashboardLayout.decode(
        await db.settingsDao.getValue(kDashboardLayoutSettingKey),
      );
      expect(saved, DashboardLayout.defaults());
      expect(_slotOf(saved, DashboardWidgetId.trend).height, isNull);
    });
  });

  // ── TC-RS-007: a height that was set reaches the card ─────────────────────

  group('TC-RS-007 — the card fills the height, not just the band', () {
    // The reported symptom: dragging Trend taller only pushed the section
    // below it further down. Six sections carried a band height but rendered
    // at their natural height inside it, so the band grew, the card did not,
    // and the difference showed up as a blank strip between the two.
    //
    // Measured as the gap to whatever comes next, because that is what is
    // actually wrong when it regresses — a card that stops short is only
    // visible as space that belongs to nothing.

    /// Stores [first] and [second] full width at [height] and renders them.
    Future<void> pumpPair(
      WidgetTester tester,
      AppDatabase db,
      DashboardWidgetId first,
      DashboardWidgetId second, {
      double height = 700,
    }) async {
      await _seed(db);
      await db.settingsDao.setValue(
        kDashboardLayoutSettingKey,
        _only([first, second], span: 6, height: height).encode(),
      );
      await _pumpDashboard(tester, db, const Size(1440, 1000));
    }

    testWidgets('a tall Trend leaves no blank strip above the next section',
        (tester) async {
      final db = _openTestDb();
      await pumpPair(
        tester,
        db,
        DashboardWidgetId.trend,
        DashboardWidgetId.investments,
      );

      final card = tester.getRect(
        find.byKey(const Key('dashboard-trend-card')),
      );
      final next = tester.getRect(find.text('Investment portfolio'));

      // The card has to be most of the 700 it was given — before the fix it
      // stayed around 300 whatever the height said.
      expect(card.height, greaterThan(600));
      // 14 is the gap between bands. Anything much past it is dead space.
      expect(next.top - card.bottom, lessThan(30));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a tall Investment portfolio fills its card too',
        (tester) async {
      final db = _openTestDb();
      await pumpPair(
        tester,
        db,
        DashboardWidgetId.investments,
        DashboardWidgetId.trend,
      );

      final card = tester.getRect(
        find.byKey(const Key('dashboard-investment-card')),
      );
      final next = tester.getRect(find.text('Trend'));

      expect(card.height, greaterThan(600));
      expect(next.top - card.bottom, lessThan(30));
      expect(tester.takeException(), isNull);
    });

    testWidgets('Goal progress fills its card too', (tester) async {
      final db = _openTestDb();
      await pumpPair(
        tester,
        db,
        DashboardWidgetId.goals,
        DashboardWidgetId.trend,
      );

      // Nothing is seeded, so this is the empty card — which is the harder
      // case: a section with no content at all still has to fill the height
      // rather than draw a small box with a void under it.
      final card = tester.getRect(
        find.byKey(const Key('dashboard-goals-card')),
      );
      final next = tester.getRect(find.text('Trend'));

      expect(card.height, greaterThan(600));
      expect(next.top - card.bottom, lessThan(30));
      expect(tester.takeException(), isNull);
    });

    testWidgets('Budget overview fills its card too', (tester) async {
      final db = _openTestDb();
      await pumpPair(
        tester,
        db,
        DashboardWidgetId.budget,
        DashboardWidgetId.trend,
        // Budget's ceiling is 760, so 700 is inside it.
        height: 700,
      );

      final card = tester.getRect(
        find.byKey(const Key('dashboard-budget-card')),
      );
      final next = tester.getRect(find.text('Trend'));

      expect(card.height, greaterThan(600));
      expect(next.top - card.bottom, lessThan(30));
      expect(tester.takeException(), isNull);
    });

    test('every resizable section can be handed a bounded height', () {
      // A section that carries a band height but cannot fill one is exactly
      // the defect this group exists for, so the two are pinned as equal.
      for (final spec in kDashboardWidgetSpecs.values) {
        expect(
          spec.fillsHeight,
          spec.resizable,
          reason: '${spec.title}: resizable and fillsHeight must agree',
        );
      }
    });
  });

  // ── TC-RS-008: the portfolio card at every width ──────────────────────────

  group('TC-RS-008 — the portfolio card survives being narrow', () {
    // The card carries three rupiah figures side by side, a donut and a row
    // per instrument. Nine-figure amounts in a card a sixth of the window is
    // the case that breaks, and an overflow here is invisible in release
    // builds — it just paints over whatever is next to it.

    Future<void> pumpAt(WidgetTester tester, Size size, int span) async {
      final db = _openTestDb();
      await _seed(db);
      await _seedInvestments(db);
      await db.settingsDao.setValue(
        kDashboardLayoutSettingKey,
        _only([DashboardWidgetId.investments], span: span).encode(),
      );
      await _pumpDashboard(tester, db, size);
    }

    for (final (label, size, span) in <(String, Size, int)>[
      ('a phone', Size(390, 844), 6),
      ('a sixth of a wide monitor', Size(2560, 1440), 1),
      ('a third of a laptop', Size(1440, 900), 2),
      ('full width', Size(1680, 1050), 6),
    ]) {
      testWidgets('renders at $label without overflowing', (tester) async {
        await pumpAt(tester, size, span);

        expect(find.byKey(const Key('dashboard-investment-card')),
            findsOneWidget);
        // The figures that explain the portfolio value, not just the value.
        expect(find.text('Contributed'), findsOneWidget);
        expect(find.text('Net invested'), findsOneWidget);
        expect(find.text('Earmarked for goals'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('the totals are derived from the instruments shown',
        (tester) async {
      await pumpAt(tester, const Size(1680, 1050), 6);

      // 310 + 180 + 95 + 40 contributed, 24 taken back out. The card used to
      // put a badge from investmentKpisProvider above these — the portfolio
      // as of the period end, which is a different number with the same name.
      expect(find.text('Rp 625.000.000'), findsOneWidget); // contributed
      expect(find.text('Rp 24.000.000'), findsOneWidget); // withdrawn
      expect(find.text('Rp 601.000.000'), findsOneWidget); // net invested
      // 310 of the 601 is tied to a goal.
      expect(find.textContaining('Rp 310.000.000 · 52%'), findsOneWidget);
      expect(
        find.text('Rp 291.000.000 not assigned to a goal'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('the instrument list grows with the card, and scrolls',
        (tester) async {
      final db = _openTestDb();
      await _seed(db);
      await _seedInvestments(db);
      await db.settingsDao.setValue(
        kDashboardLayoutSettingKey,
        _only([DashboardWidgetId.investments], span: 6, height: 820).encode(),
      );
      await _pumpDashboard(tester, db, const Size(1440, 1000));

      final list = tester.getRect(
        find.byKey(const Key('dashboard-investment-list')),
      );
      // The figures and the goal split are pinned; the list takes the rest,
      // so on an 820 card it is the largest part of it.
      expect(list.height, greaterThan(500));
      expect(find.text('Logam Mulia Antam'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  // ── TC-RS-009: resizing from the dashboard itself ─────────────────────────

  group('TC-RS-009 — cards resize by dragging their edges', () {
    // The grips write the same two numbers the editor's sliders do, so what
    // is pinned here is the wiring: that they are not reachable without a
    // pointer over the card, that a drag lands on the stored layout, and that
    // the height drag takes the whole row, which is the one place the gesture
    // and the model do not map one to one.

    /// Puts a mouse over [title]'s card, which is what builds the grips.
    Future<void> hover(WidgetTester tester, String title) async {
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text(title)));
      await tester.pumpAndSettle();
    }

    Future<DashboardLayout> storedLayout(AppDatabase db) async =>
        DashboardLayout.decode(
          await db.settingsDao.getValue(kDashboardLayoutSettingKey),
        );

    testWidgets('the grips do not exist until a pointer is over the card',
        (tester) async {
      final db = _openTestDb();
      await _seed(db);
      await db.settingsDao.setValue(
        kDashboardLayoutSettingKey,
        _only([DashboardWidgetId.trend], span: 2).encode(),
      );
      await _pumpAndMeasure(tester, db);

      // Not merely invisible: an always-present drag target along the bottom
      // edge would swallow the vertical drag that scrolls the page, and a
      // touch screen never sends the hover that would create one.
      expect(find.byKey(const Key('resize-width-trend')), findsNothing);
      expect(find.byKey(const Key('resize-height-trend')), findsNothing);

      await hover(tester, 'Trend');
      expect(find.byKey(const Key('resize-width-trend')), findsOneWidget);
      expect(find.byKey(const Key('resize-height-trend')), findsOneWidget);
      expect(find.byKey(const Key('resize-corner-trend')), findsOneWidget);
    });

    testWidgets('dragging the right edge widens the card by whole columns',
        (tester) async {
      final db = _openTestDb();
      await _seed(db);
      await db.settingsDao.setValue(
        kDashboardLayoutSettingKey,
        _only([DashboardWidgetId.trend], span: 2).encode(),
      );
      await _pumpAndMeasure(tester, db);
      await hover(tester, 'Trend');

      // At 1440 a column is (1440 - 48 padding - 70 gaps) / 6 = 220.3, and a
      // column costs its own width plus the gap that follows it.
      const step = (1440 - 48 - 14 * 5) / 6 + 14;
      await tester.drag(
        find.byKey(const Key('resize-width-trend')),
        const Offset(step * 2, 0),
      );
      await tester.pumpAndSettle();

      expect(_slotOf(await storedLayout(db), DashboardWidgetId.trend).span, 4);
    });

    testWidgets('a drag cannot take a card below what this window can show',
        (tester) async {
      final db = _openTestDb();
      await _seed(db);
      await db.settingsDao.setValue(
        kDashboardLayoutSettingKey,
        _only([DashboardWidgetId.trend], span: 4).encode(),
      );
      await _pumpAndMeasure(tester, db);
      await hover(tester, 'Trend');

      // Dragging is direct manipulation, so it offers the widths this window
      // can actually render: at 1440 a column is 220 and the 360 minimum card
      // needs two of them. The editor's slider still reaches a sixth, for
      // setting a width meant for a wider monitor.
      await tester.drag(
        find.byKey(const Key('resize-width-trend')),
        const Offset(-2000, 0),
      );
      await tester.pumpAndSettle();

      expect(_slotOf(await storedLayout(db), DashboardWidgetId.trend).span, 2);
    });

    testWidgets('dragging the bottom edge sets the height of the whole row',
        (tester) async {
      final db = _openTestDb();
      await _seed(db);
      await db.settingsDao.setValue(
        kDashboardLayoutSettingKey,
        _only(
          [DashboardWidgetId.trend, DashboardWidgetId.goals],
          span: 3,
        ).encode(),
      );
      await _pumpAndMeasure(tester, db);
      await hover(tester, 'Trend');

      await tester.drag(
        find.byKey(const Key('resize-height-trend')),
        const Offset(0, 120),
      );
      await tester.pumpAndSettle();

      final saved = await storedLayout(db);
      final trend = _slotOf(saved, DashboardWidgetId.trend).height;
      final goals = _slotOf(saved, DashboardWidgetId.goals).height;

      // Cards in a band are stretched to a common height, so a drag that set
      // only the dragged card's height would do nothing unless that card
      // happened to be the tallest — the row is the unit, and both members
      // get the new height.
      expect(trend, isNotNull);
      expect(goals, trend);
      // Snapped to the same 20px step the editor's slider uses.
      expect(trend! % DashboardLayout.heightStep, 0);
      // Started from what was on screen, not from the stored default.
      expect(trend, greaterThan(500));
    });

    testWidgets('a height drag stops at the section floor', (tester) async {
      final db = _openTestDb();
      await _seed(db);
      await db.settingsDao.setValue(
        kDashboardLayoutSettingKey,
        _only([DashboardWidgetId.trend], span: 6).encode(),
      );
      await _pumpAndMeasure(tester, db);
      await hover(tester, 'Trend');

      await tester.drag(
        find.byKey(const Key('resize-height-trend')),
        const Offset(0, -3000),
      );
      await tester.pumpAndSettle();

      expect(
        _slotOf(await storedLayout(db), DashboardWidgetId.trend).height,
        kDashboardWidgetSpecs[DashboardWidgetId.trend]!.minHeight,
      );
    });

    testWidgets('the corner changes both at once', (tester) async {
      final db = _openTestDb();
      await _seed(db);
      await db.settingsDao.setValue(
        kDashboardLayoutSettingKey,
        _only([DashboardWidgetId.trend], span: 2).encode(),
      );
      await _pumpAndMeasure(tester, db);
      await hover(tester, 'Trend');

      const step = (1440 - 48 - 14 * 5) / 6 + 14;
      await tester.drag(
        find.byKey(const Key('resize-corner-trend')),
        const Offset(step, 80),
      );
      await tester.pumpAndSettle();

      final slot = _slotOf(await storedLayout(db), DashboardWidgetId.trend);
      expect(slot.span, 3);
      expect(slot.height, isNotNull);
    });

    testWidgets('the preview is handed back to the stored layout on release',
        (tester) async {
      final db = _openTestDb();
      await _seed(db);
      await db.settingsDao.setValue(
        kDashboardLayoutSettingKey,
        _only([DashboardWidgetId.trend], span: 2).encode(),
      );
      final container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );
      addTearDown(container.dispose);
      tester.view.physicalSize = const Size(1440, 810);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: DashboardScreen()),
        ),
      );
      await tester.pumpAndSettle();
      await hover(tester, 'Trend');

      const step = (1440 - 48 - 14 * 5) / 6 + 14;
      await tester.drag(
        find.byKey(const Key('resize-width-trend')),
        const Offset(step, 0),
      );
      await tester.pumpAndSettle();

      // A drag still in flight must not be what the rest of the app reads,
      // and must not outlive the gesture that made it.
      expect(container.read(dashboardLayoutDragProvider), isNull);
      expect(
        _slotOf(await storedLayout(db), DashboardWidgetId.trend).span,
        3,
      );
    });
  });
}

/// Pumps at a laptop size and settles. Separate from [_pumpDashboard] only to
/// keep the common case short at the call sites above.
Future<void> _pumpAndMeasure(WidgetTester tester, AppDatabase db) =>
    _pumpDashboard(tester, db, const Size(1440, 810));
