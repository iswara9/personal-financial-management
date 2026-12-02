import 'package:drift/drift.dart' show Variable;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../domain/services/cutoff_change_service.dart';
import '../../providers/database_provider.dart';
import '../../providers/settings_provider.dart';
import '../dashboard/dashboard_providers.dart';
import '../transactions/transaction_providers.dart';
import 'export_screen.dart';
import 'import_screen.dart';

// ── Reusable text-input dialog ────────────────────────────────────────────────
// Using a StatefulWidget ensures the TextEditingController is owned by the
// dialog's widget tree and disposed after the dismiss animation completes,
// avoiding "ChangeNotifier used after dispose" errors in debug builds.

class _TextInputDialog extends StatefulWidget {
  final String title;
  final String confirmLabel;
  final String? initialText;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final InputDecoration decoration;
  final TextCapitalization textCapitalization;

  const _TextInputDialog({
    required this.title,
    required this.confirmLabel,
    this.initialText,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    required this.decoration,
    this.textCapitalization = TextCapitalization.none,
  });

  @override
  State<_TextInputDialog> createState() => _TextInputDialogState();
}

class _TextInputDialogState extends State<_TextInputDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        keyboardType: widget.keyboardType,
        inputFormatters: widget.inputFormatters,
        decoration: widget.decoration,
        autofocus: true,
        textCapitalization: widget.textCapitalization,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}

// ── SettingsScreen ────────────────────────────────────────────────────────────

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(appSettingsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (settings) => ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            _sectionHeader('Financial Period', theme),
            _SettingsCard(
              children: [
                ListTile(
                  leading: const Icon(Icons.event_repeat_outlined),
                  title: const Text('Cut-off Day'),
                  subtitle: Text(
                    'Day ${settings.cutoffDay} of each month — periods align to your salary cycle',
                    style: TextStyle(
                      color: theme.colorScheme.onSurface.withOpacity(0.55),
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showCutoffDayDialog(context, settings.cutoffDay),
                ),
              ],
            ),

            _sectionHeader('Cash & Net Worth', theme),
            _SettingsCard(
              children: [
                ListTile(
                  leading: const Icon(Icons.account_balance_wallet_outlined),
                  title: const Text('Opening Cash Balance'),
                  subtitle: Text(
                    formatRupiah(settings.openingCashBalance),
                    style: TextStyle(
                      color: theme.colorScheme.onSurface.withOpacity(0.55),
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showOpeningBalanceDialog(
                    context,
                    settings.openingCashBalance,
                  ),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.today_outlined),
                  title: const Text('Opening Balance Date'),
                  subtitle: Text(
                    formatTableDate(
                      DateTime.parse(settings.openingBalanceDate),
                    ),
                    style: TextStyle(
                      color: theme.colorScheme.onSurface.withOpacity(0.55),
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showOpeningBalanceDatePicker(
                    context,
                    settings.openingBalanceDate,
                  ),
                ),
              ],
            ),

            _sectionHeader('Appearance', theme),
            _SettingsCard(
              children: [
                ListTile(
                  leading: const Icon(Icons.palette_outlined),
                  title: const Text('Theme'),
                  trailing: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'light', label: Text('Light')),
                      ButtonSegment(value: 'dark', label: Text('Dark')),
                    ],
                    selected: {settings.theme},
                    style: ButtonStyle(
                      visualDensity: VisualDensity.compact,
                    ),
                    onSelectionChanged: (selected) async {
                      final db = ref.read(databaseProvider);
                      await db.settingsDao.setTheme(selected.first);
                      ref.invalidate(appSettingsProvider);
                    },
                  ),
                ),
              ],
            ),

            _sectionHeader('Categories', theme),
            _SettingsCard(
              children: [
                ListTile(
                  leading: const Icon(Icons.category_outlined),
                  title: const Text('Categories'),
                  subtitle: Text(
                    'Manage income and expense categories',
                    style: TextStyle(
                      color: theme.colorScheme.onSurface.withOpacity(0.55),
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const CategoriesManagementPage(),
                    ),
                  ),
                ),
              ],
            ),

            _sectionHeader('Data', theme),
            _SettingsCard(
              children: [
                ListTile(
                  leading: const Icon(Icons.upload_file_outlined),
                  title: const Text('Import Data'),
                  subtitle: Text(
                    'Bulk-import transactions from an Excel file',
                    style: TextStyle(
                      color: theme.colorScheme.onSurface.withOpacity(0.55),
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ImportDataScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.download_outlined),
                  title: const Text('Export Data'),
                  subtitle: Text(
                    'Export transactions, investments and goals to Excel',
                    style: TextStyle(
                      color: theme.colorScheme.onSurface.withOpacity(0.55),
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ExportDataScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: Icon(
                    Icons.delete_sweep_outlined,
                    color: AppColors.expense,
                  ),
                  title: Text(
                    'Reset Financial Records',
                    style: TextStyle(color: AppColors.expense),
                  ),
                  subtitle: Text(
                    'Delete all transactions, investments, goals, budgets and '
                    'spending plans. Categories and settings are kept.',
                    style: TextStyle(
                      color: theme.colorScheme.onSurface.withOpacity(0.55),
                    ),
                  ),
                  onTap: _confirmReset,
                ),
              ],
            ),

            _sectionHeader('About', theme),
            _SettingsCard(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outlined),
                  title: const Text('FinLife 0.1.0'),
                  subtitle: Text(
                    'Track now, Discipline Forever',
                    style: TextStyle(
                      color: theme.colorScheme.onSurface.withOpacity(0.55),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Wipes every financial record, keeping the category taxonomy and
  /// settings so the user can import a corrected spreadsheet straight back in.
  ///
  /// Two-step confirmation on purpose: this is unrecoverable, and the offer to
  /// export first is the only safety net there is.
  Future<void> _confirmReset() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset financial records?'),
        content: const Text(
          'This permanently deletes every transaction, investment, goal, '
          'budget and spending plan.\n\n'
          'Your categories, sub-categories and settings are kept, so you can '
          'import data straight back in.\n\n'
          'This cannot be undone. Export first if you want a copy.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx, false);
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ExportDataScreen(),
                ),
              );
            },
            child: const Text('Export first'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.expense),
            child: const Text('Delete everything'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await ref.read(databaseProvider).resetFinancialRecords();
      if (!mounted) return;
      // Everything downstream of the database is now stale.
      ref.invalidate(transactionsForPeriodProvider);
      ref.invalidate(transactionKpisProvider);
      ref.invalidate(dashboardKpisProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Financial records deleted.')),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not reset: $e')),
        );
      }
    }
  }

  Widget _sectionHeader(String title, ThemeData theme) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
        child: Text(
          title.toUpperCase(),
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.primary,
            letterSpacing: 1.1,
          ),
        ),
      );

  Future<void> _showCutoffDayDialog(
    BuildContext context,
    int currentDay,
  ) async {
    int selected = currentDay;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Cut-off Day'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButton<int>(
                value: selected,
                isExpanded: true,
                items: List.generate(
                  28,
                  (i) => DropdownMenuItem(value: i + 1, child: Text('Day ${i + 1}')),
                ),
                onChanged: (v) {
                  if (v != null) setDialogState(() => selected = v);
                },
              ),
              if (selected != currentDay) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline,
                          size: 16, color: Colors.blue.shade700),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'All existing transactions will be reassigned to the '
                          'correct period for the new cut-off day. '
                          'Original transaction dates are not changed.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue.shade900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: selected == currentDay
                  ? null
                  : () => Navigator.of(ctx).pop(true),
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true && mounted) {
      final nav = Navigator.of(context);
      final messenger = ScaffoldMessenger.of(context);

      // Show a progress indicator while reassigning
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 20),
              Text('Reassigning periods…'),
            ],
          ),
        ),
      );

      try {
        final db = ref.read(databaseProvider);
        final count = await CutoffChangeService(db)
            .reassignAllTransactions(selected);

        nav.pop(); // dismiss progress dialog

        // Invalidate all providers that depend on period codes or settings
        ref.invalidate(appSettingsProvider);
        ref.invalidate(currentPeriodCodeProvider);
        ref.invalidate(transactionsForPeriodProvider);
        ref.invalidate(transactionKpisProvider);

        messenger.showSnackBar(
          SnackBar(
            content: Text(
              count == 0
                  ? 'Cut-off day updated. No transactions to reassign.'
                  : 'Cut-off day updated. $count transaction${count == 1 ? '' : 's'} reassigned.',
            ),
          ),
        );
      } catch (e) {
        nav.pop(); // dismiss progress dialog
        messenger.showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _showOpeningBalanceDialog(
    BuildContext context,
    int currentBalance,
  ) async {
    final text = await showDialog<String>(
      context: context,
      builder: (_) => _TextInputDialog(
        title: 'Opening Cash Balance',
        confirmLabel: 'Save',
        initialText: currentBalance == 0 ? '' : formatNumber(currentBalance),
        keyboardType: TextInputType.number,
        inputFormatters: [ThousandsSeparatorInputFormatter()],
        decoration: const InputDecoration(
          prefixText: 'Rp ',
          hintText: '0',
          border: OutlineInputBorder(),
        ),
      ),
    );

    if (text != null && mounted) {
      final amount = int.tryParse(text.replaceAll('.', '')) ?? 0;
      final db = ref.read(databaseProvider);
      await db.settingsDao.setOpeningCashBalance(amount);
      ref.invalidate(appSettingsProvider);
    }
  }

  Future<void> _showOpeningBalanceDatePicker(
    BuildContext context,
    String currentDateIso,
  ) async {
    final initial = DateTime.tryParse(currentDateIso) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null && mounted) {
      final iso = picked.toIso8601String().substring(0, 10);
      final db = ref.read(databaseProvider);
      await db.settingsDao.setOpeningBalanceDate(iso);
      ref.invalidate(appSettingsProvider);
    }
  }
}

// ── Shared card wrapper ───────────────────────────────────────────────────────

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;

  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: children,
          ),
        ),
      );
}

// ── CategoriesManagementPage ──────────────────────────────────────────────────

class CategoriesManagementPage extends ConsumerStatefulWidget {
  const CategoriesManagementPage({super.key});

  @override
  ConsumerState<CategoriesManagementPage> createState() =>
      _CategoriesManagementPageState();
}

class _CategoriesManagementPageState
    extends ConsumerState<CategoriesManagementPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String get _currentType =>
      _tabController.index == 0 ? 'INCOME' : 'EXPENSE';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Income'),
            Tab(text: 'Expense'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddCategoryDialog(context),
        child: const Icon(Icons.add),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _CategoryList(type: 'INCOME', key: const ValueKey('INCOME')),
          _CategoryList(type: 'EXPENSE', key: const ValueKey('EXPENSE')),
        ],
      ),
    );
  }

  Future<void> _showAddCategoryDialog(BuildContext context) async {
    final text = await showDialog<String>(
      context: context,
      builder: (_) => _TextInputDialog(
        title: 'New ${_currentType == 'INCOME' ? 'Income' : 'Expense'} Category',
        confirmLabel: 'Add',
        decoration: const InputDecoration(
          labelText: 'Category name',
          border: OutlineInputBorder(),
        ),
        textCapitalization: TextCapitalization.words,
      ),
    );

    if (text != null && text.trim().isNotEmpty && mounted) {
      final db = ref.read(databaseProvider);
      final id = 'cat_${DateTime.now().millisecondsSinceEpoch}';
      await db.customStatement(
        'INSERT OR IGNORE INTO categories(category_id, name, type, is_active) VALUES(?,?,?,1)',
        [id, text.trim(), _currentType],
      );
      setState(() {});
    }
  }
}

// ── _CategoryList ─────────────────────────────────────────────────────────────

class _CategoryList extends ConsumerStatefulWidget {
  final String type;

  const _CategoryList({required this.type, super.key});

  @override
  ConsumerState<_CategoryList> createState() => _CategoryListState();
}

class _CategoryListState extends ConsumerState<_CategoryList> {
  final Set<String> _expanded = {};

  Future<List<Map<String, dynamic>>> _loadCategories() async {
    final db = ref.read(databaseProvider);
    final rows = await db
        .customSelect(
          'SELECT category_id, name, is_active, spending_bucket '
          'FROM categories WHERE type = ? ORDER BY name',
          variables: [Variable(widget.type)],
        )
        .get();
    return rows
        .map(
          (r) => {
            'id': r.read<String>('category_id'),
            'name': r.read<String>('name'),
            'is_active': r.read<int>('is_active'),
            'bucket': r.read<String?>('spending_bucket'),
          },
        )
        .toList();
  }

  Future<List<Map<String, dynamic>>> _loadSubcategories(String catId) async {
    final db = ref.read(databaseProvider);
    final rows = await db
        .customSelect(
          'SELECT subcategory_id, name, is_active, spending_bucket '
          'FROM subcategories WHERE category_id = ? ORDER BY name',
          variables: [Variable(catId)],
        )
        .get();
    return rows
        .map(
          (r) => {
            'id': r.read<String>('subcategory_id'),
            'name': r.read<String>('name'),
            'is_active': r.read<int>('is_active'),
            'bucket': r.read<String?>('spending_bucket'),
          },
        )
        .toList();
  }

  /// Sets the needs/wants default for a category or subcategory.
  ///
  /// This is the same value the dashboard's Adjust sheet writes — surfaced
  /// here because Settings is where people look for a setting.
  Future<void> _setBucket({
    String? categoryId,
    String? subcategoryId,
    required String? bucket,
  }) async {
    await ref.read(databaseProvider).spendingBucketDao.setBucket(
          categoryId: categoryId,
          subcategoryId: subcategoryId,
          bucket: bucket,
        );
    if (mounted) setState(() {});
  }

  /// Menu entries for changing a bucket, omitting the one already in effect.
  List<PopupMenuEntry<String>> _bucketMenuItems(String? current) => [
        for (final b in ['NEEDS', 'WANTS'])
          if (b != current)
            PopupMenuItem(
              value: 'bucket_$b',
              child: Text('Mark as ${b == 'NEEDS' ? 'Needs' : 'Wants'}'),
            ),
        if (current != null)
          const PopupMenuItem(
            value: 'bucket_NONE',
            child: Text('Clear classification'),
          ),
      ];

  Future<bool> _hasTx(String catId) async {
    final db = ref.read(databaseProvider);
    final row = await db
        .customSelect(
          'SELECT COUNT(*) AS cnt FROM transactions WHERE category_id = ?',
          variables: [Variable(catId)],
        )
        .getSingle();
    return row.read<int>('cnt') > 0;
  }

  Future<void> _toggleCategory(String id, int isActive) async {
    if (isActive == 1) {
      final inUse = await _hasTx(id);
      if (inUse && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Deactivate categories that are in use.'),
          ),
        );
        return;
      }
    }
    final db = ref.read(databaseProvider);
    await db.customStatement(
      'UPDATE categories SET is_active = ?, updated_at = ? WHERE category_id = ?',
      [isActive == 1 ? 0 : 1, DateTime.now().toIso8601String(), id],
    );
    setState(() {});
  }

  Future<void> _toggleSubcategory(String id, int isActive) async {
    final db = ref.read(databaseProvider);
    await db.customStatement(
      'UPDATE subcategories SET is_active = ? WHERE subcategory_id = ?',
      [isActive == 1 ? 0 : 1, id],
    );
    setState(() {});
  }

  Future<void> _showRenameDialog(
    BuildContext context,
    String id,
    String currentName,
  ) async {
    final text = await showDialog<String>(
      context: context,
      builder: (_) => _TextInputDialog(
        title: 'Rename Category',
        confirmLabel: 'Save',
        initialText: currentName,
        decoration: const InputDecoration(
          labelText: 'Category name',
          border: OutlineInputBorder(),
        ),
        textCapitalization: TextCapitalization.words,
      ),
    );
    if (text != null && text.trim().isNotEmpty && mounted) {
      final db = ref.read(databaseProvider);
      await db.customStatement(
        'UPDATE categories SET name = ? WHERE category_id = ?',
        [text.trim(), id],
      );
      setState(() {});
    }
  }

  Future<void> _showAddSubcategoryDialog(
    BuildContext context,
    String catId,
  ) async {
    final text = await showDialog<String>(
      context: context,
      builder: (_) => const _TextInputDialog(
        title: 'New Sub-category',
        confirmLabel: 'Add',
        decoration: InputDecoration(
          labelText: 'Sub-category name',
          border: OutlineInputBorder(),
        ),
        textCapitalization: TextCapitalization.words,
      ),
    );
    if (text != null && text.trim().isNotEmpty && mounted) {
      final db = ref.read(databaseProvider);
      final id = 'sub_${DateTime.now().millisecondsSinceEpoch}';
      await db.customStatement(
        'INSERT OR IGNORE INTO subcategories(subcategory_id, category_id, name, is_active) VALUES(?,?,?,1)',
        [id, catId, text.trim()],
      );
      setState(() {});
    }
  }

  Future<void> _showRenameSubcategoryDialog(
    BuildContext context,
    String id,
    String currentName,
  ) async {
    final text = await showDialog<String>(
      context: context,
      builder: (_) => _TextInputDialog(
        title: 'Rename Sub-category',
        confirmLabel: 'Save',
        initialText: currentName,
        decoration: const InputDecoration(
          labelText: 'Sub-category name',
          border: OutlineInputBorder(),
        ),
        textCapitalization: TextCapitalization.words,
      ),
    );
    if (text != null && text.trim().isNotEmpty && mounted) {
      final db = ref.read(databaseProvider);
      await db.customStatement(
        'UPDATE subcategories SET name = ? WHERE subcategory_id = ?',
        [text.trim(), id],
      );
      setState(() {});
    }
  }

  Future<void> _confirmDeleteCategory(
    BuildContext context,
    String id,
    String name,
  ) async {
    final inUse = await _hasTx(id);
    if (!mounted) return;
    if (inUse) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '"$name" has transactions — deactivate it instead of deleting.',
          ),
        ),
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text(
          'Delete "$name"? Any sub-categories will also be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      final db = ref.read(databaseProvider);
      await db.customStatement(
        'DELETE FROM subcategories WHERE category_id = ?',
        [id],
      );
      await db.customStatement(
        'DELETE FROM categories WHERE category_id = ?',
        [id],
      );
      setState(() {});
    }
  }

  Future<void> _confirmDeleteSubcategory(
    BuildContext context,
    String id,
    String name,
  ) async {
    final db = ref.read(databaseProvider);
    final row = await db.customSelect(
      'SELECT COUNT(*) AS cnt FROM transactions WHERE subcategory_id = ?',
      variables: [Variable(id)],
    ).getSingle();
    final inUse = row.read<int>('cnt') > 0;
    if (!mounted) return;
    if (inUse) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '"$name" has transactions — deactivate it instead of deleting.',
          ),
        ),
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Sub-category'),
        content: Text('Delete "$name"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await db.customStatement(
        'DELETE FROM subcategories WHERE subcategory_id = ?',
        [id],
      );
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _loadCategories(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final categories = snap.data ?? [];
        if (categories.isEmpty) {
          return Center(
            child: Text(
              'No ${widget.type == 'INCOME' ? 'income' : 'expense'} categories yet.',
              style: TextStyle(
                color: theme.colorScheme.onSurface.withOpacity(0.55),
              ),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 80),
          itemCount: categories.length,
          itemBuilder: (ctx, i) {
            final cat = categories[i];
            final catId = cat['id'] as String;
            final catName = cat['name'] as String;
            final isActive = cat['is_active'] as int;
            final isExpanded = _expanded.contains(catId);

            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  ListTile(
                    title: Text(
                      catName,
                      style: TextStyle(
                        color: isActive == 1
                            ? null
                            : theme.colorScheme.onSurface.withOpacity(0.4),
                        decoration: isActive == 1
                            ? null
                            : TextDecoration.lineThrough,
                      ),
                    ),
                    // Only expense categories carry a bucket; income is never
                    // classified, so the badge would be meaningless there.
                    subtitle: widget.type == 'EXPENSE'
                        ? _BucketBadge(bucket: cat['bucket'] as String?)
                        : null,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert, size: 20),
                          onSelected: (action) {
                            if (action == 'rename') {
                              _showRenameDialog(context, catId, catName);
                            } else if (action == 'delete') {
                              _confirmDeleteCategory(context, catId, catName);
                            } else if (action.startsWith('bucket_')) {
                              final b = action.substring(7);
                              _setBucket(
                                categoryId: catId,
                                bucket: b == 'NONE' ? null : b,
                              );
                            }
                          },
                          itemBuilder: (_) => [
                            const PopupMenuItem(
                              value: 'rename',
                              child: Text('Rename'),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Text('Delete'),
                            ),
                            if (widget.type == 'EXPENSE') ...[
                              const PopupMenuDivider(),
                              ..._bucketMenuItems(cat['bucket'] as String?),
                            ],
                          ],
                        ),
                        Switch(
                          value: isActive == 1,
                          onChanged: (_) => _toggleCategory(catId, isActive),
                        ),
                        IconButton(
                          icon: Icon(
                            isExpanded
                                ? Icons.expand_less
                                : Icons.expand_more,
                            size: 20,
                          ),
                          onPressed: () => setState(() {
                            if (isExpanded) {
                              _expanded.remove(catId);
                            } else {
                              _expanded.add(catId);
                            }
                          }),
                        ),
                      ],
                    ),
                  ),
                  if (isExpanded)
                    FutureBuilder<List<Map<String, dynamic>>>(
                      future: _loadSubcategories(catId),
                      builder: (ctx, subSnap) {
                        if (subSnap.connectionState ==
                            ConnectionState.waiting) {
                          return const Padding(
                            padding: EdgeInsets.all(8),
                            child: LinearProgressIndicator(),
                          );
                        }
                        final subs = subSnap.data ?? [];
                        return Column(
                          children: [
                            const Divider(height: 1, indent: 16),
                            ...subs.map(
                              (sub) {
                                final subId = sub['id'] as String;
                                final subName = sub['name'] as String;
                                final subActive = sub['is_active'] as int;
                                return ListTile(
                                  contentPadding: const EdgeInsets.only(
                                    left: 32,
                                    right: 8,
                                  ),
                                  leading: const Icon(
                                      Icons.subdirectory_arrow_right,
                                      size: 16),
                                  title: Text(
                                    subName,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: subActive == 1
                                          ? null
                                          : theme.colorScheme.onSurface
                                              .withOpacity(0.4),
                                      decoration: subActive == 1
                                          ? null
                                          : TextDecoration.lineThrough,
                                    ),
                                  ),
                                  // The subcategory's own bucket overrides its
                                  // category's, which is where the real
                                  // classification lives.
                                  subtitle: widget.type == 'EXPENSE'
                                      ? _BucketBadge(
                                          bucket: sub['bucket'] as String?,
                                          inheritedFrom:
                                              cat['bucket'] as String?,
                                        )
                                      : null,
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      PopupMenuButton<String>(
                                        icon: const Icon(Icons.more_vert,
                                            size: 20),
                                        onSelected: (action) {
                                          if (action == 'rename') {
                                            _showRenameSubcategoryDialog(
                                                context, subId, subName);
                                          } else if (action == 'delete') {
                                            _confirmDeleteSubcategory(
                                                context, subId, subName);
                                          } else if (action
                                              .startsWith('bucket_')) {
                                            final b = action.substring(7);
                                            _setBucket(
                                              subcategoryId: subId,
                                              bucket: b == 'NONE' ? null : b,
                                            );
                                          }
                                        },
                                        itemBuilder: (_) => [
                                          const PopupMenuItem(
                                            value: 'rename',
                                            child: Text('Rename'),
                                          ),
                                          const PopupMenuItem(
                                            value: 'delete',
                                            child: Text('Delete'),
                                          ),
                                          if (widget.type == 'EXPENSE') ...[
                                            const PopupMenuDivider(),
                                            ..._bucketMenuItems(
                                                sub['bucket'] as String?),
                                          ],
                                        ],
                                      ),
                                      Switch(
                                        value: subActive == 1,
                                        onChanged: (_) => _toggleSubcategory(
                                            subId, subActive),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                            ListTile(
                              contentPadding:
                                  const EdgeInsets.only(left: 32, right: 8),
                              leading: Icon(
                                Icons.add_circle_outline,
                                size: 18,
                                color: theme.colorScheme.primary,
                              ),
                              title: Text(
                                'Add sub-category',
                                style: TextStyle(
                                  color: theme.colorScheme.primary,
                                  fontSize: 13,
                                ),
                              ),
                              onTap: () =>
                                  _showAddSubcategoryDialog(context, catId),
                            ),
                          ],
                        );
                      },
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// ── Bucket badge ──────────────────────────────────────────────────────────────

/// Shows the needs/wants default for a category or sub-category.
///
/// A sub-category with no bucket of its own falls back to its parent's, and
/// says so — otherwise "Unclassified" would be a lie whenever the category
/// above it classifies perfectly well.
class _BucketBadge extends StatelessWidget {
  final String? bucket;

  /// The parent category's bucket, when rendering a sub-category.
  final String? inheritedFrom;

  const _BucketBadge({required this.bucket, this.inheritedFrom});

  @override
  Widget build(BuildContext context) {
    final effective = bucket ?? inheritedFrom;
    final isInherited = bucket == null && inheritedFrom != null;

    final (Color color, String label) = switch (effective) {
      'NEEDS' => (AppColors.investment, 'Needs'),
      'WANTS' => (AppColors.warning, 'Wants'),
      _ => (Colors.grey, 'Unclassified'),
    };

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
          if (isInherited) ...[
            const SizedBox(width: 6),
            Text(
              'from category',
              style: TextStyle(
                fontSize: 10,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.45),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
