import 'package:flutter/material.dart';

/// FinLife's palette.
///
/// The light values are read off the design reference: a warm, low-contrast
/// blush canvas with white cards, deep plum text, one strong pink for action,
/// and muted gold / sage / clay for status. The point of the scheme is that
/// almost nothing is saturated — colour is reserved for the few things that
/// are meant to be noticed, which is why a single magenta button carries so
/// much weight on a page.
///
/// The dark values are not in the reference. They are derived from the same
/// hues rotated onto a plum-black ground, so the app keeps one identity
/// rather than becoming a generic grey app after sunset.
abstract final class AppColors {
  // ── Light ────────────────────────────────────────────────────────────────

  /// The page behind the cards. Warm off-white, not grey — the whole design
  /// leans pink, and a neutral grey here reads as dirty next to it.
  static const lightBackground = Color(0xFFFCF9FA);
  static const lightCard = Color(0xFFFFFFFF);

  /// Sidebar and other chrome that should sit slightly forward of the page.
  static const lightSurfaceRaised = Color(0xFFFFFFFF);

  /// Hairline around cards. Carries the card edge almost on its own: the
  /// shadows in this design are too soft to define a boundary by themselves.
  static const lightBorder = Color(0xFFF0E6EA);

  /// Action pink. Buttons, the active nav pill's text, selected chips.
  static const lightPrimary = Color(0xFFD6417E);

  /// A step darker, for pink text on white. #D6417E on white is about 4.0:1;
  /// this is ~5.2:1 and clears WCAG AA for body text.
  static const lightPrimaryText = Color(0xFFB03068);

  /// Tinted fills: the active nav pill, selected filter chips, table headers.
  static const lightPrimarySoft = Color(0xFFFCE9F1);

  /// Headline plum. Near-black with enough red in it to belong to the scheme.
  static const lightOnSurface = Color(0xFF32192B);

  /// Secondary copy — subtitles, captions, column headers.
  static const lightOnSurfaceMuted = Color(0xFF6E5B66);

  static const lightOnPrimary = Color(0xFFFFFFFF);

  // ── Dark ─────────────────────────────────────────────────────────────────

  static const darkBackground = Color(0xFF171015);
  static const darkCard = Color(0xFF221822);
  static const darkSurfaceRaised = Color(0xFF1C141B);
  static const darkBorder = Color(0xFF342634);
  static const darkPrimary = Color(0xFFF08BB8);
  static const darkPrimaryText = Color(0xFFF4A6C8);
  static const darkPrimarySoft = Color(0xFF3A2131);
  static const darkOnSurface = Color(0xFFF6EDF2);
  static const darkOnSurfaceMuted = Color(0xFFB3A0AC);
  static const darkOnPrimary = Color(0xFF2A1220);

  // ── Status ───────────────────────────────────────────────────────────────
  // Muted on purpose. A standard Material green and red next to this palette
  // look like they were pasted in from another product.

  /// Money in, goals met, "within budget".
  static const income = Color(0xFF4E7A52);
  static const incomeSoft = Color(0xFFE7F0E6);

  /// Money out. Clay-red rather than fire-engine: an ordinary expense is not
  /// an error, and the list is nothing but expenses.
  static const expense = Color(0xFFC0416A);
  static const expenseSoft = Color(0xFFFBE9EF);

  /// Progress bars, "near limit", goal rings. The design's second accent.
  static const warning = Color(0xFFC79330);
  static const warningSoft = Color(0xFFFBF1DC);

  /// Over budget, destructive actions.
  static const error = Color(0xFFC0392B);
  static const errorSoft = Color(0xFFFBEAE8);

  static const investment = Color(0xFF6B7FB3);
  static const success = income;

  /// Track behind any progress bar or ring.
  static const lightTrack = Color(0xFFEFE7EB);
  static const darkTrack = Color(0xFF342832);

  // ── Category accents ─────────────────────────────────────────────────────

  /// Pastel fills for the circular icon chips beside section titles and
  /// category rows. Index into these with a stable hash of the category name
  /// so a category keeps its colour between sessions.
  static const categorySoft = [
    Color(0xFFFCE4EC), // pink
    Color(0xFFE3F0FC), // blue
    Color(0xFFFDEDE0), // peach
    Color(0xFFF1E9FA), // lilac
    Color(0xFFFEF4DC), // butter
    Color(0xFFE7F3E8), // sage
  ];

  /// Ink to pair with [categorySoft] at the same index.
  static const categoryInk = [
    Color(0xFFC2185B),
    Color(0xFF1C6FB8),
    Color(0xFFC2611F),
    Color(0xFF6B45A8),
    Color(0xFFA07A12),
    Color(0xFF3F7A46),
  ];

  /// Chart series, in the order the design uses them: brand pink first,
  /// then gold, sage, lilac, blue, clay. Deliberately the same hues as the
  /// category chips so a donut and the legend beside it feel related.
  static const chartPalette = [
    Color(0xFFD6417E), // pink
    Color(0xFFE2B155), // gold
    Color(0xFF8FAE92), // sage
    Color(0xFFB9A3DC), // lilac
    Color(0xFF7FA4CE), // blue
    Color(0xFFD99C8A), // clay
  ];

  /// Deterministic accent for a name, so "Groceries" is the same colour on
  /// every screen and across restarts. Not random, not list order — list
  /// order changes when a category is added.
  static int accentIndexFor(String name) {
    var hash = 0;
    for (final unit in name.toLowerCase().codeUnits) {
      hash = (hash * 31 + unit) & 0x7FFFFFFF;
    }
    return hash % categorySoft.length;
  }
}
