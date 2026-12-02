import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/settings_table.dart';

class SettingsDao extends DatabaseAccessor<AppDatabase> {
  SettingsDao(super.db);

  Future<String?> getValue(String key) async {
    final row = await (select(db.settingsTable)
          ..where((t) => t.settingKey.equals(key)))
        .getSingleOrNull();
    return row?.settingValue;
  }

  Future<void> setValue(String key, String value) async {
    await db.customStatement(
      'INSERT OR REPLACE INTO settings(setting_key, setting_value) VALUES(?, ?)',
      [key, value],
    );
  }

  Future<int> getCutoffDay() async {
    final v = await getValue('cut_off_day');
    return v != null ? int.parse(v) : 25;
  }

  Future<int> getOpeningCashBalance() async {
    final v = await getValue('opening_cash_balance');
    return v != null ? int.parse(v) : 0;
  }

  Future<String> getOpeningBalanceDate() async {
    final v = await getValue('opening_balance_date');
    return v ?? DateTime.now().toIso8601String().substring(0, 10);
  }

  Future<String> getTheme() async {
    final v = await getValue('theme');
    return v ?? 'light';
  }

  Future<void> setCutoffDay(int day) => setValue('cut_off_day', day.toString());

  Future<void> setOpeningCashBalance(int amount) =>
      setValue('opening_cash_balance', amount.toString());

  Future<void> setOpeningBalanceDate(String isoDate) =>
      setValue('opening_balance_date', isoDate);

  Future<void> setTheme(String theme) => setValue('theme', theme);
}
