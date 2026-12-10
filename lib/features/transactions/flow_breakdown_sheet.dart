import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/provider_types.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import 'transaction_providers.dart';

/// Which side of the ledger a breakdown is for.
///
/// Each side is two transaction types, not one: an investment withdrawal puts
/// cash back in your wallet and a contribution takes it out, so the cards
/// count them alongside plain income and expenses. That is exactly what the
/// sheet exists to show — the list's "Income" filter shows the INCOME rows
/// alone, which is why its total reads lower than the card.
enum FlowDirection {
  moneyIn(
    title: 'Total income',
    types: {
      'INCOME': 'Income',
      'INVESTMENT_WITHDRAWAL': 'Investment withdrawals',
    },
    note: 'Money coming back out of an investment lands in your wallet, so the '
        'card counts it as income. Filtering the list by "Income" shows the '
        'first group only.',
  ),
  moneyOut(
    title: 'Total expenses',
    types: {
      'EXPENSE': 'Expenses',
      'INVESTMENT_CONTRIBUTION': 'Investment contributions',
    },
    note: 'Money moved into an investment leaves your wallet, so the card '
        'counts it as an expense — you still have it, it has just stopped '
        'being cash. Filtering the list by "Expense" shows the first group '
        'only.',
  );

  final String title;
  final Map<String, String> types;
  final String note;

  const FlowDirection({
    required this.title,
    required this.types,
    required this.note,
  });

  Color get accent =>
      this == FlowDirection.moneyIn ? AppColors.income : AppColors.expense;
}

Future<void> showFlowBreakdown(
  BuildContext context, {
  required FlowDirection direction,
  required String periodCode,
  required bool isYearly,
  required int selectedYear,
  required String periodLabel,
}) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => FlowBreakdownSheet(
        direction: direction,
        periodCode: periodCode,
        isYearly: isYearly,
        selectedYear: selectedYear,
        periodLabel: periodLabel,
      ),
    );

class FlowBreakdownSheet extends ConsumerWidget {
  final FlowDirection direction;
  final String periodCode;
  final bool isYearly;
  final int selectedYear;
  final String periodLabel;

  const FlowBreakdownSheet({
    super.key,
    required this.direction,
    required this.periodCode,
    required this.isYearly,
    required this.selectedYear,
    required this.periodLabel,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final async = isYearly
        ? ref.watch(flowBreakdownForYearProvider(selectedYear))
        : ref.watch(flowBreakdownProvider(periodCode));

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: async.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Could not load the breakdown: $e'),
            ),
            data: (rows) => _Body(
              direction: direction,
              periodLabel: periodLabel,
              rows: rows,
              theme: theme,
            ),
          ),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final FlowDirection direction;
  final String periodLabel;
  final List<FlowBreakdownRow> rows;
  final ThemeData theme;

  const _Body({
    required this.direction,
    required this.periodLabel,
    required this.rows,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<FlowBreakdownRow>>{
      for (final type in direction.types.keys)
        type: rows.where((r) => r.type == type).toList(),
    };
    final grandTotal = groups.values
        .expand((g) => g)
        .fold<int>(0, (sum, r) => sum + r.total);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(direction.title, style: theme.textTheme.titleLarge),
        const SizedBox(height: 2),
        Text(periodLabel, style: theme.textTheme.bodySmall),
        const SizedBox(height: 10),
        Text(
          formatRupiah(grandTotal),
          style: theme.textTheme.headlineMedium
              ?.copyWith(color: direction.accent),
        ),
        const SizedBox(height: 16),
        if (grandTotal == 0)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              'Nothing recorded in this period.',
              style: theme.textTheme.bodyMedium,
            ),
          )
        else
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final entry in groups.entries)
                  if (entry.value.isNotEmpty)
                    _Group(
                      label: direction.types[entry.key]!,
                      rows: entry.value,
                      grandTotal: grandTotal,
                      accent: direction.accent,
                    ),
                const SizedBox(height: 8),
                Text(direction.note, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
      ],
    );
  }
}

class _Group extends StatelessWidget {
  final String label;
  final List<FlowBreakdownRow> rows;
  final int grandTotal;
  final Color accent;

  const _Group({
    required this.label,
    required this.rows,
    required this.grandTotal,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subtotal = rows.fold<int>(0, (sum, r) => sum + r.total);
    final count = rows.fold<int>(0, (sum, r) => sum + r.count);

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(label, style: theme.textTheme.titleSmall),
              ),
              Text(
                formatRupiah(subtotal),
                style: theme.textTheme.titleSmall,
              ),
            ],
          ),
          Text(
            '$count ${count == 1 ? 'entry' : 'entries'} · '
            '${_share(subtotal, grandTotal)} of the total',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          for (final row in rows) ...[
            _Row(row: row, subtotal: subtotal, accent: accent),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final FlowBreakdownRow row;
  final int subtotal;
  final Color accent;

  const _Row({
    required this.row,
    required this.subtotal,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ratio = subtotal <= 0 ? 0.0 : row.total / subtotal;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // The count belongs to the name, not to the amount. Set
            // against the figure the two read as a multiplication, and the
            // product they imply was never on the page.
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      row.categoryName,
                      style: theme.textTheme.bodyMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${row.count}×',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(formatRupiah(row.total), style: theme.textTheme.bodyMedium),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: ratio.clamp(0.0, 1.0),
            minHeight: 5,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation<Color>(accent),
          ),
        ),
      ],
    );
  }
}

String _share(int part, int whole) {
  if (whole <= 0) return '0%';
  final pct = 100 * part / whole;
  return '${pct.toStringAsFixed(pct >= 10 ? 0 : 1).replaceAll('.', ',')}%';
}
