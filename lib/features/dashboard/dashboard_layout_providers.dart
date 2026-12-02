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

final dashboardLayoutProvider =
    AsyncNotifierProvider<DashboardLayoutNotifier, DashboardLayout>(
  DashboardLayoutNotifier.new,
);
