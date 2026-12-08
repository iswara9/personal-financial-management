import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'database_provider.dart';

part 'settings_provider.g.dart';

/// Typed snapshot of user-configurable settings.
class AppSettings {
  final int cutoffDay; // 1–28, default 25
  final int openingCashBalance; // rupiah
  final String openingBalanceDate; // ISO-8601 "YYYY-MM-DD"
  final String theme; // 'light' | 'dark'

  /// The Needs / Wants / Invest split the user is aiming for, as whole
  /// percentages, and whether the dashboard shows it.
  final int targetNeeds;
  final int targetWants;
  final int targetInvest;
  final bool showAllocationTarget;

  const AppSettings({
    required this.cutoffDay,
    required this.openingCashBalance,
    required this.openingBalanceDate,
    required this.theme,
    this.targetNeeds = 50,
    this.targetWants = 30,
    this.targetInvest = 20,
    this.showAllocationTarget = false,
  });

  AppSettings copyWith({
    int? cutoffDay,
    int? openingCashBalance,
    String? openingBalanceDate,
    String? theme,
    int? targetNeeds,
    int? targetWants,
    int? targetInvest,
    bool? showAllocationTarget,
  }) =>
      AppSettings(
        cutoffDay: cutoffDay ?? this.cutoffDay,
        openingCashBalance: openingCashBalance ?? this.openingCashBalance,
        openingBalanceDate: openingBalanceDate ?? this.openingBalanceDate,
        theme: theme ?? this.theme,
        targetNeeds: targetNeeds ?? this.targetNeeds,
        targetWants: targetWants ?? this.targetWants,
        targetInvest: targetInvest ?? this.targetInvest,
        showAllocationTarget:
            showAllocationTarget ?? this.showAllocationTarget,
      );

  static const defaults = AppSettings(
    cutoffDay: 25,
    openingCashBalance: 0,
    openingBalanceDate: '2026-01-01',
    theme: 'light',
  );
}

@riverpod
Future<AppSettings> appSettings(Ref ref) async {
  final db = ref.watch(databaseProvider);
  final dao = db.settingsDao;

  final cutoffDay = await dao.getCutoffDay();
  final openingCashBalance = await dao.getOpeningCashBalance();
  final openingBalanceDate = await dao.getOpeningBalanceDate();
  final theme = await dao.getTheme();
  final (targetNeeds, targetWants, targetInvest) =
      await dao.getAllocationTarget();
  final showAllocationTarget = await dao.getShowAllocationTarget();

  return AppSettings(
    cutoffDay: cutoffDay,
    openingCashBalance: openingCashBalance,
    openingBalanceDate: openingBalanceDate,
    theme: theme,
    targetNeeds: targetNeeds,
    targetWants: targetWants,
    targetInvest: targetInvest,
    showAllocationTarget: showAllocationTarget,
  );
}
