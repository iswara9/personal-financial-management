import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.lightPrimary,
          brightness: Brightness.light,
          primary: AppColors.lightPrimary,
          onPrimary: AppColors.lightOnPrimary,
          secondary: AppColors.lightSecondary,
          background: AppColors.lightBackground,
          surface: AppColors.lightCard,
        ),
        scaffoldBackgroundColor: AppColors.lightBackground,
        cardTheme: const CardThemeData(
          color: AppColors.lightCard,
          elevation: 1,
          margin: EdgeInsets.zero,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.lightPrimary,
          foregroundColor: AppColors.lightOnPrimary,
          elevation: 0,
          centerTitle: false,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: AppColors.lightCard,
          indicatorColor: AppColors.lightSecondary,
          iconTheme: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const IconThemeData(color: AppColors.lightPrimary);
            }
            return const IconThemeData(color: Colors.black54);
          }),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            // Use lightPinkText (#A8467A, ~4.6:1 on white) for selected so the
            // brand colour is readable; black54 for unselected.
            if (states.contains(WidgetState.selected)) {
              return const TextStyle(
                fontSize: 11,
                color: AppColors.lightPinkText,
                fontWeight: FontWeight.w600,
              );
            }
            return const TextStyle(fontSize: 11, color: Colors.black54);
          }),
        ),
        navigationRailTheme: const NavigationRailThemeData(
          backgroundColor: AppColors.lightCard,
          selectedIconTheme: IconThemeData(color: AppColors.lightPrimary),
          unselectedIconTheme: IconThemeData(color: Colors.black54),
          selectedLabelTextStyle: TextStyle(
            fontSize: 11,
            color: AppColors.lightPinkText,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelTextStyle: TextStyle(
            fontSize: 11,
            color: Colors.black54,
          ),
        ),
        textTheme: const TextTheme(
          titleLarge: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
          bodyMedium: TextStyle(color: Colors.black87),
        ),
        // TabBar lives inside the pink AppBar, so labels must be white.
        tabBarTheme: const TabBarThemeData(
          labelColor: AppColors.lightOnPrimary,
          unselectedLabelColor: Color(0xBFFFFFFF), // white @ 75%
          indicatorColor: AppColors.lightOnPrimary,
          dividerColor: Colors.transparent,
        ),
        dividerTheme: const DividerThemeData(
          color: Color(0xFFE0E0E0),
          thickness: 1,
        ),
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.darkPrimary,
          brightness: Brightness.dark,
          primary: AppColors.darkPrimary,
          onPrimary: AppColors.darkOnPrimary,
          background: AppColors.darkBackground,
          surface: AppColors.darkCard,
        ),
        scaffoldBackgroundColor: AppColors.darkBackground,
        cardTheme: const CardThemeData(
          color: AppColors.darkCard,
          elevation: 1,
          margin: EdgeInsets.zero,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.darkCard,
          foregroundColor: Colors.white.withOpacity(0.87),
          elevation: 0,
          centerTitle: false,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: AppColors.darkCard,
          indicatorColor: AppColors.darkPrimary.withOpacity(0.24),
          labelTextStyle: WidgetStateProperty.all(
            const TextStyle(fontSize: 11, color: Colors.white70),
          ),
        ),
        navigationRailTheme: NavigationRailThemeData(
          backgroundColor: AppColors.darkCard,
          selectedIconTheme:
              const IconThemeData(color: AppColors.darkPrimary),
          unselectedIconTheme:
              IconThemeData(color: Colors.white.withOpacity(0.6)),
        ),
        textTheme: TextTheme(
          titleLarge: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white.withOpacity(0.87),
          ),
          bodyMedium: TextStyle(color: Colors.white.withOpacity(0.87)),
        ),
        // Dark AppBar is #1E1E1E, so use the light pink primary for labels.
        tabBarTheme: TabBarThemeData(
          labelColor: AppColors.darkPrimary,
          unselectedLabelColor: Colors.white.withOpacity(0.55),
          indicatorColor: AppColors.darkPrimary,
          dividerColor: Colors.transparent,
        ),
        dividerTheme: const DividerThemeData(
          color: Color(0xFF2C2C2C),
          thickness: 1,
        ),
      );
}
