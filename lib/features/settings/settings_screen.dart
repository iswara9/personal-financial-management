import 'package:drift/drift.dart' show Variable;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_ui.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../domain/services/cutoff_change_service.dart';
import '../../providers/database_provider.dart';
import '../../providers/settings_provider.dart';
import '../dashboard/dashboard_providers.dart';
import '../grocery/receipt_ai.dart';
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

enum _ApiKeyAction { save, remove }

class _ApiKeyResult {
  final _ApiKeyAction action;

  /// Trimmed contents of the field; empty when [action] is remove.
  final String key;

  const _ApiKeyResult(this.action, [this.key = '']);
}

/// Asks for a Claude API key, used for reading receipt photos.
///
/// A StatefulWidget for the same reason as [_TextInputDialog] above: the
/// controller has to outlive the dismiss animation, and disposing it as soon
/// as showDialog returns throws "A TextEditingController was used after being
/// disposed" while the dialog is still fading out.
///
/// The field starts empty even when a key is stored. This dialog replaces
/// rather than edits, because pre-filling it would mean printing the key on
/// screen — and there is deliberately no reveal toggle, on a machine other
/// people in the house use.
/// Three whole percentages. A StatefulWidget because the controllers must
/// outlive `showDialog`'s future — see the note on [_TextInputDialog].
class _AllocationTargetDialog extends StatefulWidget {
  final int needs;
  final int wants;
  final int invest;

  const _AllocationTargetDialog({
    required this.needs,
    required this.wants,
    required this.invest,
  });

  @override
  State<_AllocationTargetDialog> createState() =>
      _AllocationTargetDialogState();
}

class _AllocationTargetDialogState extends State<_AllocationTargetDialog> {
  late final _needs = TextEditingController(text: '${widget.needs}');
  late final _wants = TextEditingController(text: '${widget.wants}');
  late final _invest = TextEditingController(text: '${widget.invest}');

  @override
  void dispose() {
    _needs.dispose();
    _wants.dispose();
    _invest.dispose();
    super.dispose();
  }

  int _read(TextEditingController c) {
    final n = int.tryParse(c.text.trim()) ?? 0;
    return n.clamp(0, 100);
  }

  Widget _field(String label, TextEditingController controller, Key key) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          key: key,
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: label,
            suffixText: '%',
            border: const OutlineInputBorder(),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final total = _read(_needs) + _read(_wants) + _read(_invest);
    return AlertDialog(
      title: const Text('Target split'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'How you would like each month to divide. The classic split is '
              '50 / 30 / 20, but the only one that matters is the one you '
              'will actually keep to.',
            ),
            const SizedBox(height: 16),
            _field('Needs', _needs, const Key('allocation-target-needs')),
            _field('Wants', _wants, const Key('allocation-target-wants')),
            _field('Invest', _invest, const Key('allocation-target-invest')),
            Text(
              total == 100 ? 'Adds up to 100%.' : 'Adds up to $total%.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: total == 100
                        ? AppColors.income
                        : AppColors.warning,
                  ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('allocation-target-save'),
          onPressed: () => Navigator.of(context).pop(
            (_read(_needs), _read(_wants), _read(_invest)),
          ),
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _ApiKeyDialog extends StatefulWidget {
  final bool hasKey;

  const _ApiKeyDialog({required this.hasKey});

  @override
  State<_ApiKeyDialog> createState() => _ApiKeyDialogState();
}

class _ApiKeyDialogState extends State<_ApiKeyDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Claude API key'),
        // Scrollable: the explanation plus a field is taller than an
        // AlertDialog gets on a short window or at a large text scale.
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Reading a receipt photo is the one FinLife feature that '
                'leaves this device: the image is sent to the Claude API, '
                'which needs your own key from platform.claude.com.\n\n'
                'The key is stored in this device\'s database only — it is '
                'never included in an export. About Rp 10 a receipt.',
              ),
              const SizedBox(height: 16),
              TextField(
                key: const Key('settings-api-key-field'),
                controller: _controller,
                autofocus: true,
                obscureText: true,
                autocorrect: false,
                enableSuggestions: false,
                decoration: InputDecoration(
                  labelText: widget.hasKey ? 'Replace key' : 'API key',
                  hintText: 'sk-ant-…',
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          if (widget.hasKey)
            TextButton(
              onPressed: () => Navigator.of(context)
                  .pop(const _ApiKeyResult(_ApiKeyAction.remove)),
              child: const Text('Remove'),
            ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(
              _ApiKeyResult(_ApiKeyAction.save, _controller.text.trim()),
            ),
            child: const Text('Save'),
          ),
        ],
      );
}

// ── SettingsScreen ────────────────────────────────────────────────────────────

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  /// Last four characters of the stored key, or null when none is stored.
  ///
  /// Only the tail is held in widget state and only the tail is ever shown:
  /// the Settings screen has no reason to have the whole key in memory, and a
  /// masked field that can be revealed is a key sitting on screen behind one
  /// tap, in a house where other people use the computer.
  String? _apiKeyHint;

  /// Which model reads receipts. Held in widget state rather than read
  /// through appSettingsProvider because it only affects this one row.
  ReceiptModel _receiptModel = ReceiptModel.haiku;

  @override
  void initState() {
    super.initState();
    _loadReceiptSettings();
  }

  Future<void> _loadReceiptSettings() async {
    final dao = ref.read(databaseProvider).settingsDao;
    final key = await dao.getAnthropicApiKey();
    final model = ReceiptModel.fromKey(await dao.getReceiptModel());
    if (!mounted) return;
    setState(() {
      _apiKeyHint = key == null
          ? null
          : '…${key.substring(key.length < 4 ? 0 : key.length - 4)}';
      _receiptModel = model;
    });
  }

  /// Takes a key, or removes the one that is stored.
  Future<void> _showApiKeyDialog(BuildContext context) async {
    final result = await showDialog<_ApiKeyResult>(
      context: context,
      builder: (_) => _ApiKeyDialog(hasKey: _apiKeyHint != null),
    );
    if (result == null) return;

    final dao = ref.read(databaseProvider).settingsDao;
    switch (result.action) {
      case _ApiKeyAction.remove:
        await dao.clearAnthropicApiKey();
      case _ApiKeyAction.save:
        // An empty field is a mis-tap, not a request to clear the key —
        // clearing has its own button.
        if (result.key.isEmpty) return;
        await dao.setAnthropicApiKey(result.key);
    }
    await _loadReceiptSettings();
  }

  Future<void> _showAllocationTargetDialog(AppSettings settings) async {
    final result = await showDialog<(int, int, int)>(
      context: context,
      builder: (_) => _AllocationTargetDialog(
        needs: settings.targetNeeds,
        wants: settings.targetWants,
        invest: settings.targetInvest,
      ),
    );
    if (result == null) return;
    await ref
        .read(databaseProvider)
        .settingsDao
        .setAllocationTarget(result.$1, result.$2, result.$3);
    ref.invalidate(appSettingsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(appSettingsProvider);

    return Scaffold(
      body: SafeArea(
        child: settingsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (settings) => PageBody(
            children: [
              const PageHeader(
                title: 'Settings',
                subtitle: 'Simple preferences for a calmer financial routine.',
              ),
              const SizedBox(height: kGutter),
              const HeroBanner(
                headline: 'Your money. Your preferences.',
                body: 'Simple choices for a more comfortable everyday '
                    'experience.',
                quote: 'A calmer tomorrow starts today.',
              ),
              const SizedBox(height: kGutter),
              // Data sits in the left column rather than full-width below the
              // two of them. The right column is the taller of the pair, so
              // leaving Data outside stranded a column-height hole beside it.
              _TwoColumn(
                left: [
                  _periodCard(settings),
                  _appearanceCard(settings),
                  _receiptCard(),
                  _dataCard(),
                ],
                right: [
                  _cashCard(settings),
                  _allocationCard(settings),
                  _categoriesCard(),
                  _adviceCard(),
                ],
              ),
              const SizedBox(height: kGutter),
              _aboutCard(),
            ],
          ),
        ),
      ),
    );
  }

  // ── Cards ────────────────────────────────────────────────────────────────

  Widget _periodCard(AppSettings settings) => SectionCard(
        icon: Icons.event_repeat_outlined,
        title: 'Financial period',
        subtitle: 'Set your monthly cycle.',
        child: Column(
          children: [
            _SettingRow(
              label: 'Cut-off day',
              description:
                  'Day ${settings.cutoffDay} of each month — aligned with '
                  'your salary cycle.',
              value: '${settings.cutoffDay}',
              onTap: () => _showCutoffDayDialog(context, settings.cutoffDay),
            ),
            const SizedBox(height: 10),
            _InfoStrip(
              'Example period: ${_examplePeriod(settings.cutoffDay)}',
            ),
          ],
        ),
      );

  Widget _cashCard(AppSettings settings) => SectionCard(
        icon: Icons.account_balance_wallet_outlined,
        title: 'Cash & net worth',
        subtitle: 'Set your starting point.',
        child: Column(
          children: [
            _SettingRow(
              label: 'Opening cash balance',
              description: 'The cash you had when you started tracking.',
              value: formatRupiah(settings.openingCashBalance),
              onTap: () => _showOpeningBalanceDialog(
                context,
                settings.openingCashBalance,
              ),
            ),
            const SizedBox(height: 10),
            _SettingRow(
              label: 'Opening balance date',
              description: 'When those records begin.',
              value: formatTableDate(fromIsoDate(settings.openingBalanceDate)),
              onTap: () => _showOpeningBalanceDatePicker(
                context,
                settings.openingBalanceDate,
              ),
            ),
          ],
        ),
      );

  Widget _allocationCard(AppSettings settings) => SectionCard(
        icon: Icons.pie_chart_outline,
        title: 'Needs · Wants · Invest',
        subtitle: 'The split you are aiming for.',
        child: Column(
          children: [
            _SettingRow(
              key: const Key('settings-allocation-target-row'),
              label: 'Target split',
              description: 'Compared against what you actually spent.',
              value: '${settings.targetNeeds} / ${settings.targetWants} / '
                  '${settings.targetInvest}',
              onTap: () => _showAllocationTargetDialog(settings),
            ),
            const SizedBox(height: 10),
            _SettingRow(
              label: 'Show the target on the dashboard',
              description: 'Prints your target beside the actual figures.',
              trailing: Switch.adaptive(
                key: const Key('settings-allocation-target-switch'),
                value: settings.showAllocationTarget,
                onChanged: (v) async {
                  await ref
                      .read(databaseProvider)
                      .settingsDao
                      .setShowAllocationTarget(v);
                  ref.invalidate(appSettingsProvider);
                },
              ),
            ),
            if (settings.targetNeeds +
                    settings.targetWants +
                    settings.targetInvest !=
                100) ...[
              const SizedBox(height: 10),
              // Not blocked, only pointed out: an 80% target is a legitimate
              // thing to aim for when the rest is already committed.
              _InfoStrip(
                'Your target adds up to '
                '${settings.targetNeeds + settings.targetWants + settings.targetInvest}%, '
                'not 100%.',
              ),
            ],
          ],
        ),
      );

  Widget _appearanceCard(AppSettings settings) => SectionCard(
        icon: Icons.palette_outlined,
        title: 'Appearance',
        subtitle: 'Choose a comfortable view.',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Theme', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 10),
            Row(
              children: [
                for (final option in const [('light', 'Light'), ('dark', 'Dark')])
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: option.$1 == 'light' ? 12 : 0,
                      ),
                      child: _ThemePreview(
                        label: option.$2,
                        dark: option.$1 == 'dark',
                        selected: settings.theme == option.$1,
                        onTap: () async {
                          await ref
                              .read(databaseProvider)
                              .settingsDao
                              .setTheme(option.$1);
                          ref.invalidate(appSettingsProvider);
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      );

  Widget _categoriesCard() => SectionCard(
        icon: Icons.category_outlined,
        title: 'Categories',
        subtitle: 'Keep your money organised.',
        child: Column(
          children: [
            _SettingRow(
              label: 'Manage categories',
              description: 'Organise your income and expense categories.',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const CategoriesManagementPage(),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Decorative, and a hint at what lives behind the row above.
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (final (i, icon) in const [
                  (0, Icons.restaurant),
                  (1, Icons.directions_car_filled_outlined),
                  (2, Icons.shopping_cart_outlined),
                  (3, Icons.home_outlined),
                  (4, Icons.bolt_outlined),
                  (5, Icons.more_horiz),
                ])
                  IconChip(
                    icon: icon,
                    background: AppColors.categorySoft[i],
                    foreground: AppColors.categoryInk[i],
                    size: 42,
                  ),
              ],
            ),
          ],
        ),
      );

  Widget _receiptCard() => SectionCard(
        icon: Icons.document_scanner_outlined,
        title: 'Receipt scanning',
        subtitle: 'Use AI to read receipt photos.',
        child: Column(
          children: [
            _SettingRow(
              key: const Key('settings-api-key'),
              label: 'Claude API key',
              description: 'Needed to read receipt photos.',
              badge: _apiKeyHint == null
                  ? const StatusBadge('Not set')
                  : StatusBadge(_apiKeyHint!, tone: StatusTone.positive),
              onTap: () => _showApiKeyDialog(context),
            ),
            const SizedBox(height: 10),
            _SettingRow(
              label: 'Reading model',
              description: _receiptModel == ReceiptModel.haiku
                  ? 'Haiku · about Rp 10 per receipt (estimate)'
                  : 'Opus · far more expensive, try it if Haiku misreads',
              trailing: SegmentedButton<ReceiptModel>(
                key: const Key('settings-receipt-model'),
                segments: [
                  for (final m in ReceiptModel.values)
                    ButtonSegment(value: m, label: Text(m.label)),
                ],
                selected: {_receiptModel},
                showSelectedIcon: false,
                style: const ButtonStyle(
                  visualDensity: VisualDensity.compact,
                ),
                onSelectionChanged: (selected) async {
                  final choice = selected.first;
                  await ref
                      .read(databaseProvider)
                      .settingsDao
                      .setReceiptModel(choice.key);
                  if (mounted) setState(() => _receiptModel = choice);
                },
              ),
            ),
          ],
        ),
      );

  Widget _adviceCard() => SectionCard(
        icon: Icons.spa_outlined,
        title: 'Make your settings work for you',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your cut-off day keeps reports aligned with your salary '
              'cycle. Your opening balance gives your records a starting '
              'point.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.65),
                  ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.light
                    ? AppColors.lightPrimarySoft
                    : AppColors.darkPrimarySoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const PullQuote(
                'Small steps, greater clarity for tomorrow.',
              ),
            ),
          ],
        ),
      );

  Widget _dataCard() => SectionCard(
        icon: Icons.save_alt_outlined,
        title: 'Data',
        subtitle: 'Manage your financial data.',
        child: Column(
          children: [
            _SettingRow(
              icon: Icons.upload_file_outlined,
              label: 'Import data',
              description: 'Bulk-import transactions from an Excel file.',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ImportDataScreen(),
                ),
              ),
            ),
            const SizedBox(height: 10),
            _SettingRow(
              icon: Icons.download_outlined,
              label: 'Export data',
              description:
                  'Export transactions, investments and goals to Excel.',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ExportDataScreen(),
                ),
              ),
            ),
            const SizedBox(height: 10),
            _SettingRow(
              icon: Icons.delete_sweep_outlined,
              label: 'Reset financial records',
              description:
                  'Deletes all transactions, investments, goals, budgets and '
                  'spending plans. Categories and settings are kept.',
              danger: true,
              trailing: OutlinedButton(
                onPressed: _confirmReset,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                ),
                child: const Text('Reset records'),
              ),
            ),
          ],
        ),
      );

  Widget _aboutCard() => SectionCard(
        icon: Icons.info_outline,
        title: 'About',
        child: Row(
          children: [
            Text('FinLife 0.1.0',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(width: 14),
            Text('Track now, Discipline Forever.',
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      );

  /// "25 Nov – 24 Dec" for a cut-off of 25, so the setting's effect is
  /// readable without doing the arithmetic.
  static String _examplePeriod(int cutoff) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, cutoff);
    final end = DateTime(now.year, now.month + 1, cutoff)
        .subtract(const Duration(days: 1));
    return '${start.day} ${months[start.month - 1]} – '
        '${end.day} ${months[end.month - 1]}';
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

/// Two balanced columns on a wide window, one stack on a narrow one.
///
/// Not a Wrap or a GridView: the cards have very different heights, and both
/// of those leave ragged gaps. Explicit columns let each side flow on its own.
class _TwoColumn extends StatelessWidget {
  final List<Widget> left;
  final List<Widget> right;

  const _TwoColumn({required this.left, required this.right});

  @override
  Widget build(BuildContext context) {
    List<Widget> spaced(List<Widget> items) => [
          for (final item in items) ...[
            item,
            if (item != items.last) const SizedBox(height: kGutter),
          ],
        ];

    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < 900) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: spaced([...left, ...right]),
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: spaced(left),
              ),
            ),
            const SizedBox(width: kGutter),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: spaced(right),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// One inset preference row: a label, an explanation, and on the right either
/// a value with a chevron or a control of its own.
class _SettingRow extends StatelessWidget {
  final String label;
  final String? description;
  final IconData? icon;

  /// Right-hand value, shown before the chevron.
  final String? value;

  /// A pill instead of a plain value.
  final Widget? badge;

  /// A full control — a segmented button, a danger button — instead of a
  /// value. Suppresses the chevron, since the row is no longer the target.
  final Widget? trailing;

  final VoidCallback? onTap;
  final bool danger;

  const _SettingRow({
    super.key,
    required this.label,
    this.description,
    this.icon,
    this.value,
    this.badge,
    this.trailing,
    this.onTap,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final light = theme.brightness == Brightness.light;
    final ink = danger ? AppColors.error : theme.colorScheme.onSurface;

    final content = Padding(
      padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 19, color: danger ? AppColors.error : null),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: theme.textTheme.titleSmall?.copyWith(color: ink),
                ),
                if (description != null) ...[
                  const SizedBox(height: 2),
                  Text(description!, style: theme.textTheme.bodySmall),
                ],
              ],
            ),
          ),
          const SizedBox(width: 14),
          if (trailing != null)
            trailing!
          else ...[
            if (badge != null)
              badge!
            else if (value != null)
              Text(value!, style: theme.textTheme.titleSmall),
            if (onTap != null) ...[
              const SizedBox(width: 6),
              Icon(
                Icons.chevron_right,
                size: 20,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
              ),
            ],
          ],
        ],
      ),
    );

    final decorated = Container(
      decoration: BoxDecoration(
        color: light ? const Color(0xFFFCFAFB) : const Color(0xFF1D151C),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: content,
    );

    if (onTap == null) return decorated;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: decorated,
      ),
    );
  }
}

/// A quiet tinted note under a setting, explaining what it produces.
class _InfoStrip extends StatelessWidget {
  final String text;

  const _InfoStrip(this.text);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final light = theme.brightness == Brightness.light;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
      decoration: BoxDecoration(
        color:
            light ? AppColors.lightPrimarySoft : AppColors.darkPrimarySoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline,
              size: 16, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: theme.textTheme.bodySmall)),
        ],
      ),
    );
  }
}

/// A miniature of the interface in each theme, as the reference shows, so
/// the choice is made by looking rather than by reading two words.
class _ThemePreview extends StatelessWidget {
  final String label;
  final bool dark;
  final bool selected;
  final VoidCallback onTap;

  const _ThemePreview({
    required this.label,
    required this.dark,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = dark ? AppColors.darkCard : const Color(0xFFF7F1F4);
    final bar = dark ? AppColors.darkPrimary : AppColors.lightPrimary;
    final line = dark
        ? Colors.white.withValues(alpha: 0.18)
        : Colors.black.withValues(alpha: 0.10);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outline,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                children: [
                  Container(
                    height: 62,
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    padding: const EdgeInsets.all(9),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(width: 26, height: 5, color: bar),
                        const SizedBox(height: 7),
                        Container(
                            width: double.infinity, height: 4, color: line),
                        const SizedBox(height: 5),
                        Container(width: 54, height: 4, color: line),
                      ],
                    ),
                  ),
                  if (selected)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check,
                          size: 12,
                          color: theme.colorScheme.onPrimary,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(label, style: theme.textTheme.titleSmall),
            ],
          ),
        ),
      ),
    );
  }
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
