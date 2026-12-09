import 'dart:typed_data';

import 'package:drift/drift.dart' show Variable;
import 'package:excel/excel.dart' hide Border;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/file_saver.dart';
import '../../providers/database_provider.dart';
import '../dashboard/dashboard_providers.dart';

class ExportDataScreen extends ConsumerStatefulWidget {
  const ExportDataScreen({super.key});

  @override
  ConsumerState<ExportDataScreen> createState() => _ExportDataScreenState();
}

class _ExportDataScreenState extends ConsumerState<ExportDataScreen> {
  String? _selectedPeriodCode;
  bool _exportingTx = false;
  bool _exportingInv = false;
  bool _exportingGoals = false;

  @override
  Widget build(BuildContext context) {
    final periodsAsync = ref.watch(availablePeriodsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Export Data')),
      body: periodsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (periods) {
          _selectedPeriodCode ??=
              periods.isNotEmpty ? periods.first.periodCode : null;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ── Transactions ──────────────────────────────────────────────
              Text('Transactions', style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedPeriodCode,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Period',
                ),
                items: periods
                    .map(
                      (p) => DropdownMenuItem(
                        value: p.periodCode,
                        child: Text(
                          '${p.periodCode}   ${p.startDate} – ${p.endDate}',
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _selectedPeriodCode = v),
              ),
              const SizedBox(height: 10),
              _ExportTile(
                icon: Icons.receipt_long_outlined,
                title: 'Export Transactions',
                subtitle: 'All transactions for the selected period',
                loading: _exportingTx,
                onTap: _selectedPeriodCode == null ? null : _exportTransactions,
              ),
              const SizedBox(height: 24),

              // ── Investments ────────────────────────────────────────────────
              Text('Investments', style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              _ExportTile(
                icon: Icons.trending_up_outlined,
                title: 'Export Investment Records',
                subtitle: 'All-time investment contributions & withdrawals',
                loading: _exportingInv,
                onTap: _exportInvestments,
              ),
              const SizedBox(height: 24),

              // ── Goals ──────────────────────────────────────────────────────
              Text('Goals', style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              _ExportTile(
                icon: Icons.flag_outlined,
                title: 'Export Goals',
                subtitle: 'All goals with progress data',
                loading: _exportingGoals,
                onTap: _exportGoals,
              ),
            ],
          );
        },
      ),
    );
  }

  // ── Transactions export ───────────────────────────────────────────────────

  Future<void> _exportTransactions() async {
    setState(() => _exportingTx = true);
    try {
      final pc = _selectedPeriodCode!;
      final db = ref.read(databaseProvider);

      final rows = await db.customSelect('''
        SELECT t.transaction_date, t.type, t.amount,
               c.name  AS category_name,
               s.name  AS subcategory_name,
               t.description, t.notes, t.period_code
        FROM transactions t
        LEFT JOIN categories c ON c.category_id = t.category_id
        LEFT JOIN subcategories s ON s.subcategory_id = t.subcategory_id
        WHERE t.period_code = ?
        ORDER BY t.transaction_date
      ''', variables: [Variable.withString(pc)]).get();

      final excel = Excel.createExcel();
      final sheet = excel['Transactions'];

      sheet.appendRow([
        TextCellValue('Date'),
        TextCellValue('Type'),
        TextCellValue('Category'),
        TextCellValue('Subcategory'),
        TextCellValue('Description'),
        TextCellValue('Amount (Rp)'),
        TextCellValue('Notes'),
        TextCellValue('Period'),
      ]);

      for (final r in rows) {
        sheet.appendRow([
          TextCellValue(r.read<String>('transaction_date')),
          TextCellValue(r.read<String>('type')),
          TextCellValue(r.read<String?>('category_name') ?? ''),
          TextCellValue(r.read<String?>('subcategory_name') ?? ''),
          TextCellValue(r.read<String?>('description') ?? ''),
          IntCellValue(r.read<int>('amount')),
          TextCellValue(r.read<String?>('notes') ?? ''),
          TextCellValue(r.read<String>('period_code')),
        ]);
      }

      // Excel.createExcel() opens with Sheet1 as its only sheet, and deleting
      // the only sheet is refused — so this has to happen after the data sheet
      // exists, or the exported file opens on a blank tab.
      excel.delete('Sheet1');

      final bytes = excel.save();
      if (bytes == null) throw Exception('Failed to encode Excel file');
      await saveFileAs(
        'finlife_transactions_$pc.xlsx',
        Uint8List.fromList(bytes),
        ['xlsx'],
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Exported ${rows.length} transactions for $pc'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Export failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _exportingTx = false);
    }
  }

  // ── Investments export ────────────────────────────────────────────────────

  Future<void> _exportInvestments() async {
    setState(() => _exportingInv = true);
    try {
      final db = ref.read(databaseProvider);

      final rows = await db.customSelect('''
        SELECT ir.investment_date, i.investment_name, i.investment_type,
               ir.record_type, ir.amount,
               g.goal_name, ir.notes
        FROM investment_records ir
        JOIN investments i ON i.investment_id = ir.investment_id
        LEFT JOIN goals g ON g.goal_id = ir.goal_id
        ORDER BY ir.investment_date DESC
      ''').get();

      final excel = Excel.createExcel();
      final sheet = excel['Investment Records'];

      sheet.appendRow([
        TextCellValue('Date'),
        TextCellValue('Instrument'),
        TextCellValue('Instrument Type'),
        TextCellValue('Record Type'),
        TextCellValue('Amount (Rp)'),
        TextCellValue('Goal Linked'),
        TextCellValue('Notes'),
      ]);

      for (final r in rows) {
        sheet.appendRow([
          TextCellValue(r.read<String>('investment_date')),
          TextCellValue(r.read<String>('investment_name')),
          TextCellValue(r.read<String>('investment_type')),
          TextCellValue(r.read<String>('record_type')),
          IntCellValue(r.read<int>('amount')),
          TextCellValue(r.read<String?>('goal_name') ?? ''),
          TextCellValue(r.read<String?>('notes') ?? ''),
        ]);
      }

      // Instrument summary sheet
      final summarySheet = excel['Portfolio Summary'];
      summarySheet.appendRow([
        TextCellValue('Instrument'),
        TextCellValue('Type'),
        TextCellValue('Contributions (Rp)'),
        TextCellValue('Withdrawals (Rp)'),
        TextCellValue('Net Invested (Rp)'),
      ]);

      final summaryRows = await db.customSelect('''
        SELECT i.investment_name, i.investment_type,
               COALESCE(SUM(CASE r.record_type WHEN 'CONTRIBUTION'    THEN r.amount
                                               WHEN 'OPENING_BALANCE' THEN r.amount
                                               ELSE 0 END), 0) AS contributions,
               COALESCE(SUM(CASE r.record_type WHEN 'WITHDRAWAL'   THEN r.amount ELSE 0 END), 0) AS withdrawals,
               COALESCE(SUM(CASE r.record_type WHEN 'CONTRIBUTION'    THEN  r.amount
                                               WHEN 'OPENING_BALANCE' THEN  r.amount
                                               WHEN 'WITHDRAWAL'      THEN -r.amount END), 0) AS net_invested
        FROM investments i
        LEFT JOIN investment_records r ON r.investment_id = i.investment_id
        GROUP BY i.investment_id
        ORDER BY i.investment_name
      ''').get();

      for (final r in summaryRows) {
        summarySheet.appendRow([
          TextCellValue(r.read<String>('investment_name')),
          TextCellValue(r.read<String>('investment_type')),
          IntCellValue(r.read<int>('contributions')),
          IntCellValue(r.read<int>('withdrawals')),
          IntCellValue(r.read<int>('net_invested')),
        ]);
      }

      // Excel.createExcel() opens with Sheet1 as its only sheet, and deleting
      // the only sheet is refused — so this has to happen after the data sheet
      // exists, or the exported file opens on a blank tab.
      excel.delete('Sheet1');

      final bytes = excel.save();
      if (bytes == null) throw Exception('Failed to encode Excel file');
      await saveFileAs(
        'finlife_investments.xlsx',
        Uint8List.fromList(bytes),
        ['xlsx'],
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Exported ${rows.length} investment records'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Export failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _exportingInv = false);
    }
  }

  // ── Goals export ──────────────────────────────────────────────────────────

  Future<void> _exportGoals() async {
    setState(() => _exportingGoals = true);
    try {
      final db = ref.read(databaseProvider);

      final rows = await db.customSelect('''
        SELECT g.goal_name, g.goal_category, g.target_amount,
               g.start_date, g.target_date, g.status,
               COALESCE(
                 SUM(CASE r.record_type
                   WHEN 'CONTRIBUTION'    THEN  r.amount
                   WHEN 'OPENING_BALANCE' THEN  r.amount
                   WHEN 'WITHDRAWAL'      THEN -r.amount
                 END), 0
               ) AS current_amount
        FROM goals g
        LEFT JOIN investment_records r ON r.goal_id = g.goal_id
        GROUP BY g.goal_id
        ORDER BY g.goal_name
      ''').get();

      final excel = Excel.createExcel();
      final sheet = excel['Goals'];

      sheet.appendRow([
        TextCellValue('Goal Name'),
        TextCellValue('Category'),
        TextCellValue('Target Amount (Rp)'),
        TextCellValue('Current Amount (Rp)'),
        TextCellValue('Progress (%)'),
        TextCellValue('Start Date'),
        TextCellValue('Target Date'),
        TextCellValue('Status'),
      ]);

      for (final r in rows) {
        final target = r.read<int>('target_amount');
        final current = r.read<int>('current_amount');
        final pct = target > 0
            ? (100.0 * current / target).clamp(0.0, 100.0)
            : 0.0;
        sheet.appendRow([
          TextCellValue(r.read<String>('goal_name')),
          TextCellValue(r.read<String?>('goal_category') ?? ''),
          IntCellValue(target),
          IntCellValue(current),
          DoubleCellValue(double.parse(pct.toStringAsFixed(2))),
          TextCellValue(r.read<String>('start_date')),
          TextCellValue(r.read<String?>('target_date') ?? ''),
          TextCellValue(r.read<String>('status')),
        ]);
      }

      // Excel.createExcel() opens with Sheet1 as its only sheet, and deleting
      // the only sheet is refused — so this has to happen after the data sheet
      // exists, or the exported file opens on a blank tab.
      excel.delete('Sheet1');

      final bytes = excel.save();
      if (bytes == null) throw Exception('Failed to encode Excel file');
      await saveFileAs(
        'finlife_goals.xlsx',
        Uint8List.fromList(bytes),
        ['xlsx'],
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Exported ${rows.length} goals')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Export failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _exportingGoals = false);
    }
  }
}

// ── Export tile widget ────────────────────────────────────────────────────────

class _ExportTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool loading;
  final VoidCallback? onTap;

  const _ExportTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.loading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: loading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(icon, color: theme.colorScheme.primary),
        title: Text(title),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: theme.colorScheme.onSurface.withOpacity(0.55),
          ),
        ),
        trailing: loading
            ? null
            : Icon(
                Icons.download_outlined,
                color: theme.colorScheme.primary,
              ),
        onTap: loading ? null : onTap,
      ),
    );
  }
}
