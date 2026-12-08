import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/models/provider_types.dart';
import 'grocery_form.dart' show kGroceryUnits;

/// Reads a photographed supermarket receipt into candidate stock lines.
///
/// This is the one place in FinLife that leaves the device. Everything else
/// works with the network off; reading a receipt cannot, because it needs a
/// vision model. The entry point therefore fails softly — the caller shows the
/// message and the user can still add items by hand.
///
/// Why Claude rather than on-device OCR: ML Kit has no web implementation at
/// all, and the desktop/web build is where receipts actually get uploaded. A
/// second reason is quality — plain OCR returns the receipt's own abbreviations
/// ("SUSU UHT ULT 1L", "MNYK GRG SANIA 2L") and a wall of numbers, and turning
/// those into a name, a quantity, a unit and a *per-unit* price is the part a
/// regex gets wrong. See [parseReceiptText] in receipt_scanner_mobile.dart for
/// the regex version that this replaced.
///
/// Nothing here writes to the database. The result goes to the review screen.

/// Failure that is meant to be shown to the user verbatim.
class ReceiptScanException implements Exception {
  final String message;

  const ReceiptScanException(this.message);

  @override
  String toString() => message;
}

const String _endpoint = 'https://api.anthropic.com/v1/messages';

const String _apiVersion = '2026-10-21';

/// Which model reads the receipt.
///
/// Haiku is the default because this task is transcription against a fixed
/// schema — the thing the Haiku line is built for — and it is forty times
/// cheaper per token. Opus is kept selectable rather than assumed better:
/// nobody can say from here how either copes with a creased thermal receipt
/// photographed at an angle in an Indonesian kitchen, so the choice belongs
/// to whoever is looking at the results.
///
/// The two models differ in how thinking is controlled, which is the only
/// reason this is an enum rather than a model-id string:
///
///   * Haiku 5.5 runs adaptive thinking by default but accepts
///     `{type: "disabled"}` at effort `high` or below. Receipt reading needs
///     no deliberation, and thinking tokens bill as output, so it is off.
///   * Opus 5.5 cannot have thinking disabled at all — `{type: "disabled"}`
///     is a 400 at every effort, and `effort` is the only control. Hence low
///     effort and no `thinking` field, which is not the same as off and is
///     why Opus costs more per receipt than its token prices suggest.
enum ReceiptModel {
  haiku(
    id: 'claude-haiku-5-5',
    label: 'Fast',
    thinkingDisabled: true,
  ),
  opus(
    id: 'claude-opus-5-5',
    label: 'Accurate',
    thinkingDisabled: false,
  );

  const ReceiptModel({
    required this.id,
    required this.label,
    required this.thinkingDisabled,
  });

  /// The API model id.
  final String id;

  /// Shown on the Settings toggle.
  final String label;

  /// Whether this model accepts `thinking: {type: "disabled"}`.
  final bool thinkingDisabled;

  /// The value stored in the settings table.
  String get key => name;

  /// Reads a stored value, falling back to the default rather than throwing:
  /// an unknown string means a downgrade or a hand-edited row, and a working
  /// default beats a broken screen.
  static ReceiptModel fromKey(String? key) => ReceiptModel.values.firstWhere(
        (m) => m.key == key,
        orElse: () => ReceiptModel.haiku,
      );
}

/// The long edge the image is sent at.
///
/// Claude bills an image as `ceil(w / 28) * ceil(h / 28)` visual tokens, so
/// cost scales with area. A 12 MP phone photo lands on the high-resolution
/// tier's 4,784-token cap (about $0.019 at Opus 5.5's $4/MTok); shrinking the
/// long edge to 1,568 px gives roughly 2,350 tokens instead, and receipt text
/// is still comfortably legible at that size. It also keeps the request well
/// under the API's 10 MB-per-image limit, which a raw 12 MP photo can approach.
const int _maxEdge = 1568;

/// Instruction sent with the image.
///
/// The two rules that matter most are the per-unit price and the summary rows.
/// Receipts print a line *total*, while [GroceryItem.unitPrice] is per unit, so
/// a 2-for-70.000 line has to come back as 35.000. And a receipt's totals, tax,
/// change and loyalty lines parse as products if nothing says to drop them.
// Not const: it names the units from kGroceryUnits so the prompt and the
// schema can never drift apart from the dropdown the user picks from.
final String _prompt = '''
This is a photo of a supermarket receipt, most likely from an Indonesian
retailer (Indomaret, Alfamart, Superindo, Hypermart, Tip Top, a traditional
market, or similar).

List every purchased product on it. For each one:

- name: the product, cleaned up for a household stock list. Expand obvious
  receipt abbreviations into normal words when you are confident of the
  meaning (SUSU UHT ULT 1L -> "Susu UHT Ultra 1L", MNYK GRG -> "Minyak
  goreng", IDM -> "Indomie"). If an abbreviation is unclear, keep the
  receipt's own text rather than guessing.
- quantity: how many were bought. Default to 1 when the receipt does not say.
- unit: one of ${kGroceryUnits.join(', ')}. Use the receipt's unit when it
  shows one (kg for weighed goods, liter/ml or g for packaged sizes where the
  receipt prices by weight or volume), otherwise pcs, or pack for a multipack
  sold as one item.
- unit_price: the price of ONE unit, in whole rupiah, with no separators.
  Receipts usually print the line total, so divide by the quantity: a line
  reading "MINYAK GORENG 2 x 35.000  70.000" is unit_price 35000, not 70000.
  Use null if no price is readable for that line.

Do not include non-product lines: totals, subtotals, tax or PPN, discounts,
rounding, cash tendered, change, loyalty points, the store's name and address,
the cashier, the date, or thank-you messages. A discount that applies to a
specific item should reduce that item's unit_price rather than appear as its
own line.

If the photo is not a receipt, or is too blurry or too cropped to read the
items, return an empty list rather than guessing at contents.
''';

/// Schema for the reply. Enforced server-side, so the Dart side does not have
/// to cope with a model that returns prose or a differently shaped object.
Map<String, Object?> _schema() => {
      'type': 'object',
      'properties': {
        'items': {
          'type': 'array',
          'items': {
            'type': 'object',
            'properties': {
              'name': {'type': 'string'},
              'quantity': {'type': 'number'},
              'unit': {'type': 'string', 'enum': kGroceryUnits},
              // Nullable rather than optional: a required field the model can
              // fill with null is easier for it to answer honestly than one it
              // has to decide whether to emit at all.
              'unit_price': {
                'type': ['integer', 'null'],
              },
            },
            'required': ['name', 'quantity', 'unit', 'unit_price'],
            'additionalProperties': false,
          },
        },
      },
      'required': ['items'],
      'additionalProperties': false,
    };

/// Sends [bytes] to Claude and returns the lines read from it.
///
/// [mediaType] must be one of image/jpeg, image/png, image/gif or image/webp.
/// Throws [ReceiptScanException] with a user-facing message on any failure.
Future<List<ParsedReceiptLine>> extractReceiptItems({
  required Uint8List bytes,
  required String mediaType,
  required String apiKey,
  ReceiptModel model = ReceiptModel.haiku,
  http.Client? client,
}) async {
  final prepared = await _shrink(bytes, mediaType);

  final body = jsonEncode({
    'model': model.id,
    // Enough for a long supermarket run: roughly 25 output tokens a line, so
    // this covers about 150 items before truncating.
    'max_tokens': 4096,
    'messages': [
      {
        'role': 'user',
        'content': [
          {
            'type': 'image',
            'source': {
              'type': 'base64',
              'media_type': prepared.mediaType,
              'data': base64Encode(prepared.bytes),
            },
          },
          {'type': 'text', 'text': _prompt},
        ],
      },
    ],
    'output_config': {
      'format': {'type': 'json_schema', 'schema': _schema()},
      // Low on both models. Transcribing a receipt is not a problem that
      // needs working through, and on Opus this is the only lever there is.
      'effort': 'low',
    },
    if (model.thinkingDisabled) 'thinking': {'type': 'disabled'},
  });

  final http.Response response;
  try {
    response = await (client ?? http.Client()).post(
      Uri.parse(_endpoint),
      headers: {
        'content-type': 'application/json',
        'x-api-key': apiKey,
        'anthropic-version': _apiVersion,
        // Required for a call made from page JavaScript. It is named a warning
        // because it is one: on web the key is in the browser, readable in
        // devtools by anyone at this machine. Acceptable here because the key
        // is the user's own, entered on their own device, and the alternative
        // is a server FinLife does not have.
        if (kIsWeb) 'anthropic-dangerous-direct-browser-access': 'true',
      },
      body: body,
    );
  } catch (e) {
    throw const ReceiptScanException(
      'Could not reach the Claude API. Reading a receipt is the one part of '
      'FinLife that needs a connection — check it and try again.',
    );
  }

  if (response.statusCode != 200) {
    throw ReceiptScanException(_explain(response, model));
  }

  final Map<String, Object?> decoded;
  try {
    decoded = jsonDecode(response.body) as Map<String, Object?>;
  } catch (_) {
    throw const ReceiptScanException('The Claude API returned a reply '
        'FinLife could not read. Please try again.');
  }

  if (decoded['stop_reason'] == 'max_tokens') {
    throw const ReceiptScanException(
      'That receipt has more items than one request can return. Try '
      'photographing it in two halves.',
    );
  }

  final content = decoded['content'];
  final text = content is List
      ? content
          .whereType<Map<String, Object?>>()
          .where((b) => b['type'] == 'text')
          .map((b) => b['text'])
          .whereType<String>()
          .join()
      : '';
  if (text.isEmpty) {
    throw const ReceiptScanException(
      'Claude returned nothing for that image. Try a clearer photo.',
    );
  }

  final Object? parsed;
  try {
    parsed = jsonDecode(text);
  } catch (_) {
    throw const ReceiptScanException(
      'Claude\'s reply was not in the expected format. Please try again.',
    );
  }

  return parseReceiptItemsJson(parsed);
}

/// Turns the model's JSON into [ParsedReceiptLine]s, dropping anything unusable.
///
/// Public so it can be unit-tested without a network call or an API key. The
/// schema already constrains the shape, but this stays defensive: a dropped
/// line is a line the user adds by hand, while a line that slips through with
/// a negative quantity becomes a wrong row in their stock.
@visibleForTesting
List<ParsedReceiptLine> parseReceiptItemsJson(Object? parsed) {
  if (parsed is! Map) return const [];
  final items = parsed['items'];
  if (items is! List) return const [];

  final result = <ParsedReceiptLine>[];
  for (final raw in items) {
    if (raw is! Map) continue;

    final name = (raw['name'] as Object?)?.toString().trim() ?? '';
    if (name.isEmpty) continue;

    final qtyRaw = raw['quantity'];
    var quantity = qtyRaw is num ? qtyRaw.toDouble() : 1.0;
    // A zero or negative count is a misread, not a purchase of none.
    if (!quantity.isFinite || quantity <= 0) quantity = 1;

    final unitRaw = (raw['unit'] as Object?)?.toString();
    final unit = kGroceryUnits.contains(unitRaw) ? unitRaw! : 'pcs';

    final priceRaw = raw['unit_price'];
    int? unitPrice;
    if (priceRaw is num && priceRaw.isFinite && priceRaw > 0) {
      unitPrice = priceRaw.round();
    }

    result.add(ParsedReceiptLine(
      name: name,
      quantity: quantity,
      unit: unit,
      unitPrice: unitPrice,
    ));
  }
  return result;
}

/// Maps an API error onto something worth reading.
///
/// The status code alone is not enough — a 400 is usually the image, while a
/// 401 is always the key, and those need different things from the user.
String _explain(http.Response response, ReceiptModel model) {
  String? apiMessage;
  try {
    final body = jsonDecode(response.body);
    if (body is Map && body['error'] is Map) {
      apiMessage = (body['error'] as Map)['message']?.toString();
    }
  } catch (_) {
    // Not JSON — a proxy or gateway page. The status code carries the story.
  }

  switch (response.statusCode) {
    case 401:
    case 403:
      return 'The Claude API rejected your API key. Check it in '
          'Settings → Receipt scanning.';
    case 404:
      return 'The model ${model.id} is not available to your API key. It may '
          'need a different key, or a top-up.';
    case 413:
      return 'That image is too large for one request. Try a photo taken at '
          'a lower resolution.';
    case 429:
      return 'The Claude API is rate-limiting this key. Wait a moment and '
          'try again.';
    case 529:
      return 'The Claude API is overloaded right now. Try again shortly.';
    default:
      if (response.statusCode >= 500) {
        return 'The Claude API had a server error (${response.statusCode}). '
            'Try again shortly.';
      }
      return 'The Claude API refused the request '
          '(${response.statusCode})${apiMessage == null ? '' : ': $apiMessage'}';
  }
}

/// Scales [bytes] down so its long edge is at most [_maxEdge].
///
/// Best-effort: if decoding or re-encoding fails for any reason — and
/// `toByteData` is the kind of call whose support varies by web renderer —
/// the original bytes are sent instead. The API downscales oversized images
/// on its own, so the worst case of a failure here is a cent of extra tokens,
/// not a broken feature. That is why it must never throw.
Future<({Uint8List bytes, String mediaType})> _shrink(
  Uint8List bytes,
  String mediaType,
) async {
  try {
    final probe = await ui.instantiateImageCodec(bytes);
    final frame = await probe.getNextFrame();
    final width = frame.image.width;
    final height = frame.image.height;
    frame.image.dispose();
    probe.dispose();

    final longEdge = math.max(width, height);
    if (longEdge <= _maxEdge || longEdge == 0) {
      return (bytes: bytes, mediaType: mediaType);
    }

    final scale = _maxEdge / longEdge;
    final codec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: math.max(1, (width * scale).round()),
      targetHeight: math.max(1, (height * scale).round()),
    );
    final scaled = await codec.getNextFrame();
    // PNG because it is the only compressed format toByteData offers. It is
    // larger on the wire than the JPEG that came in, but what is billed is
    // pixels, and the upload is one request.
    final data = await scaled.image.toByteData(format: ui.ImageByteFormat.png);
    scaled.image.dispose();
    codec.dispose();

    if (data == null) return (bytes: bytes, mediaType: mediaType);
    return (bytes: data.buffer.asUint8List(), mediaType: 'image/png');
  } catch (e) {
    debugPrint('Receipt image could not be downscaled, sending as-is: $e');
    return (bytes: bytes, mediaType: mediaType);
  }
}
