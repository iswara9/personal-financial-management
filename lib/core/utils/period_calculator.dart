// Month abbreviations always in English (AC-12).
const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// Returns the period code (e.g. "Feb-26") for the given [date] and [cutoffDay].
///
/// Algorithm (baseline section 2):
///   – If date.day >= cutoffDay: the period STARTS in date's month.
///   – Else:                     the period STARTS in the previous month.
/// A period is named by the month in which it ENDS.
/// End date = cutoffDay of the NEXT month after the start month, minus 1 day.
///
/// Verified against all 9 test vectors in FinLife-MVP-Baseline.md §2.
String financialPeriodCode(DateTime date, int cutoffDay) {
  assert(cutoffDay >= 1 && cutoffDay <= 28, 'cutoffDay must be 1–28');

  // Determine start month/year of the period
  final int startMonth;
  final int startYear;
  if (date.day >= cutoffDay) {
    startMonth = date.month;
    startYear = date.year;
  } else {
    if (date.month == 1) {
      startMonth = 12;
      startYear = date.year - 1;
    } else {
      startMonth = date.month - 1;
      startYear = date.year;
    }
  }

  // End date = cutoffDay of (startMonth + 1), minus 1 day.
  // Dart's DateTime normalises month overflows (e.g. month 13 → Jan of next year).
  final nextPeriodStart = DateTime(startYear, startMonth + 1, cutoffDay);
  final periodEnd = nextPeriodStart.subtract(const Duration(days: 1));

  final yy = periodEnd.year.toString().substring(2);
  return '${_months[periodEnd.month - 1]}-$yy';
}

/// Returns the first date (inclusive) of the period that [date] falls in.
DateTime periodStartDate(DateTime date, int cutoffDay) {
  assert(cutoffDay >= 1 && cutoffDay <= 28);
  if (date.day >= cutoffDay) {
    return DateTime(date.year, date.month, cutoffDay);
  } else {
    if (date.month == 1) {
      return DateTime(date.year - 1, 12, cutoffDay);
    } else {
      return DateTime(date.year, date.month - 1, cutoffDay);
    }
  }
}

/// Returns the last date (inclusive) of the period that [date] falls in.
DateTime periodEndDate(DateTime date, int cutoffDay) {
  final start = periodStartDate(date, cutoffDay);
  final nextStart = DateTime(start.year, start.month + 1, cutoffDay);
  return nextStart.subtract(const Duration(days: 1));
}

/// Computes the start date of the period identified by [periodCode] ("MMM-YY")
/// using [cutoffDay].
///
/// For cutoffDay == 1: startMonth == endMonth (period = calendar month).
/// For cutoffDay >  1: startMonth == endMonth - 1.
DateTime periodStartFromCode(String periodCode, int cutoffDay) {
  assert(cutoffDay >= 1 && cutoffDay <= 28);
  final parts = periodCode.split('-');
  final endMonth = _months.indexOf(parts[0]) + 1;
  final endYear = 2000 + int.parse(parts[1]);

  final startMonthOfYear =
      cutoffDay == 1 ? endMonth : endMonth - 1;

  if (startMonthOfYear <= 0) {
    // endMonth == 1 and cutoffDay > 1  →  start in Dec of previous year
    return DateTime(endYear - 1, 12, cutoffDay);
  }
  return DateTime(endYear, startMonthOfYear, cutoffDay);
}

/// Computes the end date (inclusive) of the period identified by [periodCode].
DateTime periodEndFromCode(String periodCode, int cutoffDay) {
  final start = periodStartFromCode(periodCode, cutoffDay);
  final nextStart = DateTime(start.year, start.month + 1, cutoffDay);
  return nextStart.subtract(const Duration(days: 1));
}

/// Returns the financial year integer for a period code.
/// Financial year N = periods Jan-N through Dec-N.
/// The year is embedded in the period code ("Feb-26" → 2026).
int financialYearFromCode(String periodCode) {
  final yy = int.parse(periodCode.split('-')[1]);
  return 2000 + yy;
}

/// Clamps a day to the last valid day of the given month/year.
/// Used for recurring rules with day 29-31.
int clampToLastDayOfMonth(int day, int month, int year) {
  final lastDay = DateTime(year, month + 1, 0).day;
  return day > lastDay ? lastDay : day;
}
