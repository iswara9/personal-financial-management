import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'database_provider.dart';

part 'settings_provider.g.dart';

/// Typed snapshot of user-configurable settings.
class AppSettings {
  final int cutoffDay; // 1–28, default 25
  final int openingCashBalance; // rupiah
  final String openingBalanceDate; // ISO-8601 "YYYY-MM-DD"
  final String theme; // 'light' | 'dark'

  const AppSettings({
    required this.cutoffDay,
    required this.openingCashBalance,
    required this.openingBalanceDate,
    required this.theme,
  });

  AppSettings copyWith({
    int? cutoffDay,
    int? openingCashBalance,
    String? openingBalanceDate,
    String? theme,
  }) =>
      AppSettings(
        cutoffDay: cutoffDay ?? this.cutoffDay,
        openingCashBalance: openingCashBalance ?? this.openingCashBalance,
        openingBalanceDate: openingBalanceDate ?? this.openingBalanceDate,
        theme: theme ?? this.theme,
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

  return AppSettings(
    cutoffDay: cutoffDay,
    openingCashBalance: openingCashBalance,
    openingBalanceDate: openingBalanceDate,
    theme: theme,
  );
}
