import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../core/database/app_database.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../providers/database_provider.dart';
import 'grocery_providers.dart';

const kGroceryUnits = ['pcs', 'pack', 'kg', 'g', 'liter', 'ml'];

class GroceryForm extends ConsumerStatefulWidget {
  final String? editId;

  const GroceryForm({super.key, this.editId});

  @override
  ConsumerState<GroceryForm> createState() => _GroceryFormState();
}

class _GroceryFormState extends ConsumerState<GroceryForm> {
  final _formKey = GlobalKey<FormState>();
  final _uuid = const Uuid();

  final _nameCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController(text: '1');
  final _priceCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  String _unit = 'pcs';
  DateTime? _expiryDate;
  bool _loading = false;
  bool _saving = false;

  bool get _isEditing => widget.editId != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) _load();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _categoryCtrl.dispose();
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final item = await ref.read(databaseProvider).groceryDao.getById(
          widget.editId!,
        );
    if (item == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    _nameCtrl.text = item.name;
    _categoryCtrl.text = item.category ?? '';
    _qtyCtrl.text = _trimZeros(item.quantity);
    _priceCtrl.text =
        item.unitPrice != null ? formatNumber(item.unitPrice!) : '';
    _notesCtrl.text = item.notes ?? '';
    _unit = kGroceryUnits.contains(item.unit) ? item.unit : kGroceryUnits.first;
    _expiryDate =
        item.expiryDate != null ? fromIsoDate(item.expiryDate!) : null;
    if (mounted) setState(() => _loading = false);
  }

  static String _trimZeros(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  /// Leaves the form. Navigating here with `go` leaves no back stack, so fall
  /// back to the stock list rather than popping nothing.
  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/grocery');
    }
  }

  Future<void> _pickExpiry() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _expiryDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      final db = ref.read(databaseProvider);
      final now = DateTime.now().toIso8601String();
      final qty = double.parse(_qtyCtrl.text.replaceAll(',', '.'));
      final price = parseRupiah(_priceCtrl.text);
      final category = _categoryCtrl.text.trim();
      final notes = _notesCtrl.text.trim();

      if (_isEditing) {
        final existing = await db.groceryDao.getById(widget.editId!);
        await db.groceryDao.updateItem(
          GroceryItemsTableCompanion(
            groceryItemId: Value(widget.editId!),
            name: Value(_nameCtrl.text.trim()),
            category: Value(category.isEmpty ? null : category),
            quantity: Value(qty),
            unit: Value(_unit),
            unitPrice: Value(price),
            purchaseDate: Value(existing?.purchaseDate),
            expiryDate:
                Value(_expiryDate == null ? null : toIsoDate(_expiryDate!)),
            notes: Value(notes.isEmpty ? null : notes),
            createdAt: Value(existing?.createdAt ?? now),
            updatedAt: Value(now),
          ),
        );
      } else {
        await db.groceryDao.insertItem(
          GroceryItemsTableCompanion.insert(
            groceryItemId: _uuid.v4(),
            name: _nameCtrl.text.trim(),
            category: Value(category.isEmpty ? null : category),
            quantity: qty,
            unit: _unit,
            unitPrice: Value(price),
            purchaseDate: Value(toIsoDate(DateTime.now())),
            expiryDate:
                Value(_expiryDate == null ? null : toIsoDate(_expiryDate!)),
            notes: Value(notes.isEmpty ? null : notes),
            createdAt: now,
            updatedAt: now,
          ),
        );
      }

      ref.invalidate(groceryItemsProvider);
      ref.invalidate(groceryCategoriesProvider);
      if (mounted) _close();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categoriesAsync = ref.watch(groceryCategoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Item' : 'Add Item'),
        backgroundColor: theme.colorScheme.surface,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
          onPressed: _saving ? null : _close,
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Item name *',
                      border: OutlineInputBorder(),
                    ),
                    textCapitalization: TextCapitalization.sentences,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Name is required'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          controller: _qtyCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Quantity *',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9.,]'),
                            ),
                          ],
                          validator: (v) {
                            final n = double.tryParse(
                              (v ?? '').replaceAll(',', '.'),
                            );
                            if (n == null) return 'Enter a number';
                            if (n <= 0) return 'Must be > 0';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: DropdownButtonFormField<String>(
                          initialValue: _unit,
                          decoration: const InputDecoration(
                            labelText: 'Unit',
                            border: OutlineInputBorder(),
                          ),
                          items: kGroceryUnits
                              .map(
                                (u) => DropdownMenuItem(
                                  value: u,
                                  child: Text(u),
                                ),
                              )
                              .toList(),
                          onChanged: (v) =>
                              setState(() => _unit = v ?? kGroceryUnits.first),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _priceCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Unit price (optional)',
                      prefixText: 'Rp ',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [ThousandsSeparatorInputFormatter()],
                  ),
                  const SizedBox(height: 16),
                  categoriesAsync.when(
                    loading: () => _categoryField(const []),
                    error: (_, __) => _categoryField(const []),
                    data: _categoryField,
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    onTap: _pickExpiry,
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Expiry date (optional)',
                        border: const OutlineInputBorder(),
                        suffixIcon: _expiryDate == null
                            ? const Icon(Icons.calendar_today, size: 18)
                            : IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () =>
                                    setState(() => _expiryDate = null),
                              ),
                      ),
                      child: Text(
                        _expiryDate == null
                            ? 'Not set'
                            : formatTableDate(_expiryDate!),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _notesCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Notes (optional)',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _saving ? null : _close,
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: FilledButton(
                          onPressed: _saving ? null : _save,
                          child: _saving
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  _isEditing
                                      ? 'Save Changes'
                                      : 'Add to Stock',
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

  Widget _categoryField(List<String> known) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _categoryCtrl,
          decoration: const InputDecoration(
            labelText: 'Category (optional)',
            border: OutlineInputBorder(),
          ),
          textCapitalization: TextCapitalization.sentences,
        ),
        if (known.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: known
                .map(
                  (c) => ActionChip(
                    label: Text(c, style: const TextStyle(fontSize: 12)),
                    onPressed: () => setState(() => _categoryCtrl.text = c),
                  ),
                )
                .toList(),
          ),
        ],
      ],
    );
  }
}
