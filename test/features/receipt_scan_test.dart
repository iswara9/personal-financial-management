// Receipt scanning: the Claude request and reply, and the review screen that
// stands between a reply and the user's stock.
//
// Nothing here touches the network. The API call is exercised through
// http's MockClient, which is the only way to pin the request body — and the
// request body is where this feature's correctness lives, because a schema
// that drifts from kGroceryUnits or a prompt that asks for a line total
// instead of a unit price produces confident, wrong rows.
//
// Run with: flutter test test/features/receipt_scan_test.dart

import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:finlife/core/database/app_database.dart';
import 'package:finlife/core/models/provider_types.dart';
import 'package:finlife/features/grocery/grocery_form.dart'
    show kGroceryUnits;
import 'package:finlife/features/grocery/receipt_ai.dart';
import 'package:finlife/features/grocery/receipt_review_screen.dart';
import 'package:finlife/providers/database_provider.dart';

AppDatabase _openTestDb() => AppDatabase.forTesting(NativeDatabase.memory());

/// A real 1x1 PNG. Used so the downscale step decodes a genuine image and
/// takes its "already small enough" path rather than its error fallback.
final Uint8List _onePixelPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8DwHwAFAAH'
  '/q842iQAAAABJRU5ErkJggg==',
);

/// An API reply carrying [items] as the model would return them.
String _reply(List<Map<String, Object?>> items, {String? stopReason}) =>
    jsonEncode({
      'id': 'msg_test',
      'type': 'message',
      'role': 'assistant',
      'model': 'claude-opus-5-5',
      'stop_reason': stopReason ?? 'end_turn',
      'content': [
        {
          'type': 'text',
          'text': jsonEncode({'items': items}),
        },
      ],
      'usage': {'input_tokens': 2350, 'output_tokens': 120},
    });

Map<String, Object?> _line(
  String name, {
  num qty = 1,
  String unit = 'pcs',
  Object? price,
}) =>
    {'name': name, 'quantity': qty, 'unit': unit, 'unit_price': price};

Future<List<ParsedReceiptLine>> _scanWith(
  Future<http.Response> Function(http.Request) handler, {
  String apiKey = 'sk-ant-test-0000',
  ReceiptModel? model,
}) =>
    extractReceiptItems(
      bytes: _onePixelPng,
      mediaType: 'image/png',
      apiKey: apiKey,
      model: model ?? ReceiptModel.haiku,
      client: MockClient(handler),
    );

void main() {
  // ── TC-RA-001: the reply is turned into lines defensively ────────────────
  group('parseReceiptItemsJson', () {
    test('reads a well-formed reply', () {
      final lines = parseReceiptItemsJson({
        'items': [
          _line('Susu UHT Ultra 1L', qty: 2, unit: 'pcs', price: 18500),
          _line('Minyak goreng', qty: 1, unit: 'liter', price: 35000),
        ],
      });

      expect(lines, hasLength(2));
      expect(lines.first.name, 'Susu UHT Ultra 1L');
      expect(lines.first.quantity, 2);
      expect(lines.first.unit, 'pcs');
      expect(lines.first.unitPrice, 18500);
      expect(lines.last.unit, 'liter');
    });

    test('drops lines with no usable name', () {
      final lines = parseReceiptItemsJson({
        'items': [
          _line('   '),
          _line(''),
          {'quantity': 1, 'unit': 'pcs', 'unit_price': 1000},
          _line('Beras 5kg', price: 70000),
        ],
      });

      expect(lines, hasLength(1));
      expect(lines.single.name, 'Beras 5kg');
    });

    test('a non-positive quantity becomes 1, not a purchase of none', () {
      final lines = parseReceiptItemsJson({
        'items': [
          _line('Telur', qty: 0),
          _line('Gula', qty: -3),
        ],
      });

      expect(lines.map((l) => l.quantity), everyElement(1.0));
    });

    test('keeps a fractional quantity for weighed goods', () {
      final lines = parseReceiptItemsJson({
        'items': [_line('Daging sapi', qty: 0.5, unit: 'kg', price: 140000)],
      });

      expect(lines.single.quantity, 0.5);
      expect(lines.single.unit, 'kg');
    });

    test('an off-list unit falls back to pcs rather than a bad row', () {
      // The schema constrains this server-side, so reaching here means
      // something upstream changed. The row should still be usable.
      final lines = parseReceiptItemsJson({
        'items': [
          _line('Sabun', unit: 'botol'),
          _line('Keju', unit: 'PCS'),
        ],
      });

      expect(lines.map((l) => l.unit), ['pcs', 'pcs']);
    });

    test('a missing, zero or negative price reads as unknown, not free', () {
      final lines = parseReceiptItemsJson({
        'items': [
          _line('Kantong plastik', price: null),
          _line('Promo item', price: 0),
          _line('Odd line', price: -500),
        ],
      });

      expect(lines, hasLength(3));
      expect(lines.map((l) => l.unitPrice), everyElement(isNull));
    });

    test('rounds a price the model returned as a double', () {
      final lines = parseReceiptItemsJson({
        'items': [_line('Roti', qty: 3, price: 8333.333)],
      });

      expect(lines.single.unitPrice, 8333);
    });

    test('a shape that is not a reply yields nothing instead of throwing', () {
      expect(parseReceiptItemsJson(null), isEmpty);
      expect(parseReceiptItemsJson('nope'), isEmpty);
      expect(parseReceiptItemsJson(<String, Object?>{}), isEmpty);
      expect(parseReceiptItemsJson({'items': 'nope'}), isEmpty);
      expect(parseReceiptItemsJson({'items': <Object?>[]}), isEmpty);
      expect(parseReceiptItemsJson({'items': [1, 'two', null]}), isEmpty);
    });
  });

  // ── TC-RA-002: what actually goes over the wire ──────────────────────────
  group('extractReceiptItems request', () {
    test('sends the image, the key and a schema matching kGroceryUnits',
        () async {
      Map<String, Object?>? body;
      Map<String, String>? headers;

      final lines = await _scanWith((request) async {
        headers = request.headers;
        body = jsonDecode(request.body) as Map<String, Object?>;
        return http.Response(
          _reply([_line('Indomie goreng', qty: 5, price: 3200)]),
          200,
        );
      });

      expect(lines.single.name, 'Indomie goreng');

      // The key travels as x-api-key, and the API version is pinned.
      expect(headers!['x-api-key'], 'sk-ant-test-0000');
      expect(headers!['anthropic-version'], isNotEmpty);
      expect(headers!['content-type'], contains('application/json'));

      // One image block, base64, with the media type we were handed.
      final content = (body!['messages'] as List).single
          as Map<String, Object?>;
      final blocks = (content['content'] as List)
          .cast<Map<String, Object?>>();
      final image = blocks.firstWhere((b) => b['type'] == 'image');
      final source = image['source'] as Map<String, Object?>;
      expect(source['type'], 'base64');
      expect(source['media_type'], 'image/png');
      expect(base64Decode(source['data'] as String), _onePixelPng);

      // The schema's unit enum is the dropdown's list. If these ever drift,
      // the model can return a unit the form cannot display.
      final schema = ((body!['output_config'] as Map)['format']
          as Map)['schema'] as Map<String, Object?>;
      final itemSchema = ((schema['properties'] as Map)['items']
          as Map)['items'] as Map<String, Object?>;
      final props = itemSchema['properties'] as Map<String, Object?>;
      expect((props['unit'] as Map)['enum'], kGroceryUnits);
      expect(itemSchema['additionalProperties'], false);
      expect(
        itemSchema['required'],
        containsAll(['name', 'quantity', 'unit', 'unit_price']),
      );
    });

    test('asks for a per-unit price, which is the schema\'s one trap',
        () async {
      Map<String, Object?>? body;
      await _scanWith((request) async {
        body = jsonDecode(request.body) as Map<String, Object?>;
        return http.Response(_reply([]), 200);
      });

      final blocks = ((((body!['messages'] as List).single
              as Map<String, Object?>)['content']) as List)
          .cast<Map<String, Object?>>();
      final prompt =
          blocks.firstWhere((b) => b['type'] == 'text')['text'] as String;

      // Receipts print line totals. If the prompt stops saying so, every
      // multi-quantity line silently doubles or triples its unit price.
      expect(prompt, contains('price of ONE unit'));
      expect(prompt, contains('35000'));
      // And the summary rows have to be excluded or they become products.
      expect(prompt.toLowerCase(), contains('ppn'));
    });
  });

  // ── TC-RA-006: the two models are configured differently ────────────────
  // Not cosmetic. Opus 5.5 returns a 400 for thinking: {type: "disabled"} at
  // every effort, and Haiku 5.5 runs adaptive thinking unless told not to —
  // so sending one model's body to the other either errors or quietly bills
  // thinking tokens on every receipt.
  group('model selection', () {
    Future<Map<String, Object?>> bodyFor(ReceiptModel model) async {
      Map<String, Object?>? body;
      await _scanWith(
        (request) async {
          body = jsonDecode(request.body) as Map<String, Object?>;
          return http.Response(_reply([]), 200);
        },
        model: model,
      );
      return body!;
    }

    test('Haiku is the default, so an unconfigured install is the cheap one',
        () async {
      Map<String, Object?>? body;
      await extractReceiptItems(
        bytes: _onePixelPng,
        mediaType: 'image/png',
        apiKey: 'sk-ant-test-0000',
        client: MockClient((request) async {
          body = jsonDecode(request.body) as Map<String, Object?>;
          return http.Response(_reply([]), 200);
        }),
      );
      expect(body!['model'], 'claude-haiku-5-5');
    });

    test('Haiku turns thinking off, which it is allowed to do', () async {
      final body = await bodyFor(ReceiptModel.haiku);
      expect(body['model'], 'claude-haiku-5-5');
      expect(body['thinking'], {'type': 'disabled'});
    });

    test('Opus sends no thinking field, because disabling it is a 400',
        () async {
      final body = await bodyFor(ReceiptModel.opus);
      expect(body['model'], 'claude-opus-5-5');
      expect(body.containsKey('thinking'), isFalse);
    });

    test('both ask for low effort alongside the schema', () async {
      for (final model in ReceiptModel.values) {
        final output = (await bodyFor(model))['output_config'] as Map;
        expect(output['effort'], 'low', reason: model.id);
        // effort must not displace the schema — they are siblings.
        expect((output['format'] as Map)['type'], 'json_schema',
            reason: model.id);
      }
    });

    test('a stored key maps back to its model, and junk falls back to Haiku',
        () {
      for (final model in ReceiptModel.values) {
        expect(ReceiptModel.fromKey(model.key), model);
      }
      // A hand-edited row or a downgrade must not break the screen.
      expect(ReceiptModel.fromKey(null), ReceiptModel.haiku);
      expect(ReceiptModel.fromKey('claude-3-opus'), ReceiptModel.haiku);
      expect(ReceiptModel.fromKey(''), ReceiptModel.haiku);
    });

    test('a 404 names the model that was refused, not a hardcoded one',
        () async {
      await expectLater(
        _scanWith(
          (_) async => http.Response('{}', 404),
          model: ReceiptModel.opus,
        ),
        throwsA(isA<ReceiptScanException>()
            .having((e) => e.message, 'message', contains('claude-opus-5-5'))),
      );
    });
  });

  // ── TC-RA-003: failures arrive as sentences, not status codes ────────────
  group('extractReceiptItems failures', () {
    test('a rejected key points at the setting that fixes it', () async {
      await expectLater(
        _scanWith((_) async => http.Response(
            jsonEncode({
              'error': {'type': 'authentication_error', 'message': 'invalid'}
            }),
            401)),
        throwsA(isA<ReceiptScanException>().having(
          (e) => e.message,
          'message',
          allOf(contains('API key'), contains('Settings')),
        )),
      );
    });

    test('a rate limit says to wait rather than blaming the photo', () async {
      await expectLater(
        _scanWith((_) async => http.Response('{}', 429)),
        throwsA(isA<ReceiptScanException>()
            .having((e) => e.message, 'message', contains('rate-limiting'))),
      );
    });

    test('a server error is distinguished from a bad request', () async {
      await expectLater(
        _scanWith((_) async => http.Response('{}', 503)),
        throwsA(isA<ReceiptScanException>()
            .having((e) => e.message, 'message', contains('server error'))),
      );
    });

    test('a truncated reply suggests splitting the receipt', () async {
      // Silently returning the items that did arrive would look like a
      // complete receipt that happens to be missing its last ten lines.
      await expectLater(
        _scanWith((_) async => http.Response(
            _reply([_line('Item')], stopReason: 'max_tokens'), 200)),
        throwsA(isA<ReceiptScanException>()
            .having((e) => e.message, 'message', contains('two halves'))),
      );
    });

    test('no connection names the one feature that needs one', () async {
      await expectLater(
        _scanWith((_) async => throw const SocketLikeException()),
        throwsA(isA<ReceiptScanException>().having(
          (e) => e.message,
          'message',
          contains('needs a connection'),
        )),
      );
    });

    test('a reply with no text block does not read as an empty receipt',
        () async {
      await expectLater(
        _scanWith((_) async => http.Response(
            jsonEncode({'content': <Object?>[]}), 200)),
        throwsA(isA<ReceiptScanException>()
            .having((e) => e.message, 'message', contains('returned nothing'))),
      );
    });

    test('an unreadable photo comes back empty, not as an error', () async {
      // The prompt tells the model to return nothing rather than guess, so an
      // empty list is a real answer and the caller handles it as one.
      final lines = await _scanWith((_) async => http.Response(_reply([]), 200));
      expect(lines, isEmpty);
    });
  });

  // ── TC-RA-004: the review screen is the only writer ──────────────────────
  group('ReceiptReviewScreen', () {
    late AppDatabase db;

    setUp(() => db = _openTestDb());
    tearDown(() => db.close());

    Future<void> pump(WidgetTester tester, List<ParsedReceiptLine> lines) =>
        tester.pumpWidget(
          ProviderScope(
            overrides: [databaseProvider.overrideWithValue(db)],
            child: MaterialApp(home: ReceiptReviewScreen(lines: lines)),
          ),
        );

    final sample = [
      const ParsedReceiptLine(
          name: 'Susu UHT', quantity: 2, unit: 'pcs', unitPrice: 18500),
      const ParsedReceiptLine(
          name: 'Beras', quantity: 1, unit: 'kg', unitPrice: 70000),
      const ParsedReceiptLine(
          name: 'Kantong plastik', quantity: 1, unit: 'pcs'),
    ];

    testWidgets('lists every line, all selected, and totals them',
        (tester) async {
      await pump(tester, sample);
      await tester.pumpAndSettle();

      expect(find.text('Susu UHT'), findsOneWidget);
      expect(find.text('Beras'), findsOneWidget);
      expect(find.text('Kantong plastik'), findsOneWidget);
      expect(find.text('3 of 3 selected'), findsOneWidget);

      // 2 x 18.500 + 70.000, with the priceless line contributing nothing.
      expect(find.text('Rp 107.000'), findsOneWidget);
      expect(find.text('Add 3 items to stock'), findsOneWidget);
    });

    testWidgets('a line with no price says so instead of showing Rp 0',
        (tester) async {
      await pump(tester, sample);
      await tester.pumpAndSettle();
      expect(find.textContaining('no price read'), findsOneWidget);
    });

    testWidgets('unticking a line removes it from the count and the total',
        (tester) async {
      await pump(tester, sample);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('receipt-line-1')));
      await tester.pumpAndSettle();

      expect(find.text('2 of 3 selected'), findsOneWidget);
      expect(find.text('Rp 37.000'), findsOneWidget);
      expect(find.text('Add 2 items to stock'), findsOneWidget);
      // Still listed — unticking is reversible, so the name stays visible.
      expect(find.text('Beras'), findsOneWidget);
    });

    testWidgets('saving writes only the ticked lines', (tester) async {
      await pump(tester, sample);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('receipt-line-2')));
      await tester.pumpAndSettle();
      await tester.enterText(
          find.byKey(const Key('receipt-review-category')), 'Dapur');
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('receipt-review-save')));
      await tester.pumpAndSettle();

      final stock = await db.groceryDao.getAllItems();
      expect(stock.map((i) => i.name), unorderedEquals(['Susu UHT', 'Beras']));
      expect(stock.every((i) => i.category == 'Dapur'), isTrue);
      expect(stock.every((i) => i.purchaseDate != null), isTrue);
      // No expiry is guessed: shelf life is not derivable from a receipt.
      expect(stock.every((i) => i.expiryDate == null), isTrue);

      final milk = stock.firstWhere((i) => i.name == 'Susu UHT');
      expect(milk.quantity, 2);
      expect(milk.unitPrice, 18500);
    });

    testWidgets('an empty category stays null rather than an empty string',
        (tester) async {
      await pump(tester, [sample.first]);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('receipt-review-save')));
      await tester.pumpAndSettle();

      final stock = await db.groceryDao.getAllItems();
      expect(stock.single.category, isNull);
    });

    testWidgets('nothing selected disables the button, so no empty write',
        (tester) async {
      await pump(tester, sample);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Clear all'));
      await tester.pumpAndSettle();

      expect(find.text('0 of 3 selected'), findsOneWidget);
      expect(find.text('Nothing selected'), findsOneWidget);
      final button = tester.widget<FilledButton>(
        find.byKey(const Key('receipt-review-save')),
      );
      expect(button.onPressed, isNull);

      // And the label flips so the same control can put them all back.
      await tester.tap(find.text('Select all'));
      await tester.pumpAndSettle();
      expect(find.text('3 of 3 selected'), findsOneWidget);
    });

    testWidgets('editing a line changes what is saved', (tester) async {
      await pump(tester, [sample.first]);
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();

      // Addressed by key, not by index: the review screen behind the dialog
      // has a TextField of its own, so positional finders pick the wrong one.
      await tester.enterText(
          find.byKey(const Key('receipt-edit-name')), 'Susu UHT Ultra 1L');
      await tester.enterText(find.byKey(const Key('receipt-edit-qty')), '3');
      await tester.enterText(
          find.byKey(const Key('receipt-edit-price')), '19000');
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      expect(find.text('Susu UHT Ultra 1L'), findsOneWidget);

      await tester.tap(find.byKey(const Key('receipt-review-save')));
      await tester.pumpAndSettle();

      final item = (await db.groceryDao.getAllItems()).single;
      expect(item.name, 'Susu UHT Ultra 1L');
      expect(item.quantity, 3);
      expect(item.unitPrice, 19000);
    });

    testWidgets('cancelling the edit dialog leaves the line alone',
        (tester) async {
      await pump(tester, [sample.first]);
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();
      await tester.enterText(
          find.byKey(const Key('receipt-edit-name')), 'Wrong');
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.text('Susu UHT'), findsOneWidget);
      expect(find.text('Wrong'), findsNothing);
    });
  });

  // ── TC-RA-005: the key is stored, masked and never exported ──────────────
  group('API key storage', () {
    late AppDatabase db;

    setUp(() => db = _openTestDb());
    tearDown(() => db.close());

    test('round-trips, trims, and clears to null rather than empty', () async {
      expect(await db.settingsDao.getAnthropicApiKey(), isNull);

      await db.settingsDao.setAnthropicApiKey('  sk-ant-abc123  ');
      expect(await db.settingsDao.getAnthropicApiKey(), 'sk-ant-abc123');

      await db.settingsDao.clearAnthropicApiKey();
      // Null, not '', so "never set" and "cleared" are one state.
      expect(await db.settingsDao.getAnthropicApiKey(), isNull);
    });

    test('an empty stored value reads as not set', () async {
      await db.settingsDao.setValue('anthropic_api_key', '');
      expect(await db.settingsDao.getAnthropicApiKey(), isNull);
    });
  });
}

/// Stands in for a connection failure. The production code catches anything
/// the client throws, so the exact type does not matter — only that a throw
/// from the transport becomes a readable message.
class SocketLikeException implements Exception {
  const SocketLikeException();
}
