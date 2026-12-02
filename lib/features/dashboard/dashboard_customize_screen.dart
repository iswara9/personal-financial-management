import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dashboard_layout.dart';
import 'dashboard_layout_providers.dart';

/// Drag-and-drop editor for the dashboard arrangement.
///
/// A list of rows rather than the live cards themselves: a row is the same
/// size whatever the section it stands for, which is what makes a drag
/// predictable — and it behaves identically at phone width, where six live
/// cards could not be seen at once anyway. Each row carries an explicit drag
/// handle so a desktop mouse has something to grab; the whole row is also a
/// long-press target, which is what a thumb expects.
///
/// Edits are held locally and only written on Save, so a half-finished
/// rearrangement never reaches the dashboard.
class DashboardCustomizeScreen extends ConsumerStatefulWidget {
  const DashboardCustomizeScreen({super.key});

  @override
  ConsumerState<DashboardCustomizeScreen> createState() =>
      _DashboardCustomizeScreenState();
}

class _DashboardCustomizeScreenState
    extends ConsumerState<DashboardCustomizeScreen> {
  DashboardLayout? _draft;
  bool _saving = false;

  DashboardLayout _layout(DashboardLayout saved) => _draft ?? saved;

  Future<void> _save() async {
    final draft = _draft;
    if (draft == null) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(dashboardLayoutProvider.notifier).save(draft);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save layout: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final savedAsync = ref.watch(dashboardLayoutProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: 'Discard changes',
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
        ),
        title: const Text('Customize dashboard'),
        actions: [
          TextButton(
            onPressed: _saving
                ? null
                : () => setState(() => _draft = DashboardLayout.defaults()),
            child: const Text('Reset'),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilledButton(
              onPressed: _saving || _draft == null ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save'),
            ),
          ),
        ],
      ),
      body: savedAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load layout: $e')),
        data: (saved) {
          final layout = _layout(saved);
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Text(
                  'Drag to reorder, switch off what you do not want, and set '
                  'how much width each section takes on a wide screen. On a '
                  'phone every section is full width.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ),
              Expanded(
                child: ReorderableListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                  itemCount: layout.slots.length,
                  onReorder: (oldIndex, newIndex) => setState(
                    () => _draft = layout.reorder(oldIndex, newIndex),
                  ),
                  proxyDecorator: (child, index, animation) => Material(
                    color: Colors.transparent,
                    elevation: 6,
                    borderRadius: BorderRadius.circular(12),
                    child: child,
                  ),
                  itemBuilder: (context, index) {
                    final slot = layout.slots[index];
                    return _SlotRow(
                      key: ValueKey(slot.id.key),
                      index: index,
                      slot: slot,
                      onChanged: (updated) => setState(
                        () => _draft = layout.replace(updated),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SlotRow extends StatelessWidget {
  final int index;
  final DashboardSlot slot;
  final ValueChanged<DashboardSlot> onChanged;

  const _SlotRow({
    super.key,
    required this.index,
    required this.slot,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final spec = slot.spec;
    final dimmed = !slot.visible;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 10, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ReorderableDragStartListener(
                  index: index,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(
                      Icons.drag_indicator,
                      size: 22,
                      color: cs.onSurface.withValues(alpha: 0.35),
                    ),
                  ),
                ),
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: cs.primary.withValues(alpha: dimmed ? 0.05 : 0.12),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(
                    spec.icon,
                    size: 17,
                    color: cs.primary.withValues(alpha: dimmed ? 0.4 : 1),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        spec.title,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface
                              .withValues(alpha: dimmed ? 0.45 : 1),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        spec.description,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: cs.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Switch(
                  value: slot.visible,
                  onChanged: (v) => onChanged(slot.copyWith(visible: v)),
                ),
              ],
            ),
            // Width only matters for a section that is actually shown, and
            // only for one that can be narrowed at all.
            if (slot.visible && !spec.spanLocked) ...[
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(left: 46),
                child: _SpanSelector(
                  span: slot.span,
                  onChanged: (v) => onChanged(slot.copyWith(span: v)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SpanSelector extends StatelessWidget {
  final int span;
  final ValueChanged<int> onChanged;

  const _SpanSelector({required this.span, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SegmentedButton<int>(
        segments: const [
          ButtonSegment(
            value: 1,
            label: Text('Small'),
            icon: Icon(Icons.view_column_outlined, size: 15),
          ),
          ButtonSegment(
            value: 2,
            label: Text('Medium'),
            icon: Icon(Icons.view_agenda_outlined, size: 15),
          ),
          ButtonSegment(
            value: 3,
            label: Text('Full'),
            icon: Icon(Icons.crop_16_9_outlined, size: 15),
          ),
        ],
        selected: {span.clamp(1, DashboardLayout.maxSpan)},
        onSelectionChanged: (s) => onChanged(s.first),
        showSelectedIcon: false,
        style: const ButtonStyle(
          visualDensity: VisualDensity.compact,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
  }
}
