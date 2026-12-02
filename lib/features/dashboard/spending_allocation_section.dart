import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/provider_types.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../providers/database_provider.dart';
import 'spending_allocation_providers.dart';

const _needsColor = AppColors.investment; // blue
const _wantsColor = AppColors.warning; // orange
const _investColor = AppColors.income; // green
const _unclassifiedColor = Color(0xFF9E9E9E); // grey

/// Shows how a period's money divided between needs, wants and investment.
///
/// Reports portions and nothing else — no target ratios, no pass/fail. What a
/// healthy split looks like depends on the user's circumstances and appetite,
/// so the card's job is to make the real one visible and let them judge it.
///
/// Sits under the KPI strip as a fixed-height band: the wide dashboard divides
/// its height between `Expanded` rows, and anything tall here squeezes the
/// charts.
class SpendingAllocationSection extends ConsumerWidget {
  final String periodCode;
  final bool isYearly;
  final int selectedYear;

  const SpendingAllocationSection({
    super.key,
    required this.periodCode,
    required this.isYearly,
    required this.selectedYear,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = isYearly
        ? ref.watch(spendingAllocationForYearProvider(selectedYear))
        : ref.watch(spendingAllocationProvider(periodCode));

    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        child: async.when(
          loading: () => const SizedBox(
            height: 76,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) =>
              SizedBox(height: 76, child: Center(child: Text('Error: $e'))),
          data: (a) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _Header(
                subtitle: a.hasData ? _subtitle(a) : '',
                onAdjust:
                    a.hasData ? () => _openSheet(context, filter: null) : null,
              ),
              const SizedBox(height: 12),
              if (!a.hasData)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    'Nothing recorded in this period yet.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurface.withValues(alpha: 0.55),
                    ),
                  ),
                )
              else ...[
                _StackedBar(allocation: a),
                const SizedBox(height: 12),
                _Legend(allocation: a, onTap: (f) => _openSheet(context, filter: f)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Total allocated, plus income as context when there is any — so the user
  /// can see the split against what came in without the card asserting what
  /// the ratio ought to be.
  String _subtitle(SpendingAllocation a) {
    final allocated = formatRupiah(a.allocated);
    if (a.income <= 0) return allocated;
    return '$allocated of ${formatRupiah(a.income)} income';
  }

  Future<void> _openSheet(BuildContext context, {required String? filter}) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _BreakdownSheet(
        periodCode: periodCode,
        isYearly: isYearly,
        selectedYear: selectedYear,
        initialFilter: filter,
      ),
    );
  }
}

// ── Header ──────────────────────────────────────────────────────────────────

/// Title, the running total, and the button into the drill-down sheet.
///
/// Drops the subtitle onto its own line below ~440px. On a phone the three
/// fixed-width pieces plus two rupiah figures cannot share one line, and an
/// Expanded subtitle would only ellipsise itself down to nothing before the
/// title started overflowing.
class _Header extends StatelessWidget {
  final String subtitle;
  final VoidCallback? onAdjust;

  const _Header({required this.subtitle, this.onAdjust});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final subtitleStyle = theme.textTheme.labelSmall?.copyWith(
      color: cs.onSurface.withValues(alpha: 0.55),
    );

    final title = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.pie_chart_outline, size: 16, color: cs.primary),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            'Needs · Wants · Invest',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );

    final adjust = onAdjust == null
        ? const SizedBox.shrink()
        : TextButton(
            onPressed: onAdjust,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              visualDensity: VisualDensity.compact,
              textStyle: const TextStyle(fontSize: 12),
            ),
            child: const Text('Adjust'),
          );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 440) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Flexible(child: title),
                  const Spacer(),
                  adjust,
                ],
              ),
              if (subtitle.isNotEmpty)
                Text(subtitle, style: subtitleStyle, maxLines: 1),
            ],
          );
        }
        return Row(
          children: [
            Flexible(child: title),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                subtitle,
                style: subtitleStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            adjust,
          ],
        );
      },
    );
  }
}

// ── Stacked bar ─────────────────────────────────────────────────────────────

/// One bar divided into the period's portions. A stacked bar rather than three
/// separate meters because these are parts of a whole and their relative size
/// is the whole point.
class _StackedBar extends StatelessWidget {
  final SpendingAllocation allocation;

  const _StackedBar({required this.allocation});

  @override
  Widget build(BuildContext context) {
    final segments = <(int, Color)>[
      (allocation.needs, _needsColor),
      (allocation.wants, _wantsColor),
      (allocation.investedShare, _investColor),
      (allocation.unclassified, _unclassifiedColor),
    ].where((s) => s.$1 > 0).toList();

    return ClipRRect(
      borderRadius: BorderRadius.circular(5),
      child: SizedBox(
        height: 10,
        child: Row(
          children: [
            for (final (value, color) in segments)
              Expanded(
                // Integer flex, so a segment under 0.5% of the total would
                // round to 0 and vanish rather than render a sliver too thin
                // to see. Scaled by 1000 to keep that floor very small.
                flex: (1000 * value / allocation.allocated).round().clamp(1, 1000),
                child: Container(color: color),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Legend ──────────────────────────────────────────────────────────────────

class _Legend extends StatelessWidget {
  final SpendingAllocation allocation;
  final ValueChanged<String?> onTap;

  const _Legend({required this.allocation, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final a = allocation;
    final entries = <_LegendEntry>[
      _LegendEntry('Needs', a.needs, a.needsPct, _needsColor, 'NEEDS'),
      _LegendEntry('Wants', a.wants, a.wantsPct, _wantsColor, 'WANTS'),
      // Investment comes from the transaction type, not a category, so it has
      // nothing to reclassify and opens no sheet.
      _LegendEntry('Invest', a.invested, a.investedPct, _investColor, null),
      if (a.unclassified > 0)
        _LegendEntry(
          'Unclassified',
          a.unclassified,
          a.unclassifiedPct,
          _unclassifiedColor,
          '__NONE__',
        ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        // Side by side only when every entry gets a workable column. Scaled
        // by the entry count rather than a flat breakpoint, because the
        // unclassified slice appears and disappears: a width that comfortably
        // fits three columns will crush four.
        final fitsSideBySide = constraints.maxWidth >= entries.length * 150;
        if (!fitsSideBySide) {
          return Column(
            children: [
              for (var i = 0; i < entries.length; i++) ...[
                if (i > 0) const SizedBox(height: 8),
                _LegendTile(entry: entries[i], onTap: onTap),
              ],
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < entries.length; i++) ...[
              if (i > 0) const SizedBox(width: 12),
              Expanded(child: _LegendTile(entry: entries[i], onTap: onTap)),
            ],
          ],
        );
      },
    );
  }
}

class _LegendEntry {
  final String label;
  final int amount;
  final double pct;
  final Color color;

  /// Sheet filter this entry opens, or null when it cannot be reclassified.
  final String? filter;

  const _LegendEntry(
    this.label,
    this.amount,
    this.pct,
    this.color,
    this.filter,
  );
}

class _LegendTile extends StatelessWidget {
  final _LegendEntry entry;
  final ValueChanged<String?> onTap;

  const _LegendTile({required this.entry, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return InkWell(
      onTap: entry.filter == null ? null : () => onTap(entry.filter),
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
        child: Row(
          children: [
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                color: entry.color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      // Flexible so a long label ("Unclassified") ellipsises
                      // instead of overflowing its column. The percentage is
                      // short and fixed, and is the part worth never losing.
                      Flexible(
                        child: Text(
                          entry.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: cs.onSurface.withValues(alpha: 0.75),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${entry.pct.toStringAsFixed(0)}%',
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: entry.color,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    formatRupiah(entry.amount),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: cs.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Drill-down sheet ────────────────────────────────────────────────────────

/// Lists what landed in each bucket and lets the user move anything.
///
/// This is what makes the seeded mapping a *suggestion*: the defaults are a
/// starting point, and disagreeing with one takes two taps.
class _BreakdownSheet extends ConsumerStatefulWidget {
  final String periodCode;
  final bool isYearly;
  final int selectedYear;
  final String? initialFilter;

  const _BreakdownSheet({
    required this.periodCode,
    required this.isYearly,
    required this.selectedYear,
    this.initialFilter,
  });

  @override
  ConsumerState<_BreakdownSheet> createState() => _BreakdownSheetState();
}

class _BreakdownSheetState extends ConsumerState<_BreakdownSheet> {
  late String? _filter = widget.initialFilter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final async = widget.isYearly
        ? ref.watch(spendingBreakdownForYearProvider(widget.selectedYear))
        : ref.watch(spendingBreakdownProvider(widget.periodCode));

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Needs or wants?',
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Text(
                    widget.isYearly
                        ? '${widget.selectedYear}'
                        : widget.periodCode,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: cs.onSurface.withValues(alpha: 0.55),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                'These are suggestions. Move anything you disagree with — a '
                'subcategory moves on its own, so its siblings stay put.',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: cs.onSurface.withValues(alpha: 0.55),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 6,
                children: [
                  for (final f in [
                    (null, 'All'),
                    ('NEEDS', 'Needs'),
                    ('WANTS', 'Wants'),
                    ('__NONE__', 'Unclassified'),
                  ])
                    FilterChip(
                      label: Text(f.$2, style: const TextStyle(fontSize: 12)),
                      selected: _filter == f.$1,
                      onSelected: (_) => setState(() => _filter = f.$1),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Flexible(
              child: async.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) => Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text('Error: $e'),
                ),
                data: (rows) {
                  final shown = rows.where((r) {
                    if (_filter == null) return true;
                    if (_filter == '__NONE__') return r.bucket == null;
                    return r.bucket == _filter;
                  }).toList();

                  if (shown.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        'Nothing here for this period.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurface.withValues(alpha: 0.55),
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    shrinkWrap: true,
                    itemCount: shown.length,
                    itemBuilder: (_, i) => _BreakdownRow(
                      row: shown[i],
                      onMove: (bucket) => _move(shown[i], bucket),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _move(BucketCategorySpend row, String bucket) async {
    await ref.read(databaseProvider).spendingBucketDao.setBucket(
          categoryId: row.categoryId,
          subcategoryId: row.subcategoryId,
          bucket: bucket,
        );
    // The classification feeds both the band and this sheet.
    ref.invalidate(spendingAllocationProvider);
    ref.invalidate(spendingAllocationForYearProvider);
    ref.invalidate(spendingBreakdownProvider);
    ref.invalidate(spendingBreakdownForYearProvider);
  }
}

class _BreakdownRow extends StatelessWidget {
  final BucketCategorySpend row;
  final ValueChanged<String> onMove;

  const _BreakdownRow({required this.row, required this.onMove});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final (Color color, String label) = switch (row.bucket) {
      'NEEDS' => (_needsColor, 'Needs'),
      'WANTS' => (_wantsColor, 'Wants'),
      _ => (_unclassifiedColor, 'Unclassified'),
    };

    // Offer the moves that aren't where it already is. An overridden group
    // gets none: its bucket was set on the transactions themselves, so
    // reclassifying the category here would change nothing and the menu
    // would be a lie.
    final targets = row.isOverride
        ? const <String>[]
        : ['NEEDS', 'WANTS'].where((b) => b != row.bucket).toList();

    return ListTile(
      dense: true,
      leading: Container(
        width: 10,
        height: 10,
        margin: const EdgeInsets.only(top: 6),
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      title: Text(
        row.label,
        style: theme.textTheme.bodySmall,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        row.isOverride ? '$label · set on the transaction' : label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            formatRupiah(row.total),
            style: theme.textTheme.bodySmall
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          if (targets.isEmpty)
            const SizedBox(width: 40)
          else
          PopupMenuButton<String>(
            icon: Icon(
              Icons.more_vert,
              size: 18,
              color: cs.onSurface.withValues(alpha: 0.5),
            ),
            tooltip: 'Move to another bucket',
            onSelected: onMove,
            itemBuilder: (_) => [
              for (final t in targets)
                PopupMenuItem(
                  value: t,
                  child: ListTile(
                    leading: Icon(
                      t == 'NEEDS'
                          ? Icons.shield_outlined
                          : Icons.shopping_bag_outlined,
                    ),
                    title: Text('Move to ${t == 'NEEDS' ? 'Needs' : 'Wants'}'),
                    dense: true,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
