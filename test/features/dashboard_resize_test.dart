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
      for (final id in [DashboardWidgetId.kpis, DashboardWidgetId.allocation]) {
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
      final v1 = DashboardLayout.decode(jsonEncode({
        'v': 1,
        'slots': [
          for (final s in DashboardLayout.defaults().slots)
            {'id': s.id.key, 'visible': s.visible, 'span': s.span ~/ 2},
        ],
      }));
      expect(
        v1.bands(columns: 6).map((b) => b.slots.map((s) => s.id).toList()),
        DashboardLayout.defaults()
            .bands(columns: 6)
            .map((b) => b.slots.map((s) => s.id).toList()),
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
}

/// Pumps at a laptop size and settles. Separate from [_pumpDashboard] only to
/// keep the common case short at the call sites above.
Future<void> _pumpAndMeasure(WidgetTester tester, AppDatabase db) =>
    _pumpDashboard(tester, db, const Size(1440, 810));
