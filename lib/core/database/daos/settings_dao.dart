import 'package:drift/drift.dart';

import '../app_database.dart';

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

  // ── Needs / Wants / Invest target ─────────────────────────────────────────
  // The split the user is aiming for, against which the dashboard shows what
  // actually happened. Stored as three whole percentages rather than one
  // string so a half-written value can never corrupt the other two.

  /// Defaults to the classic 50/30/20. Not a rule FinLife enforces anywhere —
  /// only a line to compare against.
  Future<(int needs, int wants, int invest)> getAllocationTarget() async {
    Future<int> read(String key, int fallback) async {
      final v = await getValue(key);
      final n = v == null ? null : int.tryParse(v);
      return (n == null || n < 0 || n > 100) ? fallback : n;
    }

    return (
      await read('allocation_target_needs', 50),
      await read('allocation_target_wants', 30),
      await read('allocation_target_invest', 20),
    );
  }

  Future<void> setAllocationTarget(int needs, int wants, int invest) async {
    await setValue('allocation_target_needs', needs.toString());
    await setValue('allocation_target_wants', wants.toString());
    await setValue('allocation_target_invest', invest.toString());
  }

  /// Whether the dashboard prints the target figures beside the actuals.
  /// Off by default: a target you have not thought about is a number that
  /// only makes the card busier.
  Future<bool> getShowAllocationTarget() async =>
      await getValue('show_allocation_target') == '1';

  Future<void> setShowAllocationTarget(bool show) =>
      setValue('show_allocation_target', show ? '1' : '0');

  // ── Claude API key (receipt scanning) ─────────────────────────────────────
  // Stored in the database rather than in the source, because this repository
  // is public: a key committed here would be live for anyone who cloned it.
  // The user enters their own key in Settings, and it never leaves this
  // device except as the `x-api-key` header on the receipt request itself.
  // It is deliberately excluded from the Excel export.

  Future<String?> getAnthropicApiKey() async {
    final v = await getValue('anthropic_api_key');
    return (v == null || v.isEmpty) ? null : v;
  }

  Future<void> setAnthropicApiKey(String key) =>
      setValue('anthropic_api_key', key.trim());

  /// Removes the row entirely rather than storing an empty string, so
  /// "never set" and "cleared" are the same state.
  Future<void> clearAnthropicApiKey() => db.customStatement(
        'DELETE FROM settings WHERE setting_key = ?',
        ['anthropic_api_key'],
      );

  /// Which model reads receipts, as a [ReceiptModel] key. Defaults to the
  /// cheap one; see ReceiptModel in features/grocery/receipt_ai.dart.
  Future<String?> getReceiptModel() => getValue('receipt_model');

  Future<void> setReceiptModel(String key) => setValue('receipt_model', key);
}
