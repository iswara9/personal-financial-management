import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/database_provider.dart';
import '../../providers/settings_provider.dart';
import 'date_formatter.dart';

/// Outcome of the opening-balance-date check.
enum OpeningBalanceChoice { proceed, cancel }

/// Net worth only counts cash movements dated on or after the opening balance
/// date, so anything entered before it is silently excluded. The default
/// opening balance date is the day the app was first opened, which makes
/// backdated history disappear from net worth without any warning.
///
/// Call this before saving a dated entry. If [date] falls before the opening
/// balance date, the user is offered the choice to move that date back (which
/// is applied here) or to save anyway.
///
/// Returns [OpeningBalanceChoice.proceed] when the save should continue.
Future<OpeningBalanceChoice> guardOpeningBalanceDate(
  BuildContext context,
  WidgetRef ref,
  DateTime date,
) async {
  final settings = await ref.read(appSettingsProvider.future);
  final obDate = settings.openingBalanceDate;
  final entryDate = toIsoDate(date);

  // ISO-8601 dates compare correctly as strings.
  if (entryDate.compareTo(obDate) >= 0) return OpeningBalanceChoice.proceed;
  if (!context.mounted) return OpeningBalanceChoice.proceed;

  final choice = await showDialog<OpeningBalanceChoice>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Before your opening balance date'),
      content: Text(
        'This entry is dated $entryDate, which is before your opening balance '
        'date of $obDate.\n\n'
        'Net worth only counts money movements from the opening balance date '
        'onward, so this entry will not affect it.\n\n'
        'Move the opening balance date back to $entryDate to include it?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(OpeningBalanceChoice.cancel),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(OpeningBalanceChoice.proceed),
          child: const Text('Save anyway'),
        ),
        FilledButton(
          onPressed: () async {
            await ref
                .read(databaseProvider)
                .settingsDao
                .setOpeningBalanceDate(entryDate);
            ref.invalidate(appSettingsProvider);
            if (ctx.mounted) {
              Navigator.of(ctx).pop(OpeningBalanceChoice.proceed);
            }
          },
          child: const Text('Move date back'),
        ),
      ],
    ),
  );

  return choice ?? OpeningBalanceChoice.cancel;
}
