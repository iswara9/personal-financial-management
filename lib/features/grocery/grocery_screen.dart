import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/provider_types.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_ui.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../providers/database_provider.dart';
import 'grocery_providers.dart';
import 'receipt_ai.dart';
import 'receipt_picker.dart';
import 'receipt_review_screen.dart';

class GroceryScreen extends ConsumerStatefulWidget {
  const GroceryScreen({super.key});

  @override
  ConsumerState<GroceryScreen> createState() => _GroceryScreenState();
}

class _GroceryScreenState extends ConsumerState<GroceryScreen> {
  final _searchCtrl = TextEditingController();
  String _search = '';
  bool _scanning = false;

  /// Null means every category. Pill filters above the table.
  String? _categoryFilter;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  /// Photo of a receipt -> reviewed list of stock items.
  ///
  /// Four steps, each able to stop the flow on its own: the key has to be
  /// there, the user has to pick a file, Claude has to read it, and the user
  /// has to accept the result. Nothing touches the database before the last.
  Future<void> _scanReceipt() async {
    final db = ref.read(databaseProvider);
    final apiKey = await db.settingsDao.getAnthropicApiKey();
    if (!mounted) return;
    if (apiKey == null) {
      await _showKeyNeededDialog();
      return;
    }

    final PickedReceipt? picked;
    try {
      picked = await pickReceiptImage();
    } on FormatException catch (e) {
      if (mounted) _snack(e.message);
      return;
    }
    if (picked == null || !mounted) return;

    setState(() => _scanning = true);
    try {
      final lines = await extractReceiptItems(
        bytes: picked.bytes,
        mediaType: picked.mediaType,
        apiKey: apiKey,
        model: ReceiptModel.fromKey(await db.settingsDao.getReceiptModel()),
      );
      if (!mounted) return;
      if (lines.isEmpty) {
        _snack('No items were found on that image. If it is a receipt, try '
            'a straighter, better-lit photo.');
        return;
      }

      final added = await Navigator.of(context).push<int>(
        MaterialPageRoute(
          builder: (_) => ReceiptReviewScreen(lines: lines),
        ),
      );
      if (!mounted || added == null) return;
      _snack('Added $added ${added == 1 ? 'item' : 'items'} to stock.');
    } on ReceiptScanException catch (e) {
      if (mounted) _snack(e.message);
    } catch (e) {
      if (mounted) _snack('Could not read that receipt: $e');
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  void _snack(String message) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(message)));

  /// Explains why this one feature asks for something, rather than just
  /// showing an error. Reading a receipt needs a vision model, and FinLife has
  /// no server to keep a key on, so it has to be the user's own.
  Future<void> _showKeyNeededDialog() async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Set up receipt scanning'),
        content: const Text(
          'Reading a receipt photo needs Claude, which means a Claude API key '
          'and a connection — the only part of FinLife that does.\n\n'
          'Add your key in Settings → Receipt scanning. It is stored on this '
          'device only, and a receipt costs about Rp 10 to read.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.go('/settings');
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(GroceryItem item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove Item'),
        content: Text('Remove "${item.name}" from stock?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(databaseProvider).groceryDao.deleteItem(item.groceryItemId);
    ref.invalidate(groceryItemsProvider);
    ref.invalidate(groceryCategoriesProvider);
  }

  @override
  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(
      groceryItemsProvider(searchText: _search.isEmpty ? null : _search),
    );

    // No floating action button: "Add item" already sits in the page header
    // and again in the tip strip, and a third copy floating over the last
    // table row was covering content rather than offering anything new.
    return Scaffold(
      body: SafeArea(
        child: itemsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: _buildBody,
        ),
      ),
    );
  }

  Widget _buildBody(List<GroceryItem> items) {
    // Grouped here rather than in the DAO: the grouping is a presentation
    // choice and the search already filters the rows, so a second query
    // would only be able to disagree with this one.
    final groups = <String, List<GroceryItem>>{};
    for (final item in items) {
      final key = (item.category == null || item.category!.trim().isEmpty)
          ? 'Uncategorised'
          : item.category!.trim();
      groups.putIfAbsent(key, () => []).add(item);
    }
    final groupNames = groups.keys.toList()..sort();

    // The two largest groups get a tile of their own beside the total; with
    // only one category the row would otherwise be a number and two blanks.
    final ranked = groupNames.toList()
      ..sort((a, b) => groups[b]!.length.compareTo(groups[a]!.length));
    final highlights = ranked.take(2).toList();

    final visible = _categoryFilter == null
        ? groupNames
        : groupNames.where((g) => g == _categoryFilter).toList();

    return PageBody(
      children: [
        PageHeader(
          title: 'Grocery stock',
          subtitle: 'Know what you already have at home.',
          actions: [
            if (canUploadReceipt)
              OutlinedButton.icon(
                key: const Key('grocery-scan-receipt'),
                onPressed: _scanning ? null : _scanReceipt,
                icon: _scanning
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.document_scanner_outlined, size: 18),
                label: Text(_scanning ? 'Reading…' : 'Scan receipt'),
              ),
            FilledButton.icon(
              onPressed: () => context.go('/grocery/new'),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add item'),
            ),
          ],
        ),
        const SizedBox(height: kGutter),
        const HeroBanner(
          headline: 'A little organisation, less guesswork.',
          body: 'Check your stock before your next grocery trip.',
          quote: 'Your pantry, at a glance.',
        ),
        const SizedBox(height: kGutter),
        _StatRow(total: items.length, groups: groups, highlights: highlights),
        const SizedBox(height: kGutter),
        _SearchAndFilters(
          controller: _searchCtrl,
          onSearch: (v) => setState(() => _search = v.trim()),
          onClear: () {
            _searchCtrl.clear();
            setState(() => _search = '');
          },
          hasText: _search.isNotEmpty,
          categories: groupNames,
          selected: _categoryFilter,
          onSelect: (c) => setState(() => _categoryFilter = c),
        ),
        const SizedBox(height: kGutter),
        if (items.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 56),
              child: _EmptyState(isSearching: _search.isNotEmpty),
            ),
          )
        else
          SectionCard(
            title: 'What you have on hand',
            trailing: Text(
              '${items.length} ${items.length == 1 ? "item" : "items"}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            contentPadding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _TableHeader(),
                for (final name in visible) ...[
                  _GroupHeader(name: name, count: groups[name]!.length),
                  for (final item in groups[name]!)
                    _GroceryTile(
                      item: item,
                      onEdit: () =>
                          context.go('/grocery/edit/${item.groceryItemId}'),
                      onDelete: () => _confirmDelete(item),
                    ),
                ],
                const SizedBox(height: 8),
              ],
            ),
          ),
        const SizedBox(height: kGutter),
        TipStrip(
          title: 'Start with the essentials you use most.',
          body: 'Keeping your stock up to date makes your next grocery trip '
              'easier.',
          action: TextButton.icon(
            onPressed: () => context.go('/grocery/new'),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add item'),
          ),
        ),

      ],
    );
  }
}

/// Total in stock, plus the two biggest categories.
class _StatRow extends StatelessWidget {
  final int total;
  final Map<String, List<GroceryItem>> groups;
  final List<String> highlights;

  const _StatRow({
    required this.total,
    required this.groups,
    required this.highlights,
  });

  @override
  Widget build(BuildContext context) {
    final tiles = <Widget>[
      StatTile(
        icon: Icons.shopping_basket_outlined,
        label: 'Items in stock',
        value: '$total',
      ),
      for (final name in highlights)
        StatTile(
          icon: Icons.category_outlined,
          iconBackground:
              AppColors.categorySoft[AppColors.accentIndexFor(name)],
          iconForeground:
              AppColors.categoryInk[AppColors.accentIndexFor(name)],
          label: name,
          value: '${groups[name]!.length}',
        ),
    ];

    return LayoutBuilder(
      builder: (context, c) {
        // Three across needs about 240px each before the figures start to
        // shrink; below that they stack rather than compress.
        if (c.maxWidth < 720) {
          return Column(
            // Stretched: stacked tiles should be one column of equal width,
            // not three cards of three widths centred under each other.
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final tile in tiles) ...[
                tile,
                if (tile != tiles.last) const SizedBox(height: 12),
              ],
            ],
          );
        }
        return Row(
          children: [
            for (final tile in tiles) ...[
              Expanded(child: tile),
              if (tile != tiles.last) const SizedBox(width: kGutter),
            ],
          ],
        );
      },
    );
  }
}

class _SearchAndFilters extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onSearch;
  final VoidCallback onClear;
  final bool hasText;
  final List<String> categories;
  final String? selected;
  final ValueChanged<String?> onSelect;

  const _SearchAndFilters({
    required this.controller,
    required this.onSearch,
    required this.onClear,
    required this.hasText,
    required this.categories,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final field = TextField(
      controller: controller,
      onChanged: onSearch,
      decoration: InputDecoration(
        hintText: 'Search stock…',
        prefixIcon: const Icon(Icons.search, size: 20),
        suffixIcon: hasText
            ? IconButton(
                icon: const Icon(Icons.clear, size: 18),
                onPressed: onClear,
              )
            : null,
      ),
    );

    final filters = PillFilters<String?>(
      selected: selected,
      onSelected: onSelect,
      options: [
        (null, 'All items'),
        for (final c in categories) (c, c),
      ],
    );

    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < 760) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [field, const SizedBox(height: 12), filters],
          );
        }
        // `filters` is a Wrap, so it needs a bound or it runs off the edge
        // instead of wrapping.
        return Row(
          children: [
            Expanded(child: field),
            const SizedBox(width: 16),
            Flexible(child: filters),
          ],
        );
      },
    );
  }
}

/// Column headings for the stock table.
class _TableHeader extends StatelessWidget {
  const _TableHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelMedium;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: theme.colorScheme.outline),
          bottom: BorderSide(color: theme.colorScheme.outline),
        ),
      ),
      child: Row(
        children: [
          Expanded(flex: 4, child: Text('Item', style: style)),
          Expanded(
            flex: 2,
            child: Text('Quantity', style: style, textAlign: TextAlign.end),
          ),
          const SizedBox(width: 44),
        ],
      ),
    );
  }
}

/// The tinted band that opens each category's rows.
class _GroupHeader extends StatelessWidget {
  final String name;
  final int count;

  const _GroupHeader({required this.name, required this.count});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final i = AppColors.accentIndexFor(name);
    final light = theme.brightness == Brightness.light;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 9, 20, 9),
      color: light
          ? AppColors.categorySoft[i].withValues(alpha: 0.45)
          : AppColors.categoryInk[i].withValues(alpha: 0.14),
      child: Row(
        children: [
          Icon(
            Icons.label_outline,
            size: 15,
            color: AppColors.categoryInk[i],
          ),
          const SizedBox(width: 8),
          Text(
            name,
            style: theme.textTheme.titleSmall?.copyWith(
              color: light ? AppColors.categoryInk[i] : null,
            ),
          ),
          const SizedBox(width: 8),
          Text('· $count items', style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool isSearching;

  const _EmptyState({required this.isSearching});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconChip(
          icon: Icons.shopping_basket_outlined,
          size: 56,
        ),
        const SizedBox(height: 16),
        Text(
          isSearching ? 'No matching items' : 'Nothing in stock yet',
          style: theme.textTheme.titleLarge,
        ),
        if (!isSearching && canUploadReceipt) ...[
          const SizedBox(height: 6),
          Text(
            'Add an item, or scan a receipt to fill it in.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
            ),
          ),
        ],
      ],
    );
  }
}

/// One stock row.
class _GroceryTile extends StatelessWidget {
  final GroceryItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _GroceryTile({
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  static String _qty(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final expiry =
        item.expiryDate != null ? fromIsoDate(item.expiryDate!) : null;
    final daysLeft =
        expiry == null ? null : expiry.difference(DateTime.now()).inDays;
    final expiringSoon = daysLeft != null && daysLeft <= 7;

    return InkWell(
      onTap: onEdit,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 11, 20, 11),
        child: Row(
          children: [
            Expanded(
              flex: 4,
              child: Row(
                children: [
                  IconChip.forName(
                    item.category ?? item.name,
                    icon: Icons.shopping_basket_outlined,
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          item.name,
                          style: theme.textTheme.titleSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (item.unitPrice != null || expiry != null) ...[
                          const SizedBox(height: 1),
                          Text(
                            [
                              if (item.unitPrice != null)
                                formatRupiah(item.unitPrice!),
                              if (expiry != null)
                                expiringSoon
                                    ? (daysLeft < 0
                                        ? 'Expired'
                                        : 'Expires in ${daysLeft}d')
                                    : 'Exp ${formatTableDate(expiry)}',
                            ].join('  ·  '),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: expiringSoon ? AppColors.expense : null,
                              fontWeight:
                                  expiringSoon ? FontWeight.w600 : null,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(
                '${_qty(item.quantity)} ${item.unit}',
                textAlign: TextAlign.end,
                style: theme.textTheme.bodyMedium,
              ),
            ),
            SizedBox(
              width: 44,
              child: PopupMenuButton<String>(
                icon: const Icon(Icons.more_horiz, size: 20),
                tooltip: 'More',
                onSelected: (v) => v == 'edit' ? onEdit() : onDelete(),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(value: 'delete', child: Text('Remove')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
