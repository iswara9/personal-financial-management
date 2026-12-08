import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/database/app_database.dart';
import '../../core/models/provider_types.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../providers/database_provider.dart';
import 'grocery_form.dart' show kGroceryUnits;
import 'grocery_providers.dart';

/// Confirms what a scanned receipt put on the table before any of it is saved.
///
/// This screen exists because the reading step is a model looking at a photo:
/// it is good, not certain. Three things in particular are worth a human
/// glance — a misread price, a quantity taken from the wrong column, and the
/// household's own view of whether a line belongs in stock at all (a bag of
/// ice, a plastic bag charge). So every line arrives ticked and editable, and
/// nothing is written until the button at the bottom is pressed.
class ReceiptReviewScreen extends ConsumerStatefulWidget {
  final List<ParsedReceiptLine> lines;

  const ReceiptReviewScreen({super.key, required this.lines});

  @override
  ConsumerState<ReceiptReviewScreen> createState() =>
      _ReceiptReviewScreenState();
}

/// A line as the user is editing it. Mutable on purpose — the parsed line is
/// immutable, and this is the scratch copy.
class _Draft {
  String name;
  double quantity;
  String unit;
  int? unitPrice;
  /// Every line arrives selected: the common case is a receipt read
  /// correctly, and ticking twenty boxes to accept it would be the wrong
  /// default. Unticking is for the exceptions.
  bool include = true;

  _Draft({
    required this.name,
    required this.quantity,
    required this.unit,
    required this.unitPrice,
  });

  int? get lineTotal =>
      unitPrice == null ? null : (unitPrice! * quantity).round();
}

class _ReceiptReviewScreenState extends ConsumerState<ReceiptReviewScreen> {
  late final List<_Draft> _drafts;
  final _uuid = const Uuid();
  final _categoryCtrl = TextEditingController();
  DateTime _purchaseDate = DateTime.now();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _drafts = widget.lines
        .map((l) => _Draft(
              name: l.name,
              quantity: l.quantity,
              unit: l.unit,
              unitPrice: l.unitPrice,
            ))
        .toList();
  }

  @override
  void dispose() {
    _categoryCtrl.dispose();
    super.dispose();
  }

  List<_Draft> get _selected =>
      _drafts.where((d) => d.include).toList(growable: false);

  /// Shown so the figure can be checked against the receipt's own total. If
  /// they disagree, something was misread and the lines are worth a closer
  /// look — which is the whole point of this screen.
  int get _selectedTotal => _selected.fold(
        0,
        (sum, d) => sum + (d.lineTotal ?? 0),
      );

  Future<void> _edit(int index) async {
    final draft = _drafts[index];
    final result = await showDialog<_Draft>(
      context: context,
      builder: (_) => _EditLineDialog(draft: draft),
    );
    if (result == null) return;
    setState(() {
      draft
        ..name = result.name
        ..quantity = result.quantity
        ..unit = result.unit
        ..unitPrice = result.unitPrice;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _purchaseDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) setState(() => _purchaseDate = picked);
  }

  Future<void> _save() async {
    final chosen = _selected;
    if (chosen.isEmpty) return;
    setState(() => _saving = true);

    try {
      final now = DateTime.now().toIso8601String();
      final category = _categoryCtrl.text.trim();
      final purchased = toIsoDate(_purchaseDate);

      // One transaction for the whole receipt: a half-written receipt is
      // worse than none, because the user cannot tell which half is missing.
      await ref.read(databaseProvider).groceryDao.insertItems([
        for (final d in chosen)
          GroceryItemsTableCompanion.insert(
            groceryItemId: _uuid.v4(),
            name: d.name,
            category: Value(category.isEmpty ? null : category),
            quantity: d.quantity,
            unit: d.unit,
            unitPrice: Value(d.unitPrice),
            purchaseDate: Value(purchased),
            // Not guessed. Shelf life varies far too much between a bag of
            // rice and a litre of milk for a default to be anything but
            // wrong, and a wrong expiry date is worse than none.
            expiryDate: const Value(null),
            notes: const Value('From scanned receipt'),
            createdAt: now,
            updatedAt: now,
          ),
      ]);

      ref.invalidate(groceryItemsProvider);
      ref.invalidate(groceryCategoriesProvider);
      if (mounted) Navigator.of(context).pop(chosen.length);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.6);
    final count = _selected.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Review receipt'),
        actions: [
          TextButton(
            onPressed: _saving
                ? null
                : () => setState(() {
                      final allOn = _drafts.every((d) => d.include);
                      for (final d in _drafts) {
                        d.include = !allOn;
                      }
                    }),
            child: Text(
              _drafts.every((d) => d.include) ? 'Clear all' : 'Select all',
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.auto_awesome_outlined, size: 18, color: muted),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Read from your photo — check the prices and quantities '
                    'against the receipt before saving. Tap a line to edit it.',
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('receipt-review-category'),
                    controller: _categoryCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Category (optional)',
                      hintText: 'e.g. Dapur',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    textCapitalization: TextCapitalization.sentences,
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: _saving ? null : _pickDate,
                  icon: const Icon(Icons.event_outlined, size: 18),
                  label: Text(formatTableDate(_purchaseDate)),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.separated(
              key: const Key('receipt-review-list'),
              itemCount: _drafts.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final d = _drafts[i];
                return CheckboxListTile(
                  key: Key('receipt-line-$i'),
                  value: d.include,
                  onChanged: _saving
                      ? null
                      : (v) => setState(() => d.include = v ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    d.name,
                    style: TextStyle(
                      // Struck through rather than removed: the user can see
                      // what the receipt had and change their mind.
                      decoration: d.include ? null : TextDecoration.lineThrough,
                      color: d.include ? null : muted,
                    ),
                  ),
                  subtitle: Text(
                    [
                      '${formatQuantity(d.quantity)} ${d.unit}',
                      if (d.unitPrice != null)
                        '@ ${formatRupiah(d.unitPrice!)}'
                      else
                        'no price read',
                      if (d.lineTotal != null && d.quantity != 1)
                        '= ${formatRupiah(d.lineTotal!)}',
                    ].join('  ·  '),
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                  secondary: IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    tooltip: 'Edit line',
                    onPressed: _saving ? null : () => _edit(i),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$count of ${_drafts.length} selected',
                        style: theme.textTheme.bodySmall?.copyWith(color: muted),
                      ),
                      Text(
                        formatRupiah(_selectedTotal),
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    key: const Key('receipt-review-save'),
                    onPressed: _saving || count == 0 ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child:
                                CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.add_shopping_cart_outlined),
                    label: Text(
                      count == 0
                          ? 'Nothing selected'
                          : 'Add $count ${count == 1 ? 'item' : 'items'} to '
                              'stock',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Edits one line. Returns a detached [_Draft] carrying the new values, so
/// cancelling leaves the original untouched.
class _EditLineDialog extends StatefulWidget {
  final _Draft draft;

  const _EditLineDialog({required this.draft});

  @override
  State<_EditLineDialog> createState() => _EditLineDialogState();
}

class _EditLineDialogState extends State<_EditLineDialog> {
  late final TextEditingController _name;
  late final TextEditingController _qty;
  late final TextEditingController _price;
  late String _unit;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.draft.name);
    _qty = TextEditingController(text: formatQuantity(widget.draft.quantity));
    _price = TextEditingController(
      text: widget.draft.unitPrice == null
          ? ''
          : widget.draft.unitPrice!.toString(),
    );
    _unit = widget.draft.unit;
  }

  @override
  void dispose() {
    _name.dispose();
    _qty.dispose();
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit line'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('receipt-edit-name'),
              controller: _name,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('receipt-edit-qty'),
                    controller: _qty,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Quantity',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _unit,
                    decoration: const InputDecoration(
                      labelText: 'Unit',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      for (final u in kGroceryUnits)
                        DropdownMenuItem(value: u, child: Text(u)),
                    ],
                    onChanged: (v) => setState(() => _unit = v ?? _unit),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('receipt-edit-price'),
              controller: _price,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Unit price (Rp)',
                hintText: 'Leave blank if unknown',
                border: OutlineInputBorder(),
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
          onPressed: () {
            final name = _name.text.trim();
            if (name.isEmpty) return;
            final qty =
                double.tryParse(_qty.text.trim().replaceAll(',', '.')) ?? 1.0;
            final price = int.tryParse(_price.text.trim());
            Navigator.of(context).pop(_Draft(
              name: name,
              quantity: qty <= 0 ? 1 : qty,
              unit: _unit,
              unitPrice: price != null && price > 0 ? price : null,
            ));
          },
          child: const Text('Done'),
        ),
      ],
    );
  }
}

/// Renders 2.0 as "2" but keeps 0.5 as "0.5", so whole counts do not read
/// like weights.
String formatQuantity(double q) =>
    q == q.roundToDouble() ? q.round().toString() : q.toString();
