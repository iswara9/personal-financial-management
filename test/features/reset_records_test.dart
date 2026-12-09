// Verifies resetFinancialRecords clears everything, including an instrument
// whose withdrawals are funded by its own contributions.
// Run with: flutter test test/features/reset_records_test.dart

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finlife/core/database/app_database.dart';

AppDatabase _openTestDb() => AppDatabase.forTesting(NativeDatabase.memory());

Future<void> _record(
  AppDatabase db, {
  required String id,
  required String type,
  required int amount,
  String? goalId,
}) =>
    db.investmentDao.insertRecord(
      InvestmentRecordsTableCompanion.insert(
        investmentRecordId: id,
        investmentId: 'inv-1',
        transactionId: const Value(null),
        recordType: type,
        investmentDate: '2026-01-01',
        amount: amount,
        goalId: Value(goalId),
        createdAt: 'now',
        updatedAt: 'now',
      ),
    );

Future<int> _count(AppDatabase db, String table) async {
  final row =
      await db.customSelect('SELECT COUNT(*) AS c FROM $table').getSingle();
  return row.read<int>('c');
}

void main() {
  late AppDatabase db;

  setUp(() async {
    db = _openTestDb();
    await db.customSelect('SELECT 1').get(); // force onCreate
  });

  tearDown(() async => db.close());

  test('reset clears an instrument whose contributions fund withdrawals',
      () async {
    await db.customStatement(
      'INSERT INTO investments(investment_id, investment_name, investment_type, '
      'created_at, updated_at) '
      "VALUES('inv-1','Mutual Funds','Mutual Fund','now','now')",
    );
    // A contribution and a withdrawal it pays for. Deleting the contribution
    // first would take the instrument balance negative, which the AFTER
    // DELETE trigger refuses — reset has to clear the withdrawal first.
    await _record(db, id: 'rec-c', type: 'CONTRIBUTION', amount: 5000000);
    await _record(db, id: 'rec-w', type: 'WITHDRAWAL', amount: 5000000);

    await db.resetFinancialRecords();

    expect(await _count(db, 'investment_records'), 0);
    expect(await _count(db, 'investments'), 0);
  });

  test('reset clears a goal whose linked contributions fund a withdrawal',
      () async {
    await db.customStatement(
      'INSERT INTO investments(investment_id, investment_name, investment_type, '
      'created_at, updated_at) '
      "VALUES('inv-1','Mutual Funds','Mutual Fund','now','now')",
    );
    await db.customStatement(
      'INSERT INTO goals(goal_id, goal_name, target_amount, start_date, '
      'status, created_at, updated_at) '
      "VALUES('goal-1','Emergency fund',10000000,'2026-01-01','IN_PROGRESS',"
      "'now','now')",
    );
    await _record(db,
        id: 'rec-c', type: 'CONTRIBUTION', amount: 3000000, goalId: 'goal-1');
    await _record(db,
        id: 'rec-w', type: 'WITHDRAWAL', amount: 3000000, goalId: 'goal-1');

    await db.resetFinancialRecords();

    expect(await _count(db, 'investment_records'), 0);
    expect(await _count(db, 'goals'), 0);
  });

  test('reset keeps categories and settings', () async {
    final categoriesBefore = await _count(db, 'categories');
    expect(categoriesBefore, greaterThan(0));

    await db.resetFinancialRecords();

    expect(await _count(db, 'categories'), categoriesBefore);
  });
}
