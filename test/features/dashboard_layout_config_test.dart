// Configurable dashboard: the arrangement model and its persistence.
// Run with: flutter test test/features/dashboard_layout_config_test.dart

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:finlife/features/dashboard/dashboard_layout.dart';

DashboardSlot _slotOf(DashboardLayout l, DashboardWidgetId id) =>
    l.slots.firstWhere((s) => s.id == id);

void main() {
  // ── TC-DC-001: defaults ───────────────────────────────────────────────────

  group('TC-DC-001 — the default arrangement', () {
    test('covers every section exactly once', () {
      final layout = DashboardLayout.defaults();
      expect(layout.slots.length, DashboardWidgetId.values.length);
      expect(
        layout.slots.map((s) => s.id).toSet().length,
        DashboardWidgetId.values.length,
      );
    });

    test('every section has a spec', () {
      for (final id in DashboardWidgetId.values) {
        expect(kDashboardWidgetSpecs[id], isNotNull, reason: '${id.key}');
      }
    });

    test('sections without a band height are locked to full width', () {
      for (final spec in kDashboardWidgetSpecs.values) {
        if (spec.bandHeight == null) {
          expect(spec.spanLocked, isTrue, reason: spec.title);
          expect(spec.defaultSpan, DashboardLayout.maxSpan, reason: spec.title);
        }
      }
    });

    test('only sections that can fill a height declare fillsHeight', () {
      for (final spec in kDashboardWidgetSpecs.values) {
        if (spec.fillsHeight) {
          expect(spec.bandHeight, isNotNull, reason: spec.title);
        }
      }
    });
  });

  // ── TC-DC-002: round trip ─────────────────────────────────────────────────

  group('TC-DC-002 — the arrangement survives a round trip', () {
    test('encode then decode gives back the same layout', () {
      final layout = DashboardLayout.defaults()
          .reorder(0, 4)
          .replace(
            _slotOf(DashboardLayout.defaults(), DashboardWidgetId.goals)
                .copyWith(visible: false),
          );
      expect(DashboardLayout.decode(layout.encode()), layout);
    });

    test('a reordered layout keeps its order', () {
      final moved = DashboardLayout.defaults().reorder(0, 3);
      final back = DashboardLayout.decode(moved.encode());
      expect(
        back.slots.map((s) => s.id).toList(),
        moved.slots.map((s) => s.id).toList(),
      );
    });

    test('defaults are reported as default', () {
      expect(DashboardLayout.defaults().isDefault, isTrue);
      expect(DashboardLayout.defaults().reorder(0, 3).isDefault, isFalse);
    });
  });

  // ── TC-DC-003: decoding anything ──────────────────────────────────────────

  group('TC-DC-003 — a stored layout is never allowed to break the page', () {
    test('null and empty fall back to the defaults', () {
      expect(DashboardLayout.decode(null), DashboardLayout.defaults());
      expect(DashboardLayout.decode('   '), DashboardLayout.defaults());
    });

    test('malformed JSON falls back to the defaults', () {
      expect(DashboardLayout.decode('{not json'), DashboardLayout.defaults());
      expect(DashboardLayout.decode('[]'), DashboardLayout.defaults());
      expect(DashboardLayout.decode('{"v":1}'), DashboardLayout.defaults());
      expect(DashboardLayout.decode('{"v":2}'), DashboardLayout.defaults());
    });

    test('an unknown section id is dropped', () {
      final raw = jsonEncode({
        'v': DashboardLayout.formatVersion,
        'slots': [
          {'id': 'something_removed', 'visible': true, 'span': 1},
          {'id': 'trend', 'visible': true, 'span': 2},
        ],
      });
      final layout = DashboardLayout.decode(raw);
      expect(layout.slots.length, DashboardWidgetId.values.length);
      expect(layout.slots.first.id, DashboardWidgetId.trend);
      expect(layout.slots.first.span, 2);
    });

    test('a section the stored layout never heard of is appended', () {
      // Exactly what happens the first time a new section ships.
      final raw = jsonEncode({
        'v': DashboardLayout.formatVersion,
        'slots': [
          {'id': 'trend', 'visible': true, 'span': 1},
        ],
      });
      final layout = DashboardLayout.decode(raw);
      expect(layout.slots.length, DashboardWidgetId.values.length);
      expect(layout.slots.first.id, DashboardWidgetId.trend);
      for (final id in DashboardWidgetId.values) {
        expect(layout.slots.any((s) => s.id == id), isTrue, reason: id.key);
      }
    });

    test('a duplicated id is kept once', () {
      final raw = jsonEncode({
        'v': DashboardLayout.formatVersion,
        'slots': [
          {'id': 'trend', 'visible': true, 'span': 1},
          {'id': 'trend', 'visible': false, 'span': 3},
        ],
      });
      final layout = DashboardLayout.decode(raw);
      expect(layout.slots.where((s) => s.id == DashboardWidgetId.trend).length, 1);
      expect(_slotOf(layout, DashboardWidgetId.trend).visible, isTrue);
    });

    test('a nonsense span is clamped, and junk types use the default', () {
      final raw = jsonEncode({
        'v': DashboardLayout.formatVersion,
        'slots': [
          {'id': 'trend', 'visible': true, 'span': 99},
          {'id': 'goals', 'visible': 'yes', 'span': 'wide'},
        ],
      });
      final layout = DashboardLayout.decode(raw);
      expect(_slotOf(layout, DashboardWidgetId.trend).span,
          DashboardLayout.maxSpan);
      final goals = _slotOf(layout, DashboardWidgetId.goals);
      expect(goals.span, kDashboardWidgetSpecs[DashboardWidgetId.goals]!.defaultSpan);
      expect(goals.visible,
          kDashboardWidgetSpecs[DashboardWidgetId.goals]!.defaultVisible);
    });

    test('a locked section stays full width whatever was stored', () {
      final raw = jsonEncode({
        'v': DashboardLayout.formatVersion,
        'slots': [
          {'id': 'kpis', 'visible': true, 'span': 1},
        ],
      });
      expect(
        _slotOf(DashboardLayout.decode(raw), DashboardWidgetId.kpis).span,
        DashboardLayout.maxSpan,
      );
    });
  });

  // ── TC-DC-004: reordering ─────────────────────────────────────────────────

  group('TC-DC-004 — reorder matches ReorderableListView indexing', () {
    test('moving a row down lands where it was dropped', () {
      final layout = DashboardLayout.defaults();
      final first = layout.slots.first.id;
      // ReorderableListView reports newIndex before the row is lifted out.
      final moved = layout.reorder(0, 3);
      expect(moved.slots[2].id, first);
      expect(moved.slots.length, layout.slots.length);
    });

    test('moving a row up lands where it was dropped', () {
      final layout = DashboardLayout.defaults();
      final fourth = layout.slots[3].id;
      final moved = layout.reorder(3, 0);
      expect(moved.slots.first.id, fourth);
    });

    test('reordering never loses or duplicates a section', () {
      var layout = DashboardLayout.defaults();
      for (final (from, to) in [(0, 5), (8, 1), (3, 3), (2, 9)]) {
        layout = layout.reorder(from, to);
      }
      expect(layout.slots.length, DashboardWidgetId.values.length);
      expect(layout.slots.map((s) => s.id).toSet().length,
          DashboardWidgetId.values.length);
    });
  });

  // ── TC-DC-005: packing into bands ─────────────────────────────────────────

  group('TC-DC-005 — sections pack into bands', () {
    test('three small sections share one band at three columns', () {
      final layout = DashboardLayout([
        for (final id in [
          DashboardWidgetId.trend,
          DashboardWidgetId.goals,
          DashboardWidgetId.investments,
        ])
          DashboardSlot(id: id, visible: true, span: 1),
      ]);
      final bands = layout.bands(columns: 3);
      expect(bands.length, 1);
      expect(bands.single.slots.length, 3);
    });

    test('the same three take two bands at two columns', () {
      final layout = DashboardLayout([
        for (final id in [
          DashboardWidgetId.trend,
          DashboardWidgetId.goals,
          DashboardWidgetId.investments,
        ])
          DashboardSlot(id: id, visible: true, span: 1),
      ]);
      final bands = layout.bands(columns: 2);
      expect(bands.length, 2);
      expect(bands.first.slots.length, 2);
      expect(bands.last.slots.length, 1);
    });

    test('a section too wide for the rest of the row starts a new band', () {
      final layout = DashboardLayout([
        DashboardSlot(id: DashboardWidgetId.trend, visible: true, span: 2),
        DashboardSlot(id: DashboardWidgetId.goals, visible: true, span: 2),
      ]);
      final bands = layout.bands(columns: 3);
      expect(bands.length, 2);
      expect(bands.first.slots.single.id, DashboardWidgetId.trend);
    });

    test('a locked section always gets a band to itself, with no height', () {
      final layout = DashboardLayout([
        DashboardSlot(id: DashboardWidgetId.trend, visible: true, span: 1),
        DashboardSlot(id: DashboardWidgetId.kpis, visible: true, span: 3),
        DashboardSlot(id: DashboardWidgetId.goals, visible: true, span: 1),
      ]);
      final bands = layout.bands(columns: 3);
      expect(bands.length, 3);
      expect(bands[1].slots.single.id, DashboardWidgetId.kpis);
      expect(bands[1].height, isNull);
      expect(bands[0].height, isNotNull);
    });

    test('a band is as tall as its tallest member', () {
      final layout = DashboardLayout([
        // trend asks 470, recentExpenses 440.
        DashboardSlot(id: DashboardWidgetId.trend, visible: true, span: 1),
        DashboardSlot(
            id: DashboardWidgetId.recentExpenses, visible: true, span: 1),
      ]);
      final band = layout.bands(columns: 3).single;
      expect(
        band.height,
        kDashboardWidgetSpecs[DashboardWidgetId.trend]!.bandHeight,
      );
    });

    test('hidden sections never reach a band', () {
      final layout = DashboardLayout([
        DashboardSlot(id: DashboardWidgetId.trend, visible: false, span: 1),
        DashboardSlot(id: DashboardWidgetId.goals, visible: true, span: 1),
      ]);
      final bands = layout.bands(columns: 3);
      expect(bands.single.slots.single.id, DashboardWidgetId.goals);
    });

    test('hiding everything produces no bands at all', () {
      final layout = DashboardLayout([
        for (final slot in DashboardLayout.defaults().slots)
          slot.copyWith(visible: false),
      ]);
      expect(layout.bands(columns: 3), isEmpty);
      expect(layout.visibleSlots, isEmpty);
    });

    test('a full-width section is never split across bands', () {
      final layout = DashboardLayout([
        DashboardSlot(id: DashboardWidgetId.budget, visible: true, span: 3),
      ]);
      expect(DashboardLayout.costOf(layout.slots.single, 2), 2);
      expect(DashboardLayout.costOf(layout.slots.single, 3), 3);
      expect(layout.bands(columns: 2).single.slots.length, 1);
    });

    test('the default arrangement packs without stranding a section', () {
      for (final columns in [2, 3]) {
        final bands = DashboardLayout.defaults().bands(columns: columns);
        final packed = bands.expand((b) => b.slots).map((s) => s.id).toList();
        expect(
          packed.toSet(),
          DashboardLayout.defaults().visibleSlots.map((s) => s.id).toSet(),
          reason: '$columns columns',
        );
        for (final band in bands) {
          if (band.height == null) continue;
          final used = band.slots
              .fold<int>(0, (a, s) => a + DashboardLayout.costOf(s, columns));
          expect(used, lessThanOrEqualTo(columns), reason: '$columns columns');
        }
      }
    });
  });
}
