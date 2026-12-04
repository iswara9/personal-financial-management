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
                  'the width and height of each section. Width applies on a '
                  'wide screen; on a phone every section is full width. On a '
                  "wide screen you can also drag a card's right or bottom "
                  'edge on the dashboard itself.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ),
              Expanded(
                child: ReorderableListView.builder(
                  // Each row already carries its own handle on the left. Left
                  // on, this adds Flutter's desktop one — a bare Icons
                  // .drag_handle — at the trailing edge as well, so every row
                  // showed two handles and the second one looked like a
                  // stray equals sign floating under the switch.
                  buildDefaultDragHandles: false,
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
            // Size only matters for a section that is actually shown, and
            // only for one that can be resized at all — the headline figures
            // and the allocation bar size themselves to their content.
            if (slot.visible && spec.resizable) ...[
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.only(left: 46, right: 4),
                child: _SizeControls(slot: slot, onChanged: onChanged),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Width and height for one section.
///
/// Both are sliders rather than preset buttons: six width steps and the full
/// height range are more choices than a row of segmented buttons can show at
/// phone width, and a slider makes the thing being chosen — a proportion and
/// a size — legible at a glance in a way six labelled buttons do not.
///
/// Laid out as two compact lines, label and value flanking the track, rather
/// than label above and value below. Stacking them cost about 60px a row,
/// which at phone height meant three sections on screen instead of six — and
/// a reorder list you have to scroll to see is a reorder list that is hard to
/// reorder.
class _SizeControls extends StatelessWidget {
  final DashboardSlot slot;
  final ValueChanged<DashboardSlot> onChanged;

  const _SizeControls({required this.slot, required this.onChanged});

  /// Shared with the resize grips on the dashboard itself.
  static const double _heightStep = DashboardLayout.heightStep;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final spec = slot.spec;

    final height = slot.effectiveHeight ?? spec.minHeight;
    final divisions =
        ((spec.maxHeight - spec.minHeight) / _heightStep).round().clamp(1, 100);

    Widget line({
      required String name,
      required String value,
      required Widget slider,
      Widget? trailing,
    }) =>
        Row(
          children: [
            SizedBox(
              width: 46,
              child: Text(
                name,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: cs.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ),
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 3,
                  overlayShape: SliderComponentShape.noOverlay,
                  thumbShape:
                      const RoundSliderThumbShape(enabledThumbRadius: 7),
                ),
                child: slider,
              ),
            ),
            SizedBox(
              width: 74,
              child: Text(
                value,
                textAlign: TextAlign.right,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: cs.onSurface.withValues(alpha: 0.85),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            // A fixed box either way, so the two tracks stay the same length
            // whether or not the reset button is showing.
            SizedBox(
              width: 26,
              child: trailing,
            ),
          ],
        );

    return Column(
      children: [
        line(
          name: 'Width',
          value: DashboardLayout.labelForSpan(slot.span),
          slider: Slider(
            key: Key('customize-width-${slot.id.key}'),
            value: slot.span.clamp(1, DashboardLayout.maxSpan).toDouble(),
            min: 1,
            max: DashboardLayout.maxSpan.toDouble(),
            divisions: DashboardLayout.maxSpan - 1,
            label: DashboardLayout.labelForSpan(slot.span),
            onChanged: (v) => onChanged(slot.copyWith(span: v.round())),
          ),
        ),
        line(
          name: 'Height',
          value: slot.hasExplicitHeight
              ? '${height.round()} px'
              : '${height.round()} default',
          slider: Slider(
            key: Key('customize-height-${slot.id.key}'),
            // The stored height is already clamped on decode, but the bounds
            // can tighten in a later build, and Slider asserts if its value
            // falls outside min..max.
            value: height.clamp(spec.minHeight, spec.maxHeight),
            min: spec.minHeight,
            max: spec.maxHeight,
            divisions: divisions,
            label: '${height.round()} px',
            onChanged: (v) => onChanged(
              slot.copyWith(height: (v / _heightStep).round() * _heightStep),
            ),
          ),
          trailing: slot.hasExplicitHeight
              ? IconButton(
                  key: Key('customize-height-reset-${slot.id.key}'),
                  icon: const Icon(Icons.restart_alt, size: 16),
                  visualDensity: VisualDensity.compact,
                  constraints:
                      const BoxConstraints.tightFor(width: 26, height: 26),
                  padding: EdgeInsets.zero,
                  tooltip: 'Back to the default height',
                  onPressed: () => onChanged(slot.copyWith(clearHeight: true)),
                )
              : null,
        ),
      ],
    );
  }
}
