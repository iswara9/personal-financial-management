// The dashboard customize screen and the arrangement it saves.
// Run with: flutter test test/features/dashboard_customize_test.dart

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finlife/core/database/app_database.dart';
import 'package:finlife/features/dashboard/dashboard_customize_screen.dart';
import 'package:finlife/features/dashboard/dashboard_layout.dart';
import 'package:finlife/features/dashboard/dashboard_layout_providers.dart';
import 'package:finlife/providers/database_provider.dart';

AppDatabase _openTestDb() => AppDatabase.forTesting(NativeDatabase.memory());

Widget _app(AppDatabase db) => ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: const MaterialApp(home: DashboardCustomizeScreen()),
    );

/// The editor on a desktop platform.
///
/// The platform matters: ReorderableListView only adds its own drag handle
/// when Theme.of(context).platform is linux, windows or macOS, and a widget
/// test defaults to android — so a test for that handle passes for the wrong
/// reason unless it says which platform it is.
Widget _desktopApp(AppDatabase db) => ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: MaterialApp(
        theme: ThemeData(platform: TargetPlatform.macOS),
        home: const DashboardCustomizeScreen(),
      ),
    );

/// The [Card] standing for [id], scrolled into view first.
///
/// The editor is a `ReorderableListView.builder`, so rows below the viewport
/// are not built at all and no finder will see them. The rows are also taller
/// than they once were — each resizable section now carries a width and a
/// height slider — so fewer fit on the 800x600 test surface than when these
/// tests were written.
Future<Finder> _revealRow(WidgetTester tester, DashboardWidgetId id) async {
  final title = find.text(kDashboardWidgetSpecs[id]!.title);
  if (title.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      title,
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }
  await tester.ensureVisible(title);
  await tester.pumpAndSettle();
  return find.ancestor(of: title, matching: find.byType(Card));
}

Future<ProviderContainer> _container(AppDatabase db) async {
  final c = ProviderContainer(
    overrides: [databaseProvider.overrideWithValue(db)],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  // ── TC-DX-001: persistence through the provider ───────────────────────────

  group('TC-DX-001 — the arrangement is stored in settings', () {
    test('an unseen database starts on the defaults', () async {
      final db = _openTestDb();
      final c = await _container(db);
      final layout = await c.read(dashboardLayoutProvider.future);
      expect(layout, DashboardLayout.defaults());
    });

    test('saving writes to settings and reads back identically', () async {
      final db = _openTestDb();
      final c = await _container(db);
      await c.read(dashboardLayoutProvider.future);

      final moved = DashboardLayout.defaults().reorder(2, 6).replace(
            DashboardLayout.defaults()
                .slots
                .firstWhere((s) => s.id == DashboardWidgetId.topExpenses)
                .copyWith(visible: false, span: 2),
          );
      await c.read(dashboardLayoutProvider.notifier).save(moved);

      final raw = await db.settingsDao.getValue(kDashboardLayoutSettingKey);
      expect(raw, isNotNull);
      expect(DashboardLayout.decode(raw), moved);

      // And a fresh container sees it, which is what a restart looks like.
      final c2 = await _container(db);
      expect(await c2.read(dashboardLayoutProvider.future), moved);
    });

    test('state is published before the write completes', () async {
      final db = _openTestDb();
      final c = await _container(db);
      await c.read(dashboardLayoutProvider.future);

      final moved = DashboardLayout.defaults().reorder(0, 4);
      final pending = c.read(dashboardLayoutProvider.notifier).save(moved);
      // No await yet: the dashboard must already be able to render the new
      // arrangement.
      expect(c.read(dashboardLayoutProvider).value, moved);
      await pending;
    });

    test('reset puts the defaults back', () async {
      final db = _openTestDb();
      final c = await _container(db);
      await c.read(dashboardLayoutProvider.future);

      await c
          .read(dashboardLayoutProvider.notifier)
          .save(DashboardLayout.defaults().reorder(1, 5));
      await c.read(dashboardLayoutProvider.notifier).resetToDefaults();

      expect(c.read(dashboardLayoutProvider).value, DashboardLayout.defaults());
      expect(
        DashboardLayout.decode(
          await db.settingsDao.getValue(kDashboardLayoutSettingKey),
        ),
        DashboardLayout.defaults(),
      );
    });

    test('a corrupt stored value does not break the dashboard', () async {
      final db = _openTestDb();
      await db.settingsDao.setValue(kDashboardLayoutSettingKey, 'not json');
      final c = await _container(db);
      expect(
        await c.read(dashboardLayoutProvider.future),
        DashboardLayout.defaults(),
      );
    });
  });

  // ── TC-DX-002: the editor ─────────────────────────────────────────────────

  group('TC-DX-002 — the customize screen', () {
    testWidgets('lists every section with a drag handle', (tester) async {
      final db = _openTestDb();
      // Tall enough that the lazy list builds every row at once.
      tester.view.physicalSize = const Size(900, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(_app(db));
      await tester.pumpAndSettle();

      for (final spec in kDashboardWidgetSpecs.values) {
        expect(find.text(spec.title), findsOneWidget, reason: spec.title);
      }
      expect(
        find.byIcon(Icons.drag_indicator),
        findsNWidgets(DashboardWidgetId.values.length),
      );
    });

    testWidgets('Save is disabled until something changes', (tester) async {
      final db = _openTestDb();
      await tester.pumpWidget(_app(db));
      await tester.pumpAndSettle();

      final save = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Save'),
      );
      expect(save.onPressed, isNull);
    });

    testWidgets('switching a section off and saving persists it',
        (tester) async {
      final db = _openTestDb();
      await tester.pumpWidget(_app(db));
      await tester.pumpAndSettle();

      // The goal progress row's switch.
      final row = await _revealRow(tester, DashboardWidgetId.goals);
      await tester.tap(
        find.descendant(of: row, matching: find.byType(Switch)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      final saved = DashboardLayout.decode(
        await db.settingsDao.getValue(kDashboardLayoutSettingKey),
      );
      expect(
        saved.slots.firstWhere((s) => s.id == DashboardWidgetId.goals).visible,
        isFalse,
      );
      // Nothing else moved.
      expect(
        saved.slots.map((s) => s.id).toList(),
        DashboardLayout.defaults().slots.map((s) => s.id).toList(),
      );
    });

    testWidgets('the width control is hidden for a full-width-only section',
        (tester) async {
      final db = _openTestDb();
      await tester.pumpWidget(_app(db));
      await tester.pumpAndSettle();

      Finder rowFor(DashboardWidgetId id) => find.ancestor(
            of: find.text(kDashboardWidgetSpecs[id]!.title),
            matching: find.byType(Card),
          );

      // The KPI strip sizes itself, so it cannot be narrowed.
      expect(
        find.descendant(
          of: rowFor(DashboardWidgetId.kpis),
          matching: find.byType(Slider),
        ),
        findsNothing,
      );
      // Two: width and height.
      expect(
        find.descendant(
          of: rowFor(DashboardWidgetId.trend),
          matching: find.byType(Slider),
        ),
        findsNWidgets(2),
      );
    });

    testWidgets('a hidden section loses its width control', (tester) async {
      final db = _openTestDb();
      await tester.pumpWidget(_app(db));
      await tester.pumpAndSettle();

      final row = find.ancestor(
        of: find.text(kDashboardWidgetSpecs[DashboardWidgetId.trend]!.title),
        matching: find.byType(Card),
      );
      expect(
        find.descendant(of: row, matching: find.byType(Slider)),
        findsNWidgets(2),
      );

      await tester.tap(find.descendant(of: row, matching: find.byType(Switch)));
      await tester.pumpAndSettle();

      expect(
        find.descendant(of: row, matching: find.byType(Slider)),
        findsNothing,
      );
    });

    testWidgets('changing a width and saving persists it', (tester) async {
      final db = _openTestDb();
      await tester.pumpWidget(_app(db));
      await tester.pumpAndSettle();

      // Drag the width slider all the way right: full width.
      final slider = find.byKey(
        Key('customize-width-${DashboardWidgetId.trend.key}'),
      );
      await tester.drag(slider, const Offset(500, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      final saved = DashboardLayout.decode(
        await db.settingsDao.getValue(kDashboardLayoutSettingKey),
      );
      expect(
        saved.slots.firstWhere((s) => s.id == DashboardWidgetId.trend).span,
        DashboardLayout.maxSpan,
      );
    });

    testWidgets('Reset restores the defaults in the draft', (tester) async {
      final db = _openTestDb();
      await db.settingsDao.setValue(
        kDashboardLayoutSettingKey,
        DashboardLayout.defaults().reorder(0, 5).encode(),
      );
      await tester.pumpWidget(_app(db));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(TextButton, 'Reset'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(
        DashboardLayout.decode(
          await db.settingsDao.getValue(kDashboardLayoutSettingKey),
        ),
        DashboardLayout.defaults(),
      );
    });

    testWidgets('closing without saving discards the edit', (tester) async {
      final db = _openTestDb();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const DashboardCustomizeScreen(),
                    ),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      final row = await _revealRow(tester, DashboardWidgetId.goals);
      await tester.tap(find.descendant(of: row, matching: find.byType(Switch)));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      expect(
        await db.settingsDao.getValue(kDashboardLayoutSettingKey),
        isNull,
      );
    });
  });

  // ── TC-DX-004: one drag handle per row ────────────────────────────────────

  group('TC-DX-004 — a row carries exactly one drag handle', () {
    // Each row builds its own handle, the six-dot Icons.drag_indicator on the
    // left. ReorderableListView.buildDefaultDragHandles defaults to true and,
    // on a desktop platform, stacks a second one — a bare Icons.drag_handle —
    // over the row at Align(centerEnd). On these rows, which are tall enough
    // to hold a switch and two sliders, that landed just below the switch
    // with nothing beside it to say what it was: a floating equals sign.

    testWidgets('Flutter does not add its own handle on a desktop platform',
        (tester) async {
      final db = _openTestDb();
      addTearDown(db.close);
      await tester.pumpWidget(_desktopApp(db));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.drag_handle), findsNothing);
    });

    testWidgets('every visible row has one handle, on the left',
        (tester) async {
      final db = _openTestDb();
      addTearDown(db.close);
      await tester.pumpWidget(_desktopApp(db));
      await tester.pumpAndSettle();

      final handles = find.byIcon(Icons.drag_indicator);
      expect(handles, findsWidgets);

      // The list is lazy, so this counts the rows that were actually built.
      final rows = find.byType(Card);
      expect(
        handles.evaluate().length,
        rows.evaluate().length,
        reason: 'one handle per built row, no more and no fewer',
      );

      // On the left of its row, not floating at the trailing edge.
      for (final handle in handles.evaluate()) {
        final handleRect = tester.getRect(find.byWidget(handle.widget));
        final row = find.ancestor(
          of: find.byWidget(handle.widget),
          matching: find.byType(Card),
        );
        final rowRect = tester.getRect(row.first);
        expect(
          handleRect.center.dx - rowRect.left,
          lessThan(rowRect.width / 2),
        );
      }
    });

    testWidgets('dragging still starts from that one handle', (tester) async {
      final db = _openTestDb();
      addTearDown(db.close);
      await tester.pumpWidget(_desktopApp(db));
      await tester.pumpAndSettle();

      // Turning the default handles off also turns off
      // long-press-anywhere-to-drag, so the explicit one has to work.
      final first = find.byIcon(Icons.drag_indicator).first;
      final drag = await tester.startGesture(tester.getCenter(first));
      // ReorderableDragStartListener starts on pointer down, so there is no
      // long press to wait out — one frame is enough for it to take.
      await tester.pump(const Duration(milliseconds: 50));
      await drag.moveBy(const Offset(0, 120));
      await tester.pump();
      await drag.up();
      await tester.pumpAndSettle();

      // The order changed, which is only possible if the drag was accepted.
      final titles = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data)
          .whereType<String>()
          .toList();
      expect(
        titles.indexOf(kDashboardWidgetSpecs[DashboardWidgetId.kpis]!.title),
        greaterThan(0),
      );
    });
  });
}
