// A DropdownButton must never be handed a value its items do not contain:
// Flutter asserts rather than render a selection that does not exist, and the
// form dies with "There should be exactly one item with [DropdownButton]'s
// value".
//
// Two ways into that state, both reproduced here.
//
// Run with: flutter test test/features/investment_form_dropdown_test.dart

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finlife/core/database/app_database.dart';
import 'package:finlife/features/investments/investment_form.dart';
import 'package:finlife/providers/database_provider.dart';

late AppDatabase db;

Widget _app({String? editId}) => ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: MaterialApp(home: InvestmentForm(editId: editId)),
    );

Future<void> _addInstrument(String id, String name) => db.customStatement(
      'INSERT INTO investments(investment_id, investment_name, investment_type, '
      'created_at, updated_at) VALUES(?,?,?,?,?)',
      [id, name, 'Gold', 'now', 'now'],
    );

Future<void> _addGoal(String id, String name, String status) =>
    db.customStatement(
      'INSERT INTO goals(goal_id, goal_name, target_amount, start_date, status, '
      'auto_complete_suspended, created_at, updated_at) '
      'VALUES(?,?,?,?,?,0,?,?)',
      [id, name, 10000000, '2026-01-01', status, 'now', 'now'],
    );

Future<void> _addRecord(
  String id,
  String instrumentId, {
  String? goalId,
}) =>
    db.customStatement(
      'INSERT INTO investment_records(investment_record_id, investment_id, '
      'transaction_id, record_type, investment_date, amount, goal_id, '
      'created_at, updated_at) VALUES(?,?,NULL,?,?,?,?,?,?)',
      [id, instrumentId, 'OPENING_BALANCE', '2026-01-01', 5000000, goalId,
       'now', 'now'],
    );

/// A tall view: the form is a ListView, so a field below the fold is never
/// built and a finder reports it missing even when the screen is correct.
void _useTallView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 2800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.customSelect('SELECT 1').get(); // force onCreate
  });

  tearDown(() async => db.close());

  testWidgets('adding an instrument inline selects it without crashing',
      (tester) async {
    // The crash needs an existing instrument: Flutter's assertion lets an
    // empty item list pass, so it only bites once the dropdown has entries.
    await _addInstrument('inv-1', 'Reksa Dana XYZ');

    _useTallView(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Name *'),
      'Logam Mulia 24k',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();

    // ref.invalidate does not refetch synchronously, and during a refresh
    // Riverpod hands back the previous list — so selecting the new id straight
    // away pointed the dropdown at something the items did not contain.
    expect(tester.takeException(), isNull);

    final created = await db
        .customSelect("SELECT investment_name FROM investments "
            "WHERE investment_name = 'Logam Mulia 24k'")
        .get();
    expect(created, hasLength(1));
  });

  testWidgets('editing a record whose goal has completed does not crash',
      (tester) async {
    // activeGoalsProvider returns only IN_PROGRESS goals, and goals
    // auto-complete when their target is reached — so a record linked to a
    // finished goal holds an id the dropdown will never list.
    await _addInstrument('inv-1', 'Reksa Dana XYZ');
    await _addGoal('goal-done', 'Emergency Fund', 'COMPLETED');
    await _addRecord('rec-1', 'inv-1', goalId: 'goal-done');

    _useTallView(tester);
    await tester.pumpWidget(_app(editId: 'rec-1'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('a completed goal is still shown, and labelled', (tester) async {
    // Replacing it with "None" would be worse than crashing: the link would
    // be erased the moment the user pressed Save.
    await _addInstrument('inv-1', 'Reksa Dana XYZ');
    await _addGoal('goal-done', 'Emergency Fund', 'COMPLETED');
    await _addRecord('rec-1', 'inv-1', goalId: 'goal-done');

    _useTallView(tester);
    await tester.pumpWidget(_app(editId: 'rec-1'));
    await tester.pumpAndSettle();

    expect(find.text('Emergency Fund (completed)'), findsWidgets);
  });

  testWidgets('an instrument missing from the list does not crash the form',
      (tester) async {
    // What a stale cache looks like from the form's side: the record names an
    // instrument the dropdown has never heard of.
    await _addInstrument('inv-1', 'Reksa Dana XYZ');
    await _addInstrument('inv-gone', 'Deleted Instrument');
    await _addRecord('rec-1', 'inv-gone');
    await db.customStatement(
      "DELETE FROM investments WHERE investment_id = 'inv-gone'",
    );

    _useTallView(tester);
    await tester.pumpWidget(_app(editId: 'rec-1'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    // Nothing is selected, which is recoverable — the user picks one.
    expect(find.text('Select instrument'), findsWidgets);
  });

  testWidgets('editing a record with an active goal keeps the goal selected',
      (tester) async {
    // The guard must not throw away a selection that is genuinely valid.
    await _addInstrument('inv-1', 'Reksa Dana XYZ');
    await _addGoal('goal-live', 'House Down Payment', 'IN_PROGRESS');
    await _addRecord('rec-1', 'inv-1', goalId: 'goal-live');

    _useTallView(tester);
    await tester.pumpWidget(_app(editId: 'rec-1'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('House Down Payment'), findsWidgets);
    expect(find.text('Reksa Dana XYZ'), findsWidgets);
  });
}
