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
  // Declaration order is the shipped arrangement: DashboardLayout.defaults
  // walks these in turn and bands pack them by span. A stored layout keeps
  // its own order, so reordering here only changes what a new user sees.
  netWorth('net_worth'),
  kpis('kpis'),
  gettingStarted('getting_started'),
  allocation('allocation'),
  budget('budget'),
  trend('trend'),
  expensesByCategory('expenses_by_category'),
  recentExpenses('recent_expenses'),
  topExpenses('top_expenses'),
  goals('goals'),
  investments('investments');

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

  /// Bounds for a height the user sets by hand.
  ///
  /// The floor is what the section needs before it stops being readable — the
  /// dashboard was once a viewport-filling Column that cut "Expenses by
  /// category" down to two of its six rows, and letting a height be dragged
  /// below this would reintroduce exactly that. The ceiling keeps one card
  /// from pushing everything else off the page.
  final double minHeight;
  final double maxHeight;

  const DashboardWidgetSpec({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.defaultSpan,
    this.defaultVisible = true,
    this.bandHeight,
    this.fillsHeight = false,
    this.minHeight = 260,
    this.maxHeight = 900,
  });

  /// Sections without a band height size themselves to their content, which
  /// only works across the full width. They can be neither narrowed nor
  /// resized — there is no height to override and no room to take less width.
  bool get spanLocked => bandHeight == null;

  /// Same condition as [spanLocked], named for the other control it governs.
  bool get resizable => bandHeight != null;
}

const kDashboardWidgetSpecs = <DashboardWidgetId, DashboardWidgetSpec>{
  DashboardWidgetId.netWorth: DashboardWidgetSpec(
    id: DashboardWidgetId.netWorth,
    title: 'Net worth',
    description: 'Everything you own minus everything you owe, over time',
    icon: Icons.eco_rounded,
    defaultSpan: 6,
  ),
  DashboardWidgetId.gettingStarted: DashboardWidgetSpec(
    id: DashboardWidgetId.gettingStarted,
    title: 'Getting started',
    description: 'The five things that make the rest of FinLife work',
    icon: Icons.star_outline_rounded,
    defaultSpan: 2,
    bandHeight: 320,
    minHeight: 240,
    maxHeight: 520,
    fillsHeight: true,
  ),
  DashboardWidgetId.kpis: DashboardWidgetSpec(
    id: DashboardWidgetId.kpis,
    title: 'Headline figures',
    description: 'Income, expenses, savings, investments, net worth',
    icon: Icons.speed_outlined,
    defaultSpan: 6,
  ),
  DashboardWidgetId.allocation: DashboardWidgetSpec(
    id: DashboardWidgetId.allocation,
    title: 'Needs · Wants · Invest',
    description: 'How this period\'s spending split across the three buckets',
    icon: Icons.pie_chart_outline,
    defaultSpan: 2,
    bandHeight: 320,
    minHeight: 240,
    maxHeight: 520,
    fillsHeight: true,
  ),
  DashboardWidgetId.trend: DashboardWidgetSpec(
    id: DashboardWidgetId.trend,
    title: 'Trend',
    description: 'Cash flow or net worth over time',
    icon: Icons.show_chart,
    defaultSpan: 3,
    bandHeight: 470,
    fillsHeight: true,
    minHeight: 320,
    maxHeight: 900,
  ),
  DashboardWidgetId.expensesByCategory: DashboardWidgetSpec(
    id: DashboardWidgetId.expensesByCategory,
    title: 'Expenses by category',
    description: 'Where the money went, largest first',
    icon: Icons.donut_small_outlined,
    defaultSpan: 3,
    bandHeight: 470,
    fillsHeight: true,
    minHeight: 260,
    maxHeight: 900,
  ),
  DashboardWidgetId.goals: DashboardWidgetSpec(
    id: DashboardWidgetId.goals,
    title: 'Goal progress',
    description: 'How far along each savings goal is',
    icon: Icons.flag_outlined,
    defaultSpan: 3,
    bandHeight: 470,
    fillsHeight: true,
    minHeight: 300,
    maxHeight: 900,
  ),
  DashboardWidgetId.recentExpenses: DashboardWidgetSpec(
    id: DashboardWidgetId.recentExpenses,
    title: 'Recent expenses',
    description: 'The latest transactions in this period',
    icon: Icons.receipt_long_outlined,
    defaultSpan: 3,
    bandHeight: 440,
    fillsHeight: true,
    minHeight: 240,
    maxHeight: 900,
  ),
  DashboardWidgetId.topExpenses: DashboardWidgetSpec(
    id: DashboardWidgetId.topExpenses,
    title: 'Top 10 expenses',
    description: 'The biggest single transactions',
    icon: Icons.trending_up,
    defaultSpan: 3,
    bandHeight: 440,
    fillsHeight: true,
    minHeight: 240,
    maxHeight: 900,
  ),
  DashboardWidgetId.investments: DashboardWidgetSpec(
    id: DashboardWidgetId.investments,
    title: 'Investment portfolio',
    description: 'Portfolio value split by instrument',
    icon: Icons.account_balance_outlined,
    defaultSpan: 3,
    bandHeight: 440,
    fillsHeight: true,
    minHeight: 360,
    maxHeight: 900,
  ),
  DashboardWidgetId.budget: DashboardWidgetSpec(
    id: DashboardWidgetId.budget,
    title: 'Budget overview',
    description: 'Spend against the budgets you set',
    icon: Icons.account_balance_wallet_outlined,
    defaultSpan: 2,
    bandHeight: 320,
    fillsHeight: true,
    minHeight: 260,
    maxHeight: 760,
  ),
};

/// One section as the user has arranged it.
class DashboardSlot {
  final DashboardWidgetId id;
  final bool visible;

  /// 1..[DashboardLayout.maxSpan]. Ignored for sections whose span is locked.
  final int span;

  /// Height the user dragged this section to, or null to use the shipped
  /// default from [DashboardWidgetSpec.bandHeight].
  ///
  /// Null is meaningfully different from "the default value": a section left
  /// alone grows with a tall window, while one the user set stays exactly
  /// where they put it. Storing the default as a number would silently opt
  /// them out of that. See [DashboardBand.hasExplicitHeight].
  final double? height;

  const DashboardSlot({
    required this.id,
    required this.visible,
    required this.span,
    this.height,
  });

  DashboardWidgetSpec get spec => kDashboardWidgetSpecs[id]!;

  /// The height this section asks for, user-set or shipped. Null only for the
  /// self-sizing sections, which have no band height at all.
  double? get effectiveHeight => height ?? spec.bandHeight;

  /// Whether the user has moved this section's height off the default.
  bool get hasExplicitHeight => height != null;

  DashboardSlot copyWith({
    bool? visible,
    int? span,
    double? height,
    bool clearHeight = false,
  }) =>
      DashboardSlot(
        id: id,
        visible: visible ?? this.visible,
        span: span ?? this.span,
        // A nullable field cannot be cleared by passing null, since null is
        // also "leave it alone" — hence the explicit flag.
        height: clearHeight ? null : (height ?? this.height),
      );

  @override
  bool operator ==(Object other) =>
      other is DashboardSlot &&
      other.id == id &&
      other.visible == visible &&
      other.span == span &&
      other.height == height;

  @override
  int get hashCode => Object.hash(id, visible, span, height);
}

/// A horizontal strip of the dashboard.
///
/// [height] is null for a section that sizes itself; those always sit alone.
class DashboardBand {
  final List<DashboardSlot> slots;
  final double? height;

  /// True when at least one member's height was set by hand.
  ///
  /// The dashboard grows default band heights with the window so a tall
  /// monitor fills instead of leaving a dead strip at the bottom. A height the
  /// user chose must not be stretched that way — they picked a number, and
  /// seeing it silently become something else is worse than a little empty
  /// space. So a band containing any hand-set height opts out of the scaling.
  final bool hasExplicitHeight;

  const DashboardBand({
    required this.slots,
    this.height,
    this.hasExplicitHeight = false,
  });
}

/// The user's dashboard arrangement: order, visibility and width per section.
class DashboardLayout {
  /// Width is counted in sixths, so a section can be anything from a sixth of
  /// the row to all of it. Sixths divide evenly into halves and thirds, which
  /// are the widths people actually reach for, while still allowing the finer
  /// steps on a wide monitor.
  ///
  /// A narrower window raises the floor rather than changing the grid: see the
  /// `minSpan` argument to [bands]. A sixth of a 1000px window is 160px, which
  /// is not a card, so the dashboard asks for a wider minimum there and a
  /// section set to a sixth simply renders at that minimum.
  static const int maxSpan = 6;

  /// Heights snap to this, whether they come from the editor's slider or from
  /// dragging a card's bottom edge, so both produce round numbers instead of
  /// 473 and a value set one way can be reached again by the other.
  static const double heightStep = 20;

  /// Steps offered in the editor, widest-last, with how each reads to a user.
  static const Map<int, String> spanLabels = {
    1: 'One sixth',
    2: 'One third',
    3: 'Half',
    4: 'Two thirds',
    5: 'Five sixths',
    6: 'Full width',
  };

  static String labelForSpan(int span) =>
      spanLabels[span.clamp(1, maxSpan)] ?? '$span/$maxSpan';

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
  ///
  /// [minSpan] is the narrowest a section may render at in this window. The
  /// caller derives it from the actual pixel width so that a card never gets
  /// less room than it can be read in — a sixth of a 1100px window is 175px,
  /// which is not a card. Raising the floor rather than reducing the grid is
  /// what lets one stored layout serve every width: the relative widths the
  /// user chose survive, they just stop separating below the floor.
  ///
  /// The band's height is the tallest height its members ask for, so a card
  /// dragged taller lifts the row it sits in rather than overflowing it.
  List<DashboardBand> bands({required int columns, int minSpan = 1}) {
    final out = <DashboardBand>[];
    var current = <DashboardSlot>[];
    var used = 0;

    void flush() {
      if (current.isEmpty) return;
      final height = current
          .map((s) => s.effectiveHeight!)
          .reduce((a, b) => a > b ? a : b);
      out.add(DashboardBand(
        slots: current,
        height: height,
        hasExplicitHeight: current.any((s) => s.hasExplicitHeight),
      ));
      current = [];
      used = 0;
    }

    for (final slot in visibleSlots) {
      if (slot.spec.spanLocked) {
        flush();
        out.add(DashboardBand(slots: [slot]));
        continue;
      }
      final cost = costOf(slot, columns, minSpan: minSpan);
      if (used + cost > columns) flush();
      current.add(slot);
      used += cost;
      if (used >= columns) flush();
    }
    flush();
    return out;
  }

  /// How many columns a slot occupies in a row of [columns], never fewer than
  /// [minSpan] and never more than the row holds.
  static int costOf(DashboardSlot slot, int columns, {int minSpan = 1}) =>
      slot.span.clamp(minSpan.clamp(1, columns), columns);

  // ── Persistence ───────────────────────────────────────────────────────────

  /// Version of the stored shape. v1 counted widths in thirds and had no
  /// height; [decode] migrates it rather than discarding the arrangement.
  static const int formatVersion = 2;

  String encode() => jsonEncode({
        'v': formatVersion,
        'slots': [
          for (final s in slots)
            {
              'id': s.id.key,
              'visible': s.visible,
              'span': s.span,
              // Omitted when the user has not set one, so "default" stays
              // distinguishable from "happens to equal the default".
              if (s.height != null) 'height': s.height,
            },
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
    int version;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map || decoded['slots'] is! List) {
        return DashboardLayout.defaults();
      }
      stored = decoded['slots'] as List;
      version = decoded['v'] is int ? decoded['v'] as int : 1;
    } catch (_) {
      return DashboardLayout.defaults();
    }

    // v1 counted width in thirds. Doubling lands every stored width on the
    // same fraction of the row in the sixths grid, so an arrangement saved
    // before this change comes back looking identical.
    final spanScale = version < 2 ? 2 : 1;

    final slots = <DashboardSlot>[];
    final seen = <DashboardWidgetId>{};
    for (final entry in stored) {
      if (entry is! Map) continue;
      final id = DashboardWidgetId.fromKey('${entry['id']}');
      if (id == null || !seen.add(id)) continue;
      final spec = kDashboardWidgetSpecs[id]!;
      final rawSpan = entry['span'];
      final span = rawSpan is int
          ? (rawSpan * spanScale).clamp(1, maxSpan)
          : spec.defaultSpan;
      // A stored height outside what the section can usefully render is
      // clamped, not rejected: the bounds can tighten in a later build, and
      // the nearest legal height is closer to the user's intent than the
      // default would be. A non-finite number (NaN or infinity survives a
      // JSON round trip as a double) would poison the layout, so it falls
      // back to the default instead.
      final rawHeight = entry['height'];
      final double? height;
      if (!spec.resizable || rawHeight is! num || !rawHeight.isFinite) {
        height = null;
      } else {
        height = rawHeight.toDouble().clamp(spec.minHeight, spec.maxHeight);
      }
      slots.add(DashboardSlot(
        id: id,
        visible: entry['visible'] is bool
            ? entry['visible'] as bool
            : spec.defaultVisible,
        // A locked section is always full width whatever was stored, so a
        // layout saved before the lock existed cannot strand it at a third.
        span: spec.spanLocked ? maxSpan : span,
        height: height,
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
