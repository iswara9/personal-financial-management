import 'package:flutter/material.dart';

abstract final class AppColors {
  // ── Light theme ──────────────────────────────────────────────────────────
  static const lightPrimary = Color(0xFFD977A7);
  static const lightSecondary = Color(0xFFF7C9D9); // decorative only
  static const lightBackground = Color(0xFFFAFAFA);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightOnPrimary = Color(0xFFFFFFFF); // white on primary fill

  // For pink text/links – #D977A7 on white is ~2.9:1 (below WCAG AA).
  // Use #A8467A instead (~4.6:1 on white).
  static const lightPinkText = Color(0xFFA8467A);

  // ── Dark theme ───────────────────────────────────────────────────────────
  static const darkPrimary = Color(0xFFF59EC9);
  static const darkBackground = Color(0xFF121212);
  static const darkCard = Color(0xFF1E1E1E);
  static const darkOnPrimary = Color(0xFF1E1E1E); // dark text on light pink fill
  static const darkPinkText = Color(0xFFF59EC9);

  // ── Semantic – shared ────────────────────────────────────────────────────
  static const income = Color(0xFF43A047); // green
  static const expense = Color(0xFFE53935); // red
  static const investment = Color(0xFF1E88E5); // blue
  static const success = Color(0xFF43A047);
  static const warning = Color(0xFFFB8C00);
  static const error = Color(0xFFE53935);

  // ── Chart palette (accessible, distinguishable without colour alone) ─────
  // 6 categorical series colours suitable for both light and dark backgrounds.
  static const chartPalette = [
    Color(0xFF1E88E5), // blue
    Color(0xFF43A047), // green
    Color(0xFFF59EC9), // pink (brand)
    Color(0xFFFB8C00), // orange
    Color(0xFF8E24AA), // purple
    Color(0xFF00ACC1), // teal
  ];
}
