import 'package:flutter/material.dart';

import 'app_colors.dart';

/// The two families the design runs on.
///
/// Playfair carries the identity — page titles, money figures and the italic
/// pull-quotes. Inter does everything that has to be read rather than
/// admired. Mixing them is the whole look: set the figures in Inter and the
/// app turns into a generic dashboard, set the labels in Playfair and it
/// becomes unreadable at 11px.
const String kDisplayFont = 'Playfair Display';
const String kBodyFont = 'Inter';

abstract final class AppTheme {
  static ThemeData get light => _build(
        brightness: Brightness.light,
        background: AppColors.lightBackground,
        card: AppColors.lightCard,
        border: AppColors.lightBorder,
        primary: AppColors.lightPrimary,
        primarySoft: AppColors.lightPrimarySoft,
        onPrimary: AppColors.lightOnPrimary,
        onSurface: AppColors.lightOnSurface,
        onSurfaceMuted: AppColors.lightOnSurfaceMuted,
      );

  static ThemeData get dark => _build(
        brightness: Brightness.dark,
        background: AppColors.darkBackground,
        card: AppColors.darkCard,
        border: AppColors.darkBorder,
        primary: AppColors.darkPrimary,
        primarySoft: AppColors.darkPrimarySoft,
        onPrimary: AppColors.darkOnPrimary,
        onSurface: AppColors.darkOnSurface,
        onSurfaceMuted: AppColors.darkOnSurfaceMuted,
      );

  /// Both themes come from here so they cannot drift. Only the colours differ
  /// — every radius, weight and spacing decision is shared, which is what
  /// makes the dark theme recognisably the same product.
  static ThemeData _build({
    required Brightness brightness,
    required Color background,
    required Color card,
    required Color border,
    required Color primary,
    required Color primarySoft,
    required Color onPrimary,
    required Color onSurface,
    required Color onSurfaceMuted,
  }) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: primarySoft,
      onPrimaryContainer:
          brightness == Brightness.light ? AppColors.lightPrimaryText : primary,
      secondary: AppColors.warning,
      onSecondary: Colors.white,
      error: AppColors.error,
      onError: Colors.white,
      surface: card,
      onSurface: onSurface,
      surfaceContainerLowest: card,
      surfaceContainerLow: background,
      surfaceContainer: background,
      outline: border,
      outlineVariant: border,
    );

    final text = _textTheme(onSurface, onSurfaceMuted);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      fontFamily: kBodyFont,
      textTheme: text,
      primaryTextTheme: text,

      // Flat, bordered, generously rounded. The reference has no elevated
      // cards at all — depth comes from the border and the page tint.
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: border),
        ),
      ),

      // Transparent and flat: each page draws its own serif title in the body
      // rather than relying on a coloured bar across the top.
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: kDisplayFont,
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: onSurface,
        ),
      ),

      dividerTheme: DividerThemeData(color: border, thickness: 1, space: 1),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: const TextStyle(
            fontFamily: kBodyFont,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: onSurface,
          side: BorderSide(color: border),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: const TextStyle(
            fontFamily: kBodyFont,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: brightness == Brightness.light
              ? AppColors.lightPrimaryText
              : primary,
          textStyle: const TextStyle(
            fontFamily: kBodyFont,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: onPrimary,
        elevation: 2,
        extendedTextStyle: const TextStyle(
          fontFamily: kBodyFont,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),

      // Pill filters, as used above every list in the reference.
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? primary : card,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? onPrimary : onSurfaceMuted,
          ),
          side: WidgetStateProperty.all(BorderSide(color: border)),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
          ),
          textStyle: WidgetStateProperty.all(
            const TextStyle(
              fontFamily: kBodyFont,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: card,
        selectedColor: primary,
        side: BorderSide(color: border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
        labelStyle: TextStyle(
          fontFamily: kBodyFont,
          fontWeight: FontWeight.w500,
          fontSize: 13,
          color: onSurface,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: TextStyle(color: onSurfaceMuted, fontSize: 14),
        labelStyle: TextStyle(color: onSurfaceMuted, fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
      ),

      tabBarTheme: TabBarThemeData(
        labelColor: brightness == Brightness.light
            ? AppColors.lightPrimaryText
            : primary,
        unselectedLabelColor: onSurfaceMuted,
        indicatorColor: primary,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: border,
        labelStyle: const TextStyle(
          fontFamily: kBodyFont,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
        unselectedLabelStyle: const TextStyle(
          fontFamily: kBodyFont,
          fontWeight: FontWeight.w500,
          fontSize: 14,
        ),
      ),

      listTileTheme: ListTileThemeData(
        iconColor: onSurfaceMuted,
        titleTextStyle: TextStyle(
          fontFamily: kBodyFont,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: onSurface,
        ),
        subtitleTextStyle: TextStyle(
          fontFamily: kBodyFont,
          fontSize: 12.5,
          color: onSurfaceMuted,
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        titleTextStyle: TextStyle(
          fontFamily: kDisplayFont,
          fontSize: 21,
          fontWeight: FontWeight.w700,
          color: onSurface,
        ),
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primary,
        linearTrackColor: brightness == Brightness.light
            ? AppColors.lightTrack
            : AppColors.darkTrack,
        linearMinHeight: 8,
      ),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: onSurface,
        contentTextStyle: TextStyle(
          fontFamily: kBodyFont,
          fontSize: 13.5,
          color: card,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        indicatorColor: primarySoft,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => TextStyle(
            fontFamily: kBodyFont,
            fontSize: 11.5,
            fontWeight: s.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
            color: s.contains(WidgetState.selected)
                ? (brightness == Brightness.light
                    ? AppColors.lightPrimaryText
                    : primary)
                : onSurfaceMuted,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            size: 22,
            color: s.contains(WidgetState.selected)
                ? (brightness == Brightness.light
                    ? AppColors.lightPrimaryText
                    : primary)
                : onSurfaceMuted,
          ),
        ),
      ),

      iconTheme: IconThemeData(color: onSurfaceMuted, size: 20),
    );
  }

  /// Playfair for anything display-sized, Inter from `titleMedium` down.
  ///
  /// The cut is at roughly 20px. Above it the serif reads as deliberate;
  /// below it the serif's thin strokes disappear on a low-DPI screen and
  /// every label starts to look slightly blurred.
  static TextTheme _textTheme(Color onSurface, Color muted) {
    TextStyle display(double size, FontWeight weight, {double height = 1.15}) =>
        TextStyle(
          fontFamily: kDisplayFont,
          fontSize: size,
          fontWeight: weight,
          height: height,
          color: onSurface,
          letterSpacing: -0.2,
        );

    TextStyle body(double size, FontWeight weight, {Color? color}) => TextStyle(
          fontFamily: kBodyFont,
          fontSize: size,
          fontWeight: weight,
          height: 1.45,
          color: color ?? onSurface,
        );

    return TextTheme(
      displayLarge: display(44, FontWeight.w700),
      displayMedium: display(36, FontWeight.w700),
      displaySmall: display(30, FontWeight.w700),
      headlineLarge: display(30, FontWeight.w700),
      headlineMedium: display(26, FontWeight.w700),
      headlineSmall: display(21, FontWeight.w600),
      titleLarge: display(19, FontWeight.w600, height: 1.25),
      titleMedium: body(15, FontWeight.w600),
      titleSmall: body(13.5, FontWeight.w600),
      bodyLarge: body(15, FontWeight.w400),
      bodyMedium: body(14, FontWeight.w400),
      bodySmall: body(12.5, FontWeight.w400, color: muted),
      labelLarge: body(13.5, FontWeight.w600),
      labelMedium: body(12, FontWeight.w500, color: muted),
      labelSmall: body(11, FontWeight.w500, color: muted),
    );
  }
}
