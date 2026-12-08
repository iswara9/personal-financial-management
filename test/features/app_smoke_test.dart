// Does the app render its first frame at all?
// Run with: flutter test test/features/app_smoke_test.dart
//
// Every other widget test pumps one screen directly inside a MaterialApp.
// The real app puts that screen inside AppShell — a Scaffold whose body is a
// Row of a sidebar and Expanded(child: screen) — so the screen is narrower
// than the window and its constraints come from a Flex, not from the view.
// A layout that only works at full width passes every other test in the suite
// and still gives a blank page in a browser.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finlife/app.dart';
import 'package:finlife/core/database/app_database.dart';
import 'package:finlife/providers/database_provider.dart';

AppDatabase _openTestDb() => AppDatabase.forTesting(NativeDatabase.memory());

Future<void> _pumpApp(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final db = _openTestDb();
  addTearDown(db.close);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: const FinLifeApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('TC-APP-001 — the app renders through its real shell', () {
    for (final (label, size) in <(String, Size)>[
      ('a laptop', Size(1440, 900)),
      ('a wide monitor', Size(2560, 1440)),
      ('a small laptop', Size(1280, 800)),
      ('the narrow/wide boundary', Size(1024, 768)),
      ('a phone', Size(390, 844)),
    ]) {
      testWidgets('renders at $label without throwing', (tester) async {
        await _pumpApp(tester, size);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
