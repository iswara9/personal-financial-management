import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/database_provider.dart';
import 'dashboard_layout.dart';

/// Where the arrangement lives in the key/value `settings` table.
const kDashboardLayoutSettingKey = 'dashboard_layout';

/// The user's dashboard arrangement.
///
/// Written by hand rather than through `@riverpod` codegen: the layout is a
/// plain Dart class with no drift types in it, so none of the generator's
/// constraints apply, and keeping it out of build_runner means a change to the
/// dashboard never waits on a full regeneration.
class DashboardLayoutNotifier extends AsyncNotifier<DashboardLayout> {
  @override
  Future<DashboardLayout> build() async {
    final db = ref.watch(databaseProvider);
    final raw = await db.settingsDao.getValue(kDashboardLayoutSettingKey);
    return DashboardLayout.decode(raw);
  }

  /// Publishes [layout] before persisting it.
  ///
  /// The dashboard rebuilds off the in-memory state, so the user sees their
  /// arrangement the instant they save it rather than after a round trip to
  /// the database — which on web means a worker and IndexedDB.
  Future<void> save(DashboardLayout layout) async {
    state = AsyncData(layout);
    await ref
        .read(databaseProvider)
        .settingsDao
        .setValue(kDashboardLayoutSettingKey, layout.encode());
  }

  Future<void> resetToDefaults() => save(DashboardLayout.defaults());
}

/// The arrangement currently being dragged, or null when nothing is.
///
/// Resizing a card on the dashboard reflows its whole band — widths are flex
/// factors and the height belongs to the row, not the card — so the preview
/// cannot live inside the card being dragged. It stands in for the stored
/// layout while the drag lasts and is cleared when the result is saved, which
/// also keeps a drag that is still in flight out of the database.
class DashboardLayoutDragNotifier extends Notifier<DashboardLayout?> {
  @override
  DashboardLayout? build() => null;

  /// Shows [layout] in place of the stored one; null hands the page back.
  void show(DashboardLayout? layout) => state = layout;
}

final dashboardLayoutDragProvider =
    NotifierProvider<DashboardLayoutDragNotifier, DashboardLayout?>(
  DashboardLayoutDragNotifier.new,
);

final dashboardLayoutProvider =
    AsyncNotifierProvider<DashboardLayoutNotifier, DashboardLayout>(
  DashboardLayoutNotifier.new,
);
