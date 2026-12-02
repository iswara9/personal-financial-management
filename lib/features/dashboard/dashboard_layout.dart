import 'dart:convert';

import 'package:flutter/material.dart';

/// Identity of one dashboard section.
///
/// [key] is what gets persisted, so it is deliberately independent of the Dart
/// name: renaming an enum value must never orphan a layout a user has already
/// saved. Add new values freely — [DashboardLayout.decode] appends anything a
/// stored layout has not heard of yet, so a new section shows up for existing
/// users instead of silently never appearing.
enum DashboardWidgetId {
  kpis('kpis'),
  allocation('allocation'),
  trend('trend'),
  expensesByCategory('expenses_by_category'),
  goals('goals'),
  recentExpenses('recent_expenses'),
  topExpenses('top_expenses'),
  investments('investments'),
  budget('budget');

  const DashboardWidgetId(this.key);

  final String key;

  static DashboardWidgetId? fromKey(String key) {
    for (final id in DashboardWidgetId.values) {
      if (id.key == key) return id;
    }
    return null;
  }
}

/// What a section is, and how it behaves in a column layout.
///
/// [bandHeight] is the one that drives the rest. A section with a height can
/// stand beside others in a band and will be given exactly that much room; a
/// section without one sizes itself to its content, which only works across
/// the full width — so those are pinned to full width and their span cannot be
/// changed. That is why the KPI strip and the allocation bar have no width
/// control while every card below them does.
class DashboardWidgetSpec {
  final DashboardWidgetId id;
  final String title;
  final String description;
  final IconData icon;

  /// Columns out of [DashboardLayout.maxSpan] this section takes by default.
  final int defaultSpan;

  final bool defaultVisible;

  /// Height of the band this section sits in, or null for "natural height,
  /// full width only".
  final double? bandHeight;

  /// True when the section can be handed a bounded height and fill it itself
  /// (keeping its header pinned and scrolling only its rows). The ones that
  /// cannot get wrapped in a scroll view instead.
  final bool fillsHeight;

  const DashboardWidgetSpec({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.defaultSpan,
    this.defaultVisible = true,
    this.bandHeight,
    this.fillsHeight = false,
  });

  /// Sections without a band height cannot be narrowed.
  bool get spanLocked => bandHeight == null;
}

const kDashboardWidgetSpecs = <DashboardWidgetId, DashboardWidgetSpec>{
  DashboardWidgetId.kpis: DashboardWidgetSpec(
    id: DashboardWidgetId.kpis,
    title: 'Headline figures',
    description: 'Income, expenses, savings, investments, net worth',
    icon: Icons.speed_outlined,
    defaultSpan: 3,
  ),
  DashboardWidgetId.allocation: DashboardWidgetSpec(
    id: DashboardWidgetId.allocation,
    title: 'Needs · Wants · Invest',
    description: 'How this period\'s spending split across the three buckets',
    icon: Icons.pie_chart_outline,
    defaultSpan: 3,
  ),
  DashboardWidgetId.trend: DashboardWidgetSpec(
    id: DashboardWidgetId.trend,
    title: 'Trend',
    description: 'Cash flow or net worth over time',
    icon: Icons.show_chart,
    defaultSpan: 1,
    bandHeight: 470,
  ),
  DashboardWidgetId.expensesByCategory: DashboardWidgetSpec(
    id: DashboardWidgetId.expensesByCategory,
    title: 'Expenses by category',
    description: 'Where the money went, largest first',
    icon: Icons.donut_small_outlined,
    defaultSpan: 1,
    bandHeight: 470,
    fillsHeight: true,
  ),
  DashboardWidgetId.goals: DashboardWidgetSpec(
    id: DashboardWidgetId.goals,
    title: 'Goal progress',
    description: 'How far along each savings goal is',
    icon: Icons.flag_outlined,
    defaultSpan: 1,
    bandHeight: 470,
  ),
  DashboardWidgetId.recentExpenses: DashboardWidgetSpec(
    id: DashboardWidgetId.recentExpenses,
    title: 'Recent expenses',
    description: 'The latest transactions in this period',
    icon: Icons.receipt_long_outlined,
    defaultSpan: 1,
    bandHeight: 440,
    fillsHeight: true,
  ),
  DashboardWidgetId.topExpenses: DashboardWidgetSpec(
    id: DashboardWidgetId.topExpenses,
    title: 'Top 10 expenses',
    description: 'The biggest single transactions',
    icon: Icons.trending_up,
    defaultSpan: 1,
    bandHeight: 440,
    fillsHeight: true,
  ),
  DashboardWidgetId.investments: DashboardWidgetSpec(
    id: DashboardWidgetId.investments,
    title: 'Investment portfolio',
    description: 'Portfolio value split by instrument',
    icon: Icons.account_balance_outlined,
    defaultSpan: 1,
    bandHeight: 440,
  ),
  DashboardWidgetId.budget: DashboardWidgetSpec(
    id: DashboardWidgetId.budget,
    title: 'Budget overview',
    description: 'Spend against the budgets you set',
    icon: Icons.account_balance_wallet_outlined,
    defaultSpan: 3,
    bandHeight: 340,
  ),
};

/// One section as the user has arranged it.
class DashboardSlot {
  final DashboardWidgetId id;
  final bool visible;

  /// 1..[DashboardLayout.maxSpan]. Ignored for sections whose span is locked.
  final int span;

  const DashboardSlot({
    required this.id,
    required this.visible,
    required this.span,
  });

  DashboardWidgetSpec get spec => kDashboardWidgetSpecs[id]!;

  DashboardSlot copyWith({bool? visible, int? span}) => DashboardSlot(
        id: id,
        visible: visible ?? this.visible,
        span: span ?? this.span,
      );

  @override
  bool operator ==(Object other) =>
      other is DashboardSlot &&
      other.id == id &&
      other.visible == visible &&
      other.span == span;

  @override
  int get hashCode => Object.hash(id, visible, span);
}

/// A horizontal strip of the dashboard.
///
/// [height] is null for a section that sizes itself; those always sit alone.
class DashboardBand {
  final List<DashboardSlot> slots;
  final double? height;

  const DashboardBand({required this.slots, this.height});
}

/// The user's dashboard arrangement: order, visibility and width per section.
class DashboardLayout {
  /// Width is counted in thirds, so a section can be a third, two thirds or
  /// the whole row. On a narrower desktop the row only has two columns and a
  /// third-width section fills half of it — see [bands].
  static const int maxSpan = 3;

  final List<DashboardSlot> slots;

  const DashboardLayout(this.slots);

  factory DashboardLayout.defaults() => DashboardLayout([
        for (final id in DashboardWidgetId.values)
          DashboardSlot(
            id: id,
            visible: kDashboardWidgetSpecs[id]!.defaultVisible,
            span: kDashboardWidgetSpecs[id]!.defaultSpan,
          ),
      ]);

  List<DashboardSlot> get visibleSlots =>
      slots.where((s) => s.visible).toList();

  bool get isDefault => this == DashboardLayout.defaults();

  DashboardLayout replace(DashboardSlot slot) => DashboardLayout([
        for (final s in slots) if (s.id == slot.id) slot else s,
      ]);

  DashboardLayout reorder(int oldIndex, int newIndex) {
    final next = [...slots];
    // ReorderableListView reports the target index as it would be *before*
    // the dragged row is lifted out, so moving down overshoots by one.
    final target = newIndex > oldIndex ? newIndex - 1 : newIndex;
    next.insert(target, next.removeAt(oldIndex));
    return DashboardLayout(next);
  }

  /// Packs the visible sections into bands of at most [columns] columns.
  ///
  /// A section whose span is locked gets a band to itself at its natural
  /// height. Everything else accumulates until the row is full; a section too
  /// wide for what is left of the current row starts the next one rather than
  /// being shrunk, so a width the user chose is never quietly overridden.
  List<DashboardBand> bands({required int columns}) {
    final out = <DashboardBand>[];
    var current = <DashboardSlot>[];
    var used = 0;

    void flush() {
      if (current.isEmpty) return;
      final height = current
          .map((s) => s.spec.bandHeight!)
          .reduce((a, b) => a > b ? a : b);
      out.add(DashboardBand(slots: current, height: height));
      current = [];
      used = 0;
    }

    for (final slot in visibleSlots) {
      if (slot.spec.spanLocked) {
        flush();
        out.add(DashboardBand(slots: [slot]));
        continue;
      }
      final cost = slot.span.clamp(1, columns);
      if (used + cost > columns) flush();
      current.add(slot);
      used += cost;
      if (used >= columns) flush();
    }
    flush();
    return out;
  }

  /// How many columns a slot occupies in a row of [columns].
  static int costOf(DashboardSlot slot, int columns) =>
      slot.span.clamp(1, columns);

  // ── Persistence ───────────────────────────────────────────────────────────

  String encode() => jsonEncode({
        'v': 1,
        'slots': [
          for (final s in slots)
            {'id': s.id.key, 'visible': s.visible, 'span': s.span},
        ],
      });

  /// Rebuilds a layout from stored JSON, tolerating anything.
  ///
  /// Corrupt or missing JSON falls back to the defaults rather than throwing:
  /// a dashboard that will not render is a far worse failure than one that is
  /// arranged the way it shipped. Ids this build does not know are dropped and
  /// ids the stored layout is missing are appended, so the setting survives
  /// both adding and removing sections.
  static DashboardLayout decode(String? raw) {
    if (raw == null || raw.trim().isEmpty) return DashboardLayout.defaults();

    List<dynamic> stored;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map || decoded['slots'] is! List) {
        return DashboardLayout.defaults();
      }
      stored = decoded['slots'] as List;
    } catch (_) {
      return DashboardLayout.defaults();
    }

    final slots = <DashboardSlot>[];
    final seen = <DashboardWidgetId>{};
    for (final entry in stored) {
      if (entry is! Map) continue;
      final id = DashboardWidgetId.fromKey('${entry['id']}');
      if (id == null || !seen.add(id)) continue;
      final spec = kDashboardWidgetSpecs[id]!;
      final rawSpan = entry['span'];
      final span = rawSpan is int ? rawSpan.clamp(1, maxSpan) : spec.defaultSpan;
      slots.add(DashboardSlot(
        id: id,
        visible: entry['visible'] is bool
            ? entry['visible'] as bool
            : spec.defaultVisible,
        // A locked section is always full width whatever was stored, so a
        // layout saved before the lock existed cannot strand it at a third.
        span: spec.spanLocked ? maxSpan : span,
      ));
    }

    for (final id in DashboardWidgetId.values) {
      if (seen.contains(id)) continue;
      final spec = kDashboardWidgetSpecs[id]!;
      slots.add(DashboardSlot(
        id: id,
        visible: spec.defaultVisible,
        span: spec.defaultSpan,
      ));
    }

    return DashboardLayout(slots);
  }

  @override
  bool operator ==(Object other) {
    if (other is! DashboardLayout || other.slots.length != slots.length) {
      return false;
    }
    for (var i = 0; i < slots.length; i++) {
      if (slots[i] != other.slots[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(slots);
}
